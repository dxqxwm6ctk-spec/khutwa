import { Injectable } from '@nestjs/common';
import { Role } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class ChatService {
  constructor(private prisma: PrismaService) {}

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

  async getOrCreateThread(currentUser: { id: string; role: Role }, otherUserId: string) {
    const { patientId, therapistId } = this.resolveParties(currentUser, otherUserId);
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
    const { patientId, therapistId } = this.resolveParties(currentUser, otherUserId);
    const thread = await this.prisma.chatThread.upsert({
      where: { patientId_therapistId: { patientId, therapistId } },
      create: { patientId, therapistId },
      update: {},
    });
    return this.prisma.chatMessage.create({
      data: { threadId: thread.id, senderId: currentUser.id, text },
      include: { sender: { select: { id: true, name: true, avatarInitials: true } } },
    });
  }
}
