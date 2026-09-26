import { ForbiddenException, Injectable } from '@nestjs/common';
import { Role } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { RealtimeGateway } from '../realtime/realtime.gateway';

@Injectable()
export class ChatService {
  constructor(
    private prisma: PrismaService,
    private realtime: RealtimeGateway,
  ) {}

  /** ChatThread always stores patientId as the PATIENT-role party and
   * therapistId as the THERAPIST-role party, regardless of which side is
   * asking — this resolves the current user + the other party into that
   * fixed shape before any lookup/create. */
  private resolveParties(currentUser: { id: string; role: Role }, otherUserId: string) {
    if (currentUser.role === Role.THERAPIST) {
      return { patientId: otherUserId, therapistId: currentUser.id };
    }
    return { patientId: currentUser.id, therapistId: otherUserId };
  }

  /** Chat is only open between a patient and a therapist who have (or had)
   * a booking together, so an account can't message arbitrary users. */
  private async assertCanChat(currentUser: { id: string; role: Role }, otherUserId: string) {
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

  async getOrCreateThread(currentUser: { id: string; role: Role }, otherUserId: string) {
    const { patientId, therapistId } = await this.assertCanChat(currentUser, otherUserId);
    const thread = await this.prisma.chatThread.upsert({
      where: { patientId_therapistId: { patientId, therapistId } },
      create: { patientId, therapistId },
      update: {},
      include: {
        messages: {
          orderBy: { createdAt: 'desc' },
          take: 50,
          include: { sender: { select: { id: true, name: true, avatarInitials: true } } },
        },
      },
    });
    return { ...thread, messages: thread.messages.reverse() };
  }

  async sendMessage(currentUser: { id: string; role: Role }, otherUserId: string, text: string) {
    const { patientId, therapistId } = await this.assertCanChat(currentUser, otherUserId);
    const thread = await this.prisma.chatThread.upsert({
      where: { patientId_therapistId: { patientId, therapistId } },
      create: { patientId, therapistId },
      update: {},
    });
    const message = await this.prisma.chatMessage.create({
      data: { threadId: thread.id, senderId: currentUser.id, text },
      include: { sender: { select: { id: true, name: true, avatarInitials: true } } },
    });
    // Push to the other party (and the sender's other devices) at once.
    const event = { ...message, patientId, therapistId };
    this.realtime.emitToUser(otherUserId, 'chat:message', event);
    this.realtime.emitToUser(currentUser.id, 'chat:message', event);
    return message;
  }

  /** Whether the other party has the app open now (for the chat header).
   * Only answered for people the caller already has a thread with, so it
   * can't be used to probe arbitrary accounts. */
  async presence(currentUser: { id: string; role: Role }, otherUserId: string) {
    const { patientId, therapistId } = this.resolveParties(currentUser, otherUserId);
    const thread = await this.prisma.chatThread.findUnique({
      where: { patientId_therapistId: { patientId, therapistId } },
      select: { id: true },
    });
    return { online: thread ? this.realtime.isOnline(otherUserId) : false };
  }
}
