import { Injectable } from '@nestjs/common';
import { PayoutStatus } from '@prisma/client';
import { currentMonth, monthRange } from '../config/month';
import { SettingsService } from '../config/settings.service';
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
  constructor(
    private prisma: PrismaService,
    private settings: SettingsService,
  ) {}

  private sessions(therapistId: string, since: Date, until?: Date) {
    return this.prisma.commission.findMany({
      where: { therapistId, createdAt: { gte: since, ...(until ? { lt: until } : {}) } },
      select: { amount: true, lateFees: true, status: true, createdAt: true, appointment: { select: { fee: true, transportFee: true } } },
    });
  }

  /** Figures for [month] ("YYYY-MM", Amman time; default this month). The
   * "ThisMonth" fields refer to that month; the owed balance and the weekly
   * chart are always as of now. */
  async summary(therapistId: string, month = currentMonth()) {
    const range = monthRange(month);
    const now = Date.now();
    const chartStart = new Date(now - WEEKLY_BUCKETS * WEEK_MS);

    const monthKey = month;
    const dueDays = await this.settings.commissionDueDays();
    const overdueBefore = new Date(now - dueDays * 24 * 60 * 60 * 1000);
    const [monthRows, recent, owed, overdue] = await Promise.all([
      this.sessions(therapistId, range.from, range.to),
      this.sessions(therapistId, chartStart),
      this.prisma.commission.aggregate({
        where: { therapistId, status: PayoutStatus.PENDING },
        _sum: { amount: true },
        _count: { id: true },
        _min: { createdAt: true },
      }),
      this.prisma.commission.aggregate({
        where: { therapistId, status: PayoutStatus.PENDING, createdAt: { lt: overdueBefore } },
        _sum: { amount: true },
      }),
    ]);
    const oldest = owed._min.createdAt;

    // Cash taken from patients: fee + transport + any late-cancellation fees
    // collected on the visit (those are passed on to Khutwa in full).
    const collected = (rows: typeof monthRows) =>
      rows.reduce((s, r) => s + r.appointment.fee + r.appointment.transportFee + r.lateFees, 0);
    // Commission an admin waived stays with the therapist.
    const owes = (r: (typeof monthRows)[number]) => (r.status === PayoutStatus.WAIVED ? 0 : r.amount);
    const commission = (rows: typeof monthRows) => rows.reduce((s, r) => s + owes(r), 0);

    // Six rolling 7-day buckets of net earnings, oldest first.
    const weekly = Array.from({ length: WEEKLY_BUCKETS }, () => 0);
    for (const r of recent) {
      const age = Math.min(WEEKLY_BUCKETS - 1, Math.max(0, Math.floor((now - r.createdAt.getTime()) / WEEK_MS)));
      weekly[WEEKLY_BUCKETS - 1 - age] += r.appointment.fee + r.appointment.transportFee + r.lateFees - owes(r);
    }

    const net = collected(monthRows) - commission(monthRows);
    return {
      month: monthKey,
      sessionsThisMonth: monthRows.length,
      collectedThisMonth: collected(monthRows),
      commissionThisMonth: commission(monthRows),
      netThisMonth: net,
      averageNetPerSession: monthRows.length ? Math.round((net / monthRows.length) * 100) / 100 : 0,
      owedToPlatform: owed._sum.amount ?? 0,
      owedCount: owed._count.id,
      // The oldest unpaid commission falls due [dueDays] after its session.
      dueDays,
      nextDueAt: oldest ? new Date(oldest.getTime() + dueDays * 24 * 60 * 60 * 1000) : null,
      overdueAmount: overdue._sum.amount ?? 0,
      weekly,
    };
  }

  /** Completed sessions, newest first, with what was collected and owed:
   * the latest 50, or all of [month] ("YYYY-MM") when given. */
  list(therapistId: string, month?: string) {
    const range = month ? monthRange(month) : null;
    return this.prisma.commission.findMany({
      where: { therapistId, ...(range ? { createdAt: { gte: range.from, lt: range.to } } : {}) },
      orderBy: { createdAt: 'desc' },
      take: range ? 500 : 50,
      select: {
        id: true,
        amount: true,
        pct: true,
        lateFees: true,
        status: true,
        note: true,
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
