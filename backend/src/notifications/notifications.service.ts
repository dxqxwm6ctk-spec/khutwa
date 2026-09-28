import { Injectable, NotFoundException } from '@nestjs/common';
import { DevicePlatform, NotificationKind } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

interface CreateNotificationInput {
  userId: string;
  kind: NotificationKind;
  titleAr: string;
  titleEn: string;
  bodyAr: string;
  bodyEn: string;
}

@Injectable()
export class NotificationsService {
  constructor(private prisma: PrismaService) {}

  /** The one place that inserts a Notification row — the WhatsApp and push
   * outboxes both poll this table, so anything created here is delivered
   * through both channels (where configured) without the caller knowing
   * about either. Used directly by chat and support for the "new message"
   * notification; booking/payout/etc. call sites predate this and still
   * insert via Prisma directly (see appointments.service.ts and friends). */
  create(input: CreateNotificationInput) {
    return this.prisma.notification.create({ data: input });
  }

  /** Registers (or refreshes) a device for push. Keyed on the token itself:
   * a token that resurfaces under a different user (a logout/login with a
   * different account on the same device) is simply reassigned, since a
   * stale registration under the old user would otherwise misdeliver. */
  async registerDevice(userId: string, token: string, platform: DevicePlatform) {
    await this.prisma.deviceToken.upsert({
      where: { token },
      create: { userId, token, platform },
      update: { userId, platform, lastSeenAt: new Date() },
    });
    return { ok: true };
  }

  async unregisterDevice(userId: string, token: string) {
    await this.prisma.deviceToken.deleteMany({ where: { userId, token } });
    return { ok: true };
  }

  list(userId: string) {
    return this.prisma.notification.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
      take: 50,
    });
  }

  async markRead(userId: string, id: string) {
    const existing = await this.prisma.notification.findFirst({ where: { id, userId } });
    if (!existing) throw new NotFoundException('Notification not found');
    return this.prisma.notification.update({ where: { id }, data: { isRead: true } });
  }

  async markAllRead(userId: string) {
    const { count } = await this.prisma.notification.updateMany({
      where: { userId, isRead: false },
      data: { isRead: true },
    });
    return { ok: true, count };
  }
}
