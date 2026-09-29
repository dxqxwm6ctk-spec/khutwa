import { Injectable } from '@nestjs/common';
import {
  AppointmentStatus,
  PayoutStatus,
  Role,
  VerificationStage,
} from '@prisma/client';
import { SettingsService } from '../config/settings.service';
import { PrismaService } from '../prisma/prisma.service';

export type InsightsRange = 'week' | 'month' | 'quarter';

const DAY_MS = 24 * 60 * 60 * 1000;
const RANGE_DAYS: Record<InsightsRange, number> = { week: 7, month: 30, quarter: 90 };
const SPARK_BUCKETS = 10;
// One bar per day for week/month; 3-day bars for a quarter.
const CHART_BUCKETS: Record<InsightsRange, number> = { week: 7, month: 30, quarter: 30 };
// A therapist counts as on time when arrival is recorded within this window
// after the scheduled start.
const ON_TIME_GRACE_MS = 10 * 60 * 1000;
// A PENDING request older than this shows up as unfilled (the dashboard's
// bookings table uses the same 30 minutes).
const UNFILLED_ALERT_MS = 30 * 60 * 1000;

const FILLED_STATUSES: AppointmentStatus[] = [
  AppointmentStatus.CONFIRMED,
  AppointmentStatus.EN_ROUTE,
  AppointmentStatus.ARRIVED,
  AppointmentStatus.IN_SESSION,
  AppointmentStatus.DONE,
];

type Bi = [string, string];

interface Row {
  status: AppointmentStatus;
  createdAt: Date;
  scheduledAt: Date;
  fee: number;
  transportFee: number;
  promoDiscount: number;
  paymentMethod: string;
  paymentCollection: string | null;
  patientId: string;
  therapistId: string;
  mode: string;
  history: AppointmentStatus[];
  arrivedAt: Date | null;
}

const value = (r: Row) => r.fee + r.transportFee - r.promoDiscount;

/** Whether a therapist ever took the request (a patient cancelling after
 * confirmation still counts as filled). */
const wasFilled = (r: Row) =>
  FILLED_STATUSES.includes(r.status) || r.history.includes(AppointmentStatus.CONFIRMED);

const pct = (part: number, whole: number) => (whole === 0 ? 0 : Math.round((part / whole) * 1000) / 10);

/** Change of [cur] vs [prev] in percent; 0 when there is nothing to compare. */
const trend = (cur: number, prev: number) => (prev === 0 ? 0 : Math.round(((cur - prev) / prev) * 100));

/**
 * Everything the admin dashboard's Overview, Finance and Quality pages show,
 * computed from real bookings for one period and compared with the period
 * before it. Periods are rolling (the last 7/30/90 days ending now), so no
 * timezone assumptions are needed server-side.
 */
@Injectable()
export class InsightsService {
  constructor(
    private prisma: PrismaService,
    private settings: SettingsService,
  ) {}

  private async rows(from: Date, to: Date): Promise<Row[]> {
    const list = await this.prisma.appointment.findMany({
      where: { createdAt: { gte: from, lt: to } },
      select: {
        status: true,
        createdAt: true,
        scheduledAt: true,
        fee: true,
        transportFee: true,
        promoDiscount: true,
        paymentMethod: true,
        paymentCollection: true,
        patientId: true,
        therapistId: true,
        mode: true,
        statusHistory: { select: { status: true, createdAt: true } },
      },
    });
    return list.map((a) => ({
      ...a,
      history: a.statusHistory.map((h) => h.status),
      arrivedAt: a.statusHistory.find((h) => h.status === AppointmentStatus.ARRIVED)?.createdAt ?? null,
    }));
  }

  private buckets(from: Date, to: Date, n: number) {
    const size = (to.getTime() - from.getTime()) / n;
    return {
      starts: Array.from({ length: n }, (_, i) => new Date(from.getTime() + i * size)),
      index: (d: Date) => Math.min(n - 1, Math.max(0, Math.floor((d.getTime() - from.getTime()) / size))),
    };
  }

  private static heights(values: number[]) {
    const max = Math.max(...values, 0);
    return values.map((v) => (max === 0 ? 4 : Math.max(4, Math.round((v / max) * 100))));
  }

