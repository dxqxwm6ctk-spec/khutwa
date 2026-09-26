import { ConflictException } from '@nestjs/common';
import { AppointmentStatus, Prisma } from '@prisma/client';

/** Statuses that occupy a therapist's calendar. */
export const OCCUPYING_STATUSES: AppointmentStatus[] = [
  AppointmentStatus.PENDING,
  AppointmentStatus.CONFIRMED,
  AppointmentStatus.EN_ROUTE,
  AppointmentStatus.ARRIVED,
  AppointmentStatus.IN_SESSION,
];

/** Bookable start times (local wall-clock, 90 minutes apart). The app reads
 * these from GET /config so both sides agree on the grid. */
export const SLOT_TIMES = ['09:00', '10:30', '12:00', '14:00', '16:00', '17:30', '19:00', '20:30'];

/** Days ahead the booking screen offers. */
export const BOOKING_DAYS = 7;

/**
 * First free slot for each therapist within the booking window, for a
 * patient whose local time is UTC + [utcOffsetMinutes]. A slot is free when a
 * [durationMinutes] visit starting then overlaps no active appointment or
 * blocked period. Returns therapistId -> start (or null when fully booked).
 */
export async function nextAvailableSlots(
  prisma: Prisma.TransactionClient,
  therapistIds: string[],
  utcOffsetMinutes: number,
  durationMinutes = 60,
): Promise<Map<string, Date | null>> {
  const result = new Map<string, Date | null>();
  if (!therapistIds.length) return result;
  const now = Date.now();
  const offsetMs = utcOffsetMinutes * 60_000;
  // Local midnight today, as an absolute instant.
  const localNow = new Date(now + offsetMs);
  const dayStart = Date.UTC(localNow.getUTCFullYear(), localNow.getUTCMonth(), localNow.getUTCDate()) - offsetMs;
  const windowEnd = new Date(dayStart + BOOKING_DAYS * 24 * 60 * 60 * 1000);

  const [appointments, blocks] = await Promise.all([
    prisma.appointment.findMany({
      where: {
        therapistId: { in: therapistIds },
        status: { in: OCCUPYING_STATUSES },
        scheduledAt: { gte: new Date(now - MAX_DURATION_MS), lt: windowEnd },
      },
      select: { therapistId: true, scheduledAt: true, durationMinutes: true },
    }),
    prisma.therapistBlock.findMany({
      where: { therapistId: { in: therapistIds }, start: { lt: windowEnd }, end: { gt: new Date(now) } },
      select: { therapistId: true, start: true, end: true },
    }),
  ]);
  const busy = new Map<string, [number, number][]>();
  for (const a of appointments) {
    const start = a.scheduledAt.getTime();
    (busy.get(a.therapistId) ?? busy.set(a.therapistId, []).get(a.therapistId)!).push([start, start + a.durationMinutes * 60_000]);
  }
  for (const b of blocks) {
    (busy.get(b.therapistId) ?? busy.set(b.therapistId, []).get(b.therapistId)!).push([b.start.getTime(), b.end.getTime()]);
  }

  const candidates: number[] = [];
  for (let d = 0; d < BOOKING_DAYS; d++) {
    for (const slot of SLOT_TIMES) {
      const [h, m] = slot.split(':').map(Number);
      const start = dayStart + d * 24 * 60 * 60 * 1000 + (h * 60 + m) * 60_000;
      if (start > now) candidates.push(start);
    }
  }
  for (const id of therapistIds) {
    const ranges = busy.get(id) ?? [];
    const free = candidates.find((start) => {
      const end = start + durationMinutes * 60_000;
      return !ranges.some(([s, e]) => s < end && e > start);
    });
    result.set(id, free === undefined ? null : new Date(free));
  }
  return result;
}

// Matches the DTO's @Max(180) on durationMinutes: the longest appointment
// that could still overlap a new one starting later.
const MAX_DURATION_MS = 180 * 60 * 1000;

/**
 * Takes the per-therapist lock for the rest of transaction [tx], then throws
 * a ConflictException if [start, end) overlaps an active appointment (other
 * than [excludeId]) or a blocked period. Serializing on the lock is what
 * stops two concurrent bookings from both passing the check.
 */
export async function lockAndAssertFree(
  tx: Prisma.TransactionClient,
  therapistId: string,
  start: Date,
  end: Date,
  excludeId?: string,
) {
  await tx.$executeRaw`SELECT pg_advisory_xact_lock(hashtext(${therapistId}))`;
  const nearby = await tx.appointment.findMany({
    where: {
      therapistId,
      status: { in: OCCUPYING_STATUSES },
      scheduledAt: { gte: new Date(start.getTime() - MAX_DURATION_MS), lt: end },
      ...(excludeId ? { id: { not: excludeId } } : {}),
    },
    select: { scheduledAt: true, durationMinutes: true },
  });
  if (nearby.some((a) => a.scheduledAt.getTime() + a.durationMinutes * 60_000 > start.getTime())) {
    throw new ConflictException('That time was just booked — please pick another slot');
  }
  const blocked = await tx.therapistBlock.count({
    where: { therapistId, start: { lt: end }, end: { gt: start } },
  });
  if (blocked > 0) {
    throw new ConflictException('The therapist is unavailable at that time — please pick another slot');
  }
}
