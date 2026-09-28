import { BadRequestException, ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { NotificationKind, SupportThreadStatus } from '@prisma/client';
import { NotificationsService } from '../notifications/notifications.service';
import { PrismaService } from '../prisma/prisma.service';
import { RealtimeGateway } from '../realtime/realtime.gateway';

/** A user may send this many messages into a PENDING thread before an admin
 * accepts it — enough to explain the issue, not enough to be a free-form
 * channel before anyone is looking. */
const PENDING_MESSAGE_LIMIT = 3;

const MESSAGE_INCLUDE = {
  sender: { select: { id: true, name: true, avatarInitials: true } },
} as const;

const THREAD_INCLUDE = {
  user: { select: { id: true, name: true, nameEn: true, phone: true, role: true } },
  messages: { orderBy: { createdAt: 'asc' as const }, include: MESSAGE_INCLUDE },
};

type SupportUser = { id: string };

@Injectable()
export class SupportService {
  constructor(
    private prisma: PrismaService,
    private realtime: RealtimeGateway,
    private notifications: NotificationsService,
  ) {}

  /** The caller's current thread — the open (PENDING/ACTIVE) one if there is
   * one, otherwise their most recently closed thread, otherwise null. The
   * app starts a new thread explicitly via [startThread] rather than one
   * being implicitly created on every read. */
  async myThread(user: SupportUser) {
    const open = await this.prisma.supportThread.findFirst({
      where: { userId: user.id, status: { in: [SupportThreadStatus.PENDING, SupportThreadStatus.ACTIVE] } },
      include: THREAD_INCLUDE,
    });
    if (open) return open;
    return this.prisma.supportThread.findFirst({
      where: { userId: user.id },
      orderBy: { createdAt: 'desc' },
      include: THREAD_INCLUDE,
    });
  }

  /** Opens a fresh thread. Refuses while the caller already has one open,
   * so there is only ever one active conversation per user at a time. */
  async startThread(user: SupportUser) {
    const existing = await this.prisma.supportThread.findFirst({
      where: { userId: user.id, status: { in: [SupportThreadStatus.PENDING, SupportThreadStatus.ACTIVE] } },
    });
    if (existing) throw new BadRequestException('You already have a conversation open');
    return this.prisma.supportThread.create({
      data: { userId: user.id },
      include: THREAD_INCLUDE,
    });
  }

  async sendMessage(user: SupportUser, threadId: string, text: string) {
    const body = text.trim();
    if (!body) throw new BadRequestException('Write a message');
    const thread = await this.prisma.supportThread.findUnique({ where: { id: threadId } });
    if (!thread || thread.userId !== user.id) throw new NotFoundException('Conversation not found');
    if (thread.status === SupportThreadStatus.CLOSED) {
      throw new ForbiddenException('This conversation is closed — start a new one');
    }
    if (thread.status === SupportThreadStatus.PENDING) {
      const sent = await this.prisma.supportMessage.count({ where: { threadId, fromAdmin: false } });
      if (sent >= PENDING_MESSAGE_LIMIT) {
        throw new ForbiddenException('Waiting for the support team to accept — you can send more once they do');
      }
    }
    const message = await this.prisma.supportMessage.create({
      data: { threadId, senderId: user.id, text: body, fromAdmin: false },
      include: MESSAGE_INCLUDE,
    });
    this.notifyAdmins('support:message', { ...message, threadId, userId: thread.userId });
    return message;
  }

  // ----- admin side -----

  listThreads(status?: SupportThreadStatus) {
    return this.prisma.supportThread.findMany({
      where: status ? { status } : undefined,
      include: {
        user: { select: { id: true, name: true, nameEn: true, phone: true, role: true } },
        messages: { orderBy: { createdAt: 'desc' as const }, take: 1, include: MESSAGE_INCLUDE },
        _count: { select: { messages: true } },
      },
      orderBy: { createdAt: 'desc' },
    });
  }

  async getThread(threadId: string) {
    const thread = await this.prisma.supportThread.findUnique({ where: { id: threadId }, include: THREAD_INCLUDE });
    if (!thread) throw new NotFoundException('Conversation not found');
    return thread;
  }

  async accept(threadId: string, adminId: string) {
    const thread = await this.prisma.supportThread.findUnique({ where: { id: threadId } });
    if (!thread) throw new NotFoundException('Conversation not found');
    if (thread.status !== SupportThreadStatus.PENDING) {
      throw new BadRequestException('Only a pending conversation can be accepted');
    }
    const updated = await this.prisma.supportThread.update({
      where: { id: threadId },
      data: { status: SupportThreadStatus.ACTIVE, acceptedAt: new Date(), acceptedById: adminId },
    });
    this.realtime.emitToUser(thread.userId, 'support:accepted', { threadId });
    await this.notifications.create({
      userId: thread.userId,
      kind: NotificationKind.MESSAGE,
      titleAr: 'فريق الدعم معك الآن',
      titleEn: 'Support is with you now',
      bodyAr: 'قبل فريق الدعم محادثتك ويمكنك الآن إرسال رسائلك',
      bodyEn: 'The support team accepted your conversation — you can chat freely now',
    });
    return updated;
  }

  async sendAdminMessage(threadId: string, adminId: string, text: string) {
    const body = text.trim();
    if (!body) throw new BadRequestException('Write a message');
    const thread = await this.prisma.supportThread.findUnique({ where: { id: threadId } });
    if (!thread) throw new NotFoundException('Conversation not found');
    if (thread.status === SupportThreadStatus.CLOSED) {
      throw new ForbiddenException('This conversation is closed');
    }
    const message = await this.prisma.supportMessage.create({
      data: { threadId, senderId: adminId, text: body, fromAdmin: true },
      include: MESSAGE_INCLUDE,
    });
    this.realtime.emitToUser(thread.userId, 'support:message', { ...message, threadId });
    await this.notifications.create({
      userId: thread.userId,
      kind: NotificationKind.MESSAGE,
      titleAr: 'رسالة من فريق الدعم',
      titleEn: 'Message from support',
      bodyAr: body,
      bodyEn: body,
    });
    return message;
  }

  async close(threadId: string, adminId: string) {
    const thread = await this.prisma.supportThread.findUnique({ where: { id: threadId } });
    if (!thread) throw new NotFoundException('Conversation not found');
    if (thread.status === SupportThreadStatus.CLOSED) return thread;
    const updated = await this.prisma.supportThread.update({
      where: { id: threadId },
      data: { status: SupportThreadStatus.CLOSED, closedAt: new Date(), closedById: adminId },
    });
    this.realtime.emitToUser(thread.userId, 'support:closed', { threadId });
    return updated;
  }

  /** Every admin dashboard session gets pending/new-message pushes — support
   * isn't assigned to one admin, so all of them see it live. */
  private notifyAdmins(event: string, payload: unknown) {
    this.realtime.emitToRole('ADMIN', event, payload);
  }
}
