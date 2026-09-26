import { Injectable } from '@nestjs/common';
import { PayoutStatus } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

const WEEKLY_BUCKETS = 6;

@Injectable()
export class PayoutsService {
  constructor(private prisma: PrismaService) {}

  async summary(therapistId: string) {
    const startOfMonth = new Date();
    startOfMonth.setDate(1);
    startOfMonth.setHours(0, 0, 0, 0);

    // Six rolling 7-day buckets ending now, oldest first — feeds the
    // earnings bar chart without the client needing raw payout history.
    const now = Date.now();
    const weekMs = 7 * 24 * 60 * 60 * 1000;
    const chartStart = new Date(now - WEEKLY_BUCKETS * weekMs);

    const [agg, sessionsThisMonth, pending, recent] = await Promise.all([
      this.prisma.payout.aggregate({
        where: { therapistId, createdAt: { gte: startOfMonth } },
        _sum: { amount: true },
        _count: { id: true },
      }),
      this.prisma.appointment.count({
        where: { therapistId, status: 'DONE', updatedAt: { gte: startOfMonth } },
      }),
      this.prisma.payout.aggregate({
        where: { therapistId, status: PayoutStatus.PENDING },
        _sum: { amount: true },
      }),
      this.prisma.payout.findMany({
        where: { therapistId, createdAt: { gte: chartStart } },
        select: { amount: true, createdAt: true },
      }),
    ]);

    const weekly = Array.from({ length: WEEKLY_BUCKETS }, () => 0);
    for (const p of recent) {
      const age = Math.floor((now - p.createdAt.getTime()) / weekMs);
      const idx = WEEKLY_BUCKETS - 1 - Math.min(Math.max(age, 0), WEEKLY_BUCKETS - 1);
      weekly[idx] += p.amount;
    }

    const total = agg._sum.amount ?? 0;
    const count = agg._count.id;
    return {
      totalThisMonth: total,
      sessionsThisMonth,
      averagePerSession: count > 0 ? Math.round((total / count) * 100) / 100 : 0,
      pendingAmount: pending._sum.amount ?? 0,
      weekly,
    };
  }

  list(therapistId: string) {
    return this.prisma.payout.findMany({
      where: { therapistId },
      orderBy: { createdAt: 'desc' },
      take: 50,
      include: {
        appointment: {
          select: {
            scheduledAt: true,
            paymentCollection: true,
            patient: { select: { name: true } },
          },
        },
      },
    });
  }

  async requestPayout(therapistId: string) {
    const pending = await this.prisma.payout.findMany({
      where: { therapistId, status: PayoutStatus.PENDING },
    });
    if (!pending.length) {
      return { ok: true, settledAmount: 0, settledCount: 0 };
    }
    const settledAmount = pending.reduce((sum, p) => sum + p.amount, 0);
    await this.prisma.payout.updateMany({
      where: { id: { in: pending.map((p) => p.id) } },
      data: { status: PayoutStatus.SETTLED, settledAt: new Date() },
    });
    return { ok: true, settledAmount, settledCount: pending.length };
  }
}
