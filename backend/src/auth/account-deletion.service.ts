import { BadRequestException, ConflictException, Injectable } from '@nestjs/common';
import { AppointmentStatus, Role } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

const ACTIVE_STATUSES: AppointmentStatus[] = [
  AppointmentStatus.PENDING,
  AppointmentStatus.CONFIRMED,
  AppointmentStatus.EN_ROUTE,
  AppointmentStatus.ARRIVED,
  AppointmentStatus.IN_SESSION,
];

/**
 * Self-service account deletion. Everything personal is erased: profile
 * fields, addresses, family members, chats (with attachments), support
 * conversations, notifications, devices, exercise logs, uploaded documents
 * and booking files. What remains is an anonymous "deleted account" row —
 * past bookings, commissions and payouts reference it and are financial
 * records the other party (and Khutwa) must keep, so they stay, stripped of
 * the patient's notes and condition text. Reviews keep their stars (the
 * therapist's rating) but lose their text.
 */
@Injectable()
export class AccountDeletionService {
  constructor(private prisma: PrismaService) {}

  async deleteAccount(userId: string) {
    const user = await this.prisma.user.findUnique({ where: { id: userId } });
    if (!user || user.deletedAt) return { ok: true };
    if (user.role === Role.ADMIN) {
      throw new BadRequestException('Dashboard team accounts are removed from the dashboard');
    }
    const active = await this.prisma.appointment.count({
      where: { status: { in: ACTIVE_STATUSES }, OR: [{ patientId: userId }, { therapistId: userId }] },
    });
    if (active) {
      throw new ConflictException({
        message: 'Finish or cancel your active bookings before deleting your account',
        code: 'ACTIVE_BOOKINGS',
      });
    }

    const chatThreads = await this.prisma.chatThread.findMany({
      where: { OR: [{ patientId: userId }, { therapistId: userId }] },
      select: { id: true },
    });
    const chatThreadIds = chatThreads.map((t) => t.id);
    const supportThreads = await this.prisma.supportThread.findMany({ where: { userId }, select: { id: true } });
    const supportThreadIds = supportThreads.map((t) => t.id);

    await this.prisma.$transaction([
      this.prisma.refreshToken.deleteMany({ where: { userId } }),
      this.prisma.deviceToken.deleteMany({ where: { userId } }),
      this.prisma.notification.deleteMany({ where: { userId } }),
      this.prisma.bookmark.deleteMany({ where: { OR: [{ userId }, { therapistId: userId }] } }),
      this.prisma.familyMember.deleteMany({ where: { userId } }),
      this.prisma.address.deleteMany({ where: { userId } }),
      this.prisma.patientExerciseLog.deleteMany({ where: { patientId: userId } }),
      // Attachments cascade from their message.
      this.prisma.chatMessage.deleteMany({ where: { threadId: { in: chatThreadIds } } }),
      this.prisma.chatThread.deleteMany({ where: { id: { in: chatThreadIds } } }),
      this.prisma.supportMessage.deleteMany({ where: { threadId: { in: supportThreadIds } } }),
      this.prisma.supportThread.deleteMany({ where: { id: { in: supportThreadIds } } }),
      this.prisma.appointmentFile.deleteMany({ where: { appointment: { patientId: userId } } }),
      this.prisma.appointment.updateMany({
        where: { patientId: userId },
        data: { conditionAr: '', conditionEn: '', patientNoteAr: null, patientNoteEn: null },
      }),
      this.prisma.review.updateMany({ where: { authorId: userId }, data: { textAr: '', textEn: '' } }),
      this.prisma.therapistDocument.deleteMany({ where: { therapistId: userId } }),
      this.prisma.therapistPhoto.deleteMany({ where: { therapistId: userId } }),
      this.prisma.therapistBlock.deleteMany({ where: { therapistId: userId } }),
      this.prisma.therapistProfile.updateMany({
        where: { userId },
        data: { isAvailable: false, bioAr: '', bioEn: '', licenseNumber: null, lat: null, lng: null, photoUpdatedAt: null },
      }),
      ...(user.phone ? [this.prisma.otpCode.deleteMany({ where: { phone: user.phone } })] : []),
      this.prisma.user.update({
        where: { id: userId },
        data: {
          name: 'حساب محذوف',
          nameEn: 'Deleted account',
          phone: null,
          phoneVerifiedAt: null,
          email: null,
          firebaseUid: null,
          avatarInitials: null,
          deletedAt: new Date(),
        },
      }),
    ]);
    return { ok: true };
  }
}
