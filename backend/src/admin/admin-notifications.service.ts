import { Injectable, NotFoundException } from '@nestjs/common';
import { AdminNotificationKind } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { RealtimeGateway } from '../realtime/realtime.gateway';

interface CreateAdminNotificationInput {
  kind: AdminNotificationKind;
  titleAr: string;
  titleEn: string;
  bodyAr: string;
  bodyEn: string;
  link?: string;
}

/** The admin dashboard's own notification bell — deliberately separate from
 * NotificationsService, which drives the app-facing WhatsApp/push outbox.
 * Rows here are shared across every admin (there's no per-admin targeting,
 * same as the support inbox), and delivery is realtime-only: no polling
 * outbox, since the dashboard is either open (gets the socket event) or not
 * (sees it in the bell next time they open it). */
@Injectable()
export class AdminNotificationsService {
  constructor(
    private prisma: PrismaService,
    private realtime: RealtimeGateway,
  ) {}

  async create(input: CreateAdminNotificationInput) {
    const row = await this.prisma.adminNotification.create({ data: input });
    this.realtime.emitToRole('ADMIN', 'admin:notification', row);
    return row;
  }

  list() {
    return this.prisma.adminNotification.findMany({
      orderBy: { createdAt: 'desc' },
      take: 50,
    });
  }

  unreadCount() {
    return this.prisma.adminNotification.count({ where: { isRead: false } });
  }

  async markRead(id: string) {
    const existing = await this.prisma.adminNotification.findUnique({ where: { id } });
    if (!existing) throw new NotFoundException('Notification not found');
    return this.prisma.adminNotification.update({ where: { id }, data: { isRead: true } });
  }

  async markAllRead() {
    const { count } = await this.prisma.adminNotification.updateMany({
      where: { isRead: false },
      data: { isRead: true },
    });
    return { ok: true, count };
  }
}