  async insights(range: InsightsRange) {
    const days = RANGE_DAYS[range] ?? RANGE_DAYS.month;
    const to = new Date();
    const from = new Date(to.getTime() - days * DAY_MS);
    const prevFrom = new Date(from.getTime() - days * DAY_MS);

    const chartBuckets = CHART_BUCKETS[range] ?? CHART_BUCKETS.month;
    const [cur, prev, therapists, reviews, prevReviews, earned, prevEarned] = await Promise.all([
      this.rows(from, to),
      this.rows(prevFrom, from),
      this.prisma.therapistProfile.findMany({
        select: {
          userId: true,
          areaAr: true,
          areaEn: true,
          rating: true,
          isAvailable: true,
          verificationStage: true,
          licenseValidUntil: true,
          user: { select: { name: true, avatarInitials: true } },
        },
      }),
      this.prisma.review.findMany({
        where: { createdAt: { gte: from, lt: to } },
        select: {
          stars: true,
          textAr: true,
          textEn: true,
          createdAt: true,
          appointmentId: true,
          therapist: { select: { user: { select: { name: true } } } },
          author: { select: { name: true } },
        },
        orderBy: { createdAt: 'desc' },
      }),
      this.prisma.review.aggregate({
        where: { createdAt: { gte: prevFrom, lt: from } },
        _avg: { stars: true },
      }),
      // Commission recorded for sessions completed in each period, at each
      // booking's own rate.
      this.prisma.commission.aggregate({
        where: { createdAt: { gte: from, lt: to }, status: { not: PayoutStatus.WAIVED } },
        _sum: { amount: true, baseAmount: true },
      }),
      this.prisma.commission.aggregate({
        where: { createdAt: { gte: prevFrom, lt: from }, status: { not: PayoutStatus.WAIVED } },
        _sum: { amount: true },
      }),
    ]);
    const revenue = earned._sum.amount ?? 0;
    const prevRevenue = prevEarned._sum.amount ?? 0;
    const byId = new Map(therapists.map((t) => [t.userId, t]));

    // ---- KPIs with trend and a 10-bucket sparkline ----
    const spark = this.buckets(from, to, SPARK_BUCKETS);
    const series = (pick: (r: Row) => number, rows = cur) => {
      const out = Array<number>(SPARK_BUCKETS).fill(0);
      for (const r of rows) out[spark.index(r.createdAt)] += pick(r);
      return out;
    };
    const done = (rows: Row[]) => rows.filter((r) => r.status === AppointmentStatus.DONE);
    const gmv = (rows: Row[]) => done(rows).reduce((s, r) => s + value(r), 0);
    const requests = (rows: Row[]) => rows.length;
    const fillRate = (rows: Row[]) => pct(rows.filter(wasFilled).length, rows.filter((r) => r.status !== AppointmentStatus.PENDING).length);
    const newPatients = await Promise.all([
      this.prisma.user.count({ where: { role: Role.PATIENT, createdAt: { gte: from, lt: to } } }),
      this.prisma.user.count({ where: { role: Role.PATIENT, createdAt: { gte: prevFrom, lt: from } } }),
    ]);
    const approved = therapists.filter((t) => t.verificationStage === VerificationStage.APPROVED);
    const fillBuckets = (() => {
      const filled = series((r) => (wasFilled(r) ? 1 : 0));
      const settled = series((r) => (r.status === AppointmentStatus.PENDING ? 0 : 1));
      return filled.map((f, i) => (settled[i] === 0 ? 0 : (f / settled[i]) * 100));
    })();

    const kpis = [
      {
        key: 'gmv',
        value: gmv(cur),
        kind: 'money',
        trendPct: trend(gmv(cur), gmv(prev)),
        foot: done(cur).length,
        spark: InsightsService.heights(series((r) => (r.status === AppointmentStatus.DONE ? value(r) : 0))),
      },
      {
        key: 'bookings',
        value: requests(cur),
        kind: 'count',
        trendPct: trend(requests(cur), requests(prev)),
        foot: done(cur).length,
        spark: InsightsService.heights(series(() => 1)),
      },
      {
        key: 'done',
        value: done(cur).length,
        kind: 'count',
        trendPct: trend(done(cur).length, done(prev).length),
        foot: 0,
        spark: InsightsService.heights(series((r) => (r.status === AppointmentStatus.DONE ? 1 : 0))),
      },
      {
        key: 'commission',
        value: revenue,
        kind: 'money',
        trendPct: trend(revenue, prevRevenue),
        foot: 0,
        spark: InsightsService.heights(Array(SPARK_BUCKETS).fill(1)),
      },
      {
        key: 'therapists',
        value: approved.filter((t) => t.isAvailable).length,
        kind: 'count',
        trendPct: 0,
        foot: approved.length,
        spark: InsightsService.heights(Array(SPARK_BUCKETS).fill(1)),
      },
      {
        key: 'fillRate',
        value: fillRate(cur),
        kind: 'pct',
        // Percentage-point change; nothing to compare against an empty period.
        trendPct: prev.some((r) => r.status !== AppointmentStatus.PENDING)
          ? Math.round(fillRate(cur) - fillRate(prev))
          : 0,
        foot: cur.filter((r) => !wasFilled(r) && r.status !== AppointmentStatus.PENDING).length,
        spark: InsightsService.heights(fillBuckets),
      },
      {
        key: 'newPatients',
        value: newPatients[0],
        kind: 'count',
        trendPct: trend(newPatients[0], newPatients[1]),
        foot: 0,
        spark: InsightsService.heights(Array(SPARK_BUCKETS).fill(1)),
      },
    ];

    // ---- Bookings chart: completed vs cancelled/declined per bucket ----
    const chartB = this.buckets(from, to, chartBuckets);
    const chartDone = Array<number>(chartBuckets).fill(0);
    const chartLost = Array<number>(chartBuckets).fill(0);
    for (const r of cur) {
      if (r.status === AppointmentStatus.DONE) chartDone[chartB.index(r.createdAt)]++;
      if (r.status === AppointmentStatus.CANCELLED || r.status === AppointmentStatus.DECLINED) {
        chartLost[chartB.index(r.createdAt)]++;
      }
    }
    const chartMax = Math.max(...chartDone.map((d, i) => d + chartLost[i]), 0);
    const chart = chartB.starts.map((start, i) => ({
      start,
      done: chartDone[i],
      lost: chartLost[i],
      doneH: chartMax === 0 ? 0 : Math.round((chartDone[i] / chartMax) * 100),
      lostH: chartMax === 0 ? 0 : Math.round((chartLost[i] / chartMax) * 100),
    }));

    // ---- Coverage by the therapist's service area ----
    const areaMap = new Map<string, { name: Bi; requests: number; filled: number; settled: number }>();
    for (const r of cur) {
      const t = byId.get(r.therapistId);
      if (!t) continue;
      const entry = areaMap.get(t.areaEn) ?? { name: [t.areaAr, t.areaEn] as Bi, requests: 0, filled: 0, settled: 0 };
      entry.requests++;
      if (r.status !== AppointmentStatus.PENDING) entry.settled++;
      if (wasFilled(r)) entry.filled++;
      areaMap.set(t.areaEn, entry);
    }
    const areas = [...areaMap.values()]
      .sort((a, b) => b.requests - a.requests)
      .slice(0, 8)
      .map((a) => ({ name: a.name, requests: a.requests, fillPct: pct(a.filled, a.settled) }));

    // ---- Things needing action right now ----
    const now = Date.now();
    const [unfilled, pendingPayouts, verifyQueue] = await Promise.all([
      this.prisma.appointment.findMany({
        where: { status: AppointmentStatus.PENDING, createdAt: { lt: new Date(now - UNFILLED_ALERT_MS) } },
        select: { createdAt: true },
        orderBy: { createdAt: 'asc' },
      }),
      this.prisma.commission.aggregate({
        where: { status: PayoutStatus.PENDING },
        _sum: { amount: true },
        _count: { id: true },
      }),
      this.prisma.therapistProfile.count({
        where: { verificationStage: { in: [VerificationStage.NEW, VerificationStage.REVIEW] }, submittedAt: { not: null } },
      }),
    ]);
    const expiredLicences = approved.filter((t) => t.licenseValidUntil && t.licenseValidUntil.getTime() < now);
    const lowReviews = reviews.filter((r) => r.stars <= 2);
    const alerts = [
      unfilled.length && {
        kind: 'unfilled',
        hot: true,
        count: unfilled.length,
        oldestMinutes: Math.round((now - unfilled[0].createdAt.getTime()) / 60000),
      },
      expiredLicences.length && {
        kind: 'licence',
        hot: true,
        count: expiredLicences.length,
        names: expiredLicences.slice(0, 3).map((t) => t.user.name),
      },
      lowReviews.length && { kind: 'lowReviews', hot: false, count: lowReviews.length },
      pendingPayouts._count.id && {
        kind: 'commissions',
        hot: false,
        count: pendingPayouts._count.id,
        amount: pendingPayouts._sum.amount ?? 0,
      },
      verifyQueue && { kind: 'verification', hot: false, count: verifyQueue },
    ].filter(Boolean);

    // ---- Top therapists by completed sessions ----
    const isOnTime = (r: Row) => !!r.arrivedAt && r.arrivedAt.getTime() <= r.scheduledAt.getTime() + ON_TIME_GRACE_MS;
    const perTherapist = new Map<string, { sessions: number; gmv: number; arrived: number; onTime: number }>();
    for (const r of done(cur)) {
      const e = perTherapist.get(r.therapistId) ?? { sessions: 0, gmv: 0, arrived: 0, onTime: 0 };
      e.sessions++;
      e.gmv += value(r);
      if (r.arrivedAt) e.arrived++;
      if (isOnTime(r)) e.onTime++;
      perTherapist.set(r.therapistId, e);
    }
    const leaders = [...perTherapist.entries()]
      .sort((a, b) => b[1].sessions - a[1].sessions || b[1].gmv - a[1].gmv)
      .slice(0, 5)
      .map(([id, e]) => {
        const t = byId.get(id);
        return {
          name: t?.user.name ?? '',
          initials: t?.user.avatarInitials ?? '',
          rating: t?.rating ?? 0,
          sessions: e.sessions,
          gmv: e.gmv,
          // null when no arrival was recorded (e.g. online sessions only).
          onTimePct: e.arrived ? pct(e.onTime, e.arrived) : null,
        };
      });

    // ---- Finance: how completed sessions were paid, and the platform cut ----
    const splitCounts = { cash: 0, card: 0, cliq: 0, wallet: 0 };
    for (const r of done(cur)) {
      const method =
        r.paymentCollection === 'CASH' ? 'cash' : r.paymentCollection === 'APP' ? (r.paymentMethod === 'CASH' ? 'card' : r.paymentMethod.toLowerCase()) : r.paymentMethod.toLowerCase();
      if (method in splitCounts) splitCounts[method as keyof typeof splitCounts]++;
    }
    const doneCount = done(cur).length;
    const paySplit = Object.entries(splitCounts)
      .filter(([, n]) => n > 0 || doneCount === 0)
      .map(([method, n]) => ({ method, count: n, pct: pct(n, doneCount) }));
    // Commission recorded in the period, plus the current rates from Settings.
    const takeRate = {
      homePct: await this.settings.commissionPct('HOME'),
      onlinePct: await this.settings.commissionPct('ONLINE'),
      revenue,
      effectivePct: pct(revenue, earned._sum.baseAmount ?? 0),
    };

    // ---- Quality ----
    const ratingDist = [5, 4, 3, 2, 1].map((stars) => {
      const count = reviews.filter((r) => r.stars === stars).length;
      return { stars, count, pct: pct(count, reviews.length) };
    });
    const avgRating = reviews.length ? reviews.reduce((s, r) => s + r.stars, 0) / reviews.length : 0;
    const arrived = cur.filter((r) => r.arrivedAt);
    const onTime = arrived.filter(isOnTime);
    const prevArrived = prev.filter((r) => r.arrivedAt);
    const cancelled = cur.filter((r) => r.status === AppointmentStatus.CANCELLED);
    const prevCancelled = prev.filter((r) => r.status === AppointmentStatus.CANCELLED);
    const donePatients = new Set(done(cur).map((r) => r.patientId));
    const repeatCounts = donePatients.size
      ? await this.prisma.appointment.groupBy({
          by: ['patientId'],
          where: { patientId: { in: [...donePatients] }, status: AppointmentStatus.DONE },
          _count: { id: true },
        })
      : [];
    const repeat = repeatCounts.filter((g) => g._count.id > 1).length;
    const quality = {
      avgRating: Math.round(avgRating * 10) / 10,
      avgRatingPrev: Math.round((prevReviews._avg.stars ?? 0) * 10) / 10,
      reviewCount: reviews.length,
      onTimePct: pct(onTime.length, arrived.length),
      onTimePctPrev: prevArrived.length ? pct(prevArrived.filter(isOnTime).length, prevArrived.length) : null,
      arrivedCount: arrived.length,
      cancelPct: pct(cancelled.length, cur.length),
      cancelPctPrev: prev.length ? pct(prevCancelled.length, prev.length) : null,
      repeatPct: pct(repeat, donePatients.size),
      ratingDist,
      lowReviews: reviews
        .filter((r) => r.stars <= 3)
        .slice(0, 20)
        .map((r) => ({
          stars: r.stars,
          textAr: r.textAr,
          textEn: r.textEn,
          createdAt: r.createdAt,
          therapist: r.therapist.user.name,
          patient: r.author.name,
          appointmentId: r.appointmentId,
        })),
    };

    return { range, from, to, kpis, chart, areas, alerts, leaders, paySplit, takeRate, quality };
  }
}
