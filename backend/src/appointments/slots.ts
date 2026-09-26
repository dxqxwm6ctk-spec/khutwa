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
