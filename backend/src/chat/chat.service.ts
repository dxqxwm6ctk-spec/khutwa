import { BadRequestException, ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { NotificationKind, Role } from '@prisma/client';
import { ALLOWED_TYPES, LINK_TTL, MAX_FILE_BYTES, uploadName } from '../appointments/files.service';
import { NotificationsService } from '../notifications/notifications.service';
import { PrismaService } from '../prisma/prisma.service';
import { RealtimeGateway } from '../realtime/realtime.gateway';

/** What a message carries in every response: never the attachment bytes. */
const MESSAGE_INCLUDE = {
  sender: { select: { id: true, name: true, avatarInitials: true } },
  attachment: { select: { id: true, name: true, mimeType: true, sizeBytes: true } },
} as const;

type ChatUser = { id: string; role: Role };
type UploadedFile = { buffer: Buffer; mimetype: string; size: number; originalname: string };

@Injectable()
export class ChatService {
  constructor(
    private prisma: PrismaService,
    private realtime: RealtimeGateway,
    private jwt: JwtService,
    private notifications: NotificationsService,
  ) {}

  /** ChatThread always stores patientId as the PATIENT-role party and
   * therapistId as the THERAPIST-role party, regardless of which side is
   * asking — this resolves the current user + the other party into that
   * fixed shape before any lookup/create. */
  private resolveParties(currentUser: ChatUser, otherUserId: string) {
    if (currentUser.role === Role.THERAPIST) {
      return { patientId: otherUserId, therapistId: currentUser.id };
    }
    return { patientId: currentUser.id, therapistId: otherUserId };
  }

  /** Chat is only open between a patient and a therapist who have (or had)
   * a booking together, so an account can't message arbitrary users. */
  private async assertCanChat(currentUser: ChatUser, otherUserId: string) {
    if (currentUser.role !== Role.PATIENT && currentUser.role !== Role.THERAPIST) {
      throw new ForbiddenException('Chat is for patients and therapists');
    }
    const { patientId, therapistId } = this.resolveParties(currentUser, otherUserId);
    const booking = await this.prisma.appointment.findFirst({
      where: { patientId, therapistId },
      select: { id: true },
    });
    if (!booking) throw new ForbiddenException('You can only message people you have a booking with');
    return { patientId, therapistId };
  }

  async getOrCreateThread(currentUser: ChatUser, otherUserId: string) {
    const { patientId, therapistId } = await this.assertCanChat(currentUser, otherUserId);
    const thread = await this.prisma.chatThread.upsert({
      where: { patientId_therapistId: { patientId, therapistId } },
      create: { patientId, therapistId },
      update: {},
      include: {
        messages: {
          orderBy: { createdAt: 'desc' },
          take: 50,
          include: MESSAGE_INCLUDE,
        },
      },
    });
    return { ...thread, messages: thread.messages.reverse() };
  }

  /** Sends [text], optionally with a photo or PDF (then [text] may be empty). */
  async sendMessage(currentUser: ChatUser, otherUserId: string, text: string, file?: UploadedFile) {
    const body = text.trim();
    if (!body && !file) throw new BadRequestException('Write a message or attach a file');
    if (file) {
      if (!ALLOWED_TYPES[file.mimetype]) throw new BadRequestException('Only images (JPG, PNG, WEBP, HEIC) and PDF files are allowed');
      if (file.size > MAX_FILE_BYTES) throw new BadRequestException('Files must be 5 MB or smaller');
    }
    const { patientId, therapistId } = await this.assertCanChat(currentUser, otherUserId);
    const thread = await this.prisma.chatThread.upsert({
      where: { patientId_therapistId: { patientId, therapistId } },
      create: { patientId, therapistId },
      update: {},
    });
    const message = await this.prisma.chatMessage.create({
      data: {
        threadId: thread.id,
        senderId: currentUser.id,
        text: body,
        ...(file && {
          attachment: {
            create: {
              name: (uploadName(file.originalname) || (ALLOWED_TYPES[file.mimetype] === 'PDF' ? 'Report' : 'Photo')).slice(0, 80),
              mimeType: file.mimetype,
              sizeBytes: file.size,
              data: file.buffer,
            },
          },
        }),
      },
      include: MESSAGE_INCLUDE,
    });
    // Push to the other party (and the sender's other devices) at once.
    const event = { ...message, patientId, therapistId };
    this.realtime.emitToUser(otherUserId, 'chat:message', event);
    this.realtime.emitToUser(currentUser.id, 'chat:message', event);
    const preview = body || (file ? (ALLOWED_TYPES[file.mimetype] === 'PDF' ? 'مرفق' : 'صورة') : '');
    const previewEn = body || (file ? (ALLOWED_TYPES[file.mimetype] === 'PDF' ? 'Attachment' : 'Photo') : '');
    await this.notifications.create({
      userId: otherUserId,
      kind: NotificationKind.MESSAGE,
      titleAr: `رسالة من ${message.sender.name}`,
      titleEn: `Message from ${message.sender.name}`,
      bodyAr: preview,
      bodyEn: previewEn,
    });
    return message;
  }

  /** The caller has seen the thread: stamps the other party's unread
   * messages and tells the sender, so their bubbles can show "Read". */
  async markRead(currentUser: ChatUser, otherUserId: string) {
    const { patientId, therapistId } = this.resolveParties(currentUser, otherUserId);
    const thread = await this.prisma.chatThread.findUnique({
      where: { patientId_therapistId: { patientId, therapistId } },
      select: { id: true },
    });
    if (!thread) return { count: 0, readAt: null };
    const readAt = new Date();
    const { count } = await this.prisma.chatMessage.updateMany({
      where: { threadId: thread.id, senderId: otherUserId, readAt: null },
      data: { readAt },
    });
    if (count) {
      this.realtime.emitToUser(otherUserId, 'chat:read', { threadId: thread.id, readerId: currentUser.id, readAt, patientId, therapistId });
    }
    return { count, readAt: count ? readAt : null };
  }

  /** A 10-minute link that opens a chat attachment without logging in. */
  async attachmentLink(currentUser: ChatUser, attachmentId: string) {
    const file = await this.prisma.chatAttachment.findUnique({
      where: { id: attachmentId },
      select: { id: true, message: { select: { thread: { select: { patientId: true, therapistId: true } } } } },
    });
    const t = file?.message.thread;
    if (!file || !t || (t.patientId !== currentUser.id && t.therapistId !== currentUser.id)) {
      throw new NotFoundException('File not found');
    }
    const token = await this.jwt.signAsync({ typ: 'chatfile', fid: file.id }, { expiresIn: LINK_TTL });
    return { url: `/api/chat/attachments/${file.id}?token=${encodeURIComponent(token)}` };
  }

  async downloadAttachment(attachmentId: string, token: string | undefined) {
    try {
      const payload = await this.jwt.verifyAsync(token ?? '');
      if (payload.typ !== 'chatfile' || payload.fid !== attachmentId) throw new Error('wrong file');
    } catch {
      throw new ForbiddenException('This link has expired — open the file again from the chat');
    }
    const file = await this.prisma.chatAttachment.findUnique({ where: { id: attachmentId } });
    if (!file) throw new NotFoundException('File not found');
    return file;
  }

  /** Whether the other party has the app open now (for the chat header).
   * Only answered for people the caller already has a thread with, so it
   * can't be used to probe arbitrary accounts. */
  async presence(currentUser: ChatUser, otherUserId: string) {
    const { patientId, therapistId } = this.resolveParties(currentUser, otherUserId);
    const thread = await this.prisma.chatThread.findUnique({
      where: { patientId_therapistId: { patientId, therapistId } },
      select: { id: true },
    });
    return { online: thread ? this.realtime.isOnline(otherUserId) : false };
  }
}
