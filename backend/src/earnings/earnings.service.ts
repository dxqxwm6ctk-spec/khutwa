import { Injectable } from '@nestjs/common';
import { PayoutStatus } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

const WEEKLY_BUCKETS = 6;
const WEEK_MS = 7 * 24 * 60 * 60 * 1000;

/**
 * A therapist's earnings under cash payment: the patient pays the therapist
 * (session fee + transport), and the therapist owes Khutwa the commission
 * recorded when the session was closed.
 */
@Injectable()
export class EarningsService {
  constructor(private prisma: PrismaService) {}

  private sessions(therapistId: string, since: Date) {
    return this.prisma.commission.findMany({
      where: { therapistId, createdAt: { gte: since } },
      select: { amount: true, lateFees: true, createdAt: true, appointment: { select: { fee: true, transportFee: true } } },
    });
  }

  async summary(therapistId: string) {
    const startOfMonth = new Date();
    startOfMonth.setDate(1);
    startOfMonth.setHours(0, 0, 0, 0);
    const now = Date.now();
    const chartStart = new Date(now - WEEKLY_BUCKETS * WEEK_MS);

    const [month, recent, owed] = await Promise.all([
      this.sessions(therapistId, startOfMonth),
      this.sessions(therapistId, chartStart),
      this.prisma.commission.aggregate({
        where: { therapistId, status: PayoutStatus.PENDING },
        _sum: { amount: true },
        _count: { id: true },
      }),
    ]);

    // Cash taken from patients: fee + transport + any late-cancellation fees
    // collected on the visit (those are passed on to Khutwa in full).
    const collected = (rows: typeof month) =>
      rows.reduce((s, r) => s + r.appointment.fee + r.appointment.transportFee + r.lateFees, 0);
    const commission = (rows: typeof month) => rows.reduce((s, r) => s + r.amount, 0);

    // Six rolling 7-day buckets of net earnings, oldest first.
    const weekly = Array.from({ length: WEEKLY_BUCKETS }, () => 0);
    for (const r of recent) {
      const age = Math.min(WEEKLY_BUCKETS - 1, Math.max(0, Math.floor((now - r.createdAt.getTime()) / WEEK_MS)));
      weekly[WEEKLY_BUCKETS - 1 - age] += r.appointment.fee + r.appointment.transportFee + r.lateFees - r.amount;
    }

    const net = collected(month) - commission(month);
    return {
      sessionsThisMonth: month.length,
      collectedThisMonth: collected(month),
      commissionThisMonth: commission(month),
      netThisMonth: net,
      averageNetPerSession: month.length ? Math.round((net / month.length) * 100) / 100 : 0,
      owedToPlatform: owed._sum.amount ?? 0,
      owedCount: owed._count.id,
      weekly,
    };
  }

  /** Completed sessions, newest first, with what was collected and owed. */
  list(therapistId: string) {
    return this.prisma.commission.findMany({
      where: { therapistId },
      orderBy: { createdAt: 'desc' },
      take: 50,
      select: {
        id: true,
        amount: true,
        pct: true,
        lateFees: true,
        status: true,
        createdAt: true,
        settledAt: true,
        appointment: {
          select: {
            id: true,
            scheduledAt: true,
            fee: true,
            transportFee: true,
            patient: { select: { name: true } },
          },
        },
      },
    });
  }
}
