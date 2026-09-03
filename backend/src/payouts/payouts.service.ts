import { Injectable } from '@nestjs/common';
import { PayoutStatus } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class PayoutsService {
  constructor(private prisma: PrismaService) {}

  async summary(therapistId: string) {
    const startOfMonth = new Date();
    startOfMonth.setDate(1);
    startOfMonth.setHours(0, 0, 0, 0);

    const [agg, sessionsThisMonth] = await Promise.all([
      this.prisma.payout.aggregate({
        where: { therapistId, createdAt: { gte: startOfMonth } },
        _sum: { amount: true },
        _count: { id: true },
      }),
      this.prisma.appointment.count({
        where: { therapistId, status: 'DONE', updatedAt: { gte: startOfMonth } },
      }),
    ]);

    const total = agg._sum.amount ?? 0;
    const count = agg._count.id;
    return {
      totalThisMonth: total,
      sessionsThisMonth,
      averagePerSession: count > 0 ? Math.round((total / count) * 100) / 100 : 0,
    };
  }

  list(therapistId: string) {
    return this.prisma.payout.findMany({
      where: { therapistId },
      orderBy: { createdAt: 'desc' },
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
