import { BadRequestException, ConflictException, Injectable, NotFoundException } from '@nestjs/common';
import { nextAvailableSlots, OCCUPYING_STATUSES } from '../appointments/slots';
import { Gender, Prisma, VerificationStage } from '@prisma/client';
import { SettingsService } from '../config/settings.service';
import { PrismaService } from '../prisma/prisma.service';
import { isMohLicensed } from './application.service';

// Public (patient-facing) shapes never carry the therapist's phone number:
// patients reach therapists through in-app chat, and the list/detail
// endpoints are unauthenticated.
const PUBLIC_USER_SELECT = { select: { id: true, name: true, avatarInitials: true } };

const THERAPIST_LIST_INCLUDE = {
  user: PUBLIC_USER_SELECT,
} satisfies Prisma.TherapistProfileInclude;

const THERAPIST_DETAIL_INCLUDE = {
  user: PUBLIC_USER_SELECT,
  reviews: {
    orderBy: { createdAt: 'desc' as const },
    take: 20,
    // No author or booking ids: this is public.
    select: { id: true, stars: true, textAr: true, textEn: true, createdAt: true, author: { select: { name: true, avatarInitials: true } } },
  },
} satisfies Prisma.TherapistProfileInclude;

/** Strips the fields only the therapist themselves (or an admin) should see,
 * and coarsens the base location to ~1 km so the public map can place a
 * pin without revealing a home address. */
export function toPublic<T extends Record<string, unknown>>(profile: T) {
  const {
    licenseNumber: _licenseNumber,
    licenseValidUntil: _licenseValidUntil,
    bankAccountLast4: _bankAccountLast4,
    bankName: _bankName,
    autoAcceptRequests: _autoAcceptRequests,
    commissionPctOverride: _commissionPctOverride,
    submittedAt: _submittedAt,
    reviewedAt: _reviewedAt,
    reviewNote: _reviewNote,
    suspendedAt: _suspendedAt,
    suspendReason: _suspendReason,
    lat,
    lng,
    ...rest
  } = profile;
  const coarse = (v: unknown) => (typeof v === 'number' ? Math.round(v * 100) / 100 : null);
  const practice = rest as unknown as { category: string; categories: string[]; isStudent: boolean };
  // What the app shows next to the name: "verified" or a warning.
  return { ...rest, lat: coarse(lat), lng: coarse(lng), mohLicensed: isMohLicensed(practice) };
}

@Injectable()
export class TherapistsService {
  constructor(
    private prisma: PrismaService,
    private settings: SettingsService,
  ) {}

  async list(filters: { category?: string; gender?: Gender; q?: string; utcOffsetMinutes?: number }) {
    const where: Prisma.TherapistProfileWhereInput = {
      // Only vetted therapists are bookable; NEW/REVIEW/REJECTED profiles
      // stay out of patient search until an admin approves them.
      verificationStage: VerificationStage.APPROVED,
      suspendedAt: null,
      user: { bannedAt: null, deletedAt: null },
      areaAr: { notIn: await this.settings.inactiveAreas() },
      ...(filters.category ? { categories: { has: filters.category } } : {}),
      ...(filters.gender ? { gender: filters.gender } : {}),
      ...(filters.q
        ? {
            OR: [
              { user: { name: { contains: filters.q, mode: 'insensitive' } } },
              { specialtyAr: { contains: filters.q, mode: 'insensitive' } },
              { specialtyEn: { contains: filters.q, mode: 'insensitive' } },
              { areaAr: { contains: filters.q, mode: 'insensitive' } },
              { areaEn: { contains: filters.q, mode: 'insensitive' } },
            ],
          }
        : {}),
    };
    const rows = await this.prisma.therapistProfile.findMany({
      where,
      include: THERAPIST_LIST_INCLUDE,
      orderBy: { rating: 'desc' },
    });
    // "Next available" is only meaningful in the patient's local time, so it
    // is computed when the app says where it is (utcOffset).
    const next =
      filters.utcOffsetMinutes === undefined
        ? null
        : await nextAvailableSlots(this.prisma, rows.map((r) => r.userId), filters.utcOffsetMinutes, await this.settings.bookingDays());
    return rows.map((r) => ({ ...toPublic(r), ...(next ? { nextAvailable: next.get(r.userId) ?? null } : {}) }));
  }

  async detail(id: string) {
    const therapist = await this.prisma.therapistProfile.findUnique({
      where: { userId: id },
      include: THERAPIST_DETAIL_INCLUDE,
    });
    if (
      !therapist ||
      therapist.verificationStage !== VerificationStage.APPROVED ||
      therapist.suspendedAt ||
      (await this.settings.inactiveAreas()).includes(therapist.areaAr)
    ) {
      throw new NotFoundException('Therapist not found');
    }
    return toPublic(therapist);
  }

  /** Time ranges the therapist is already booked in [from, to) — just
   * start/end, nothing about the patient — so the booking screen can grey
   * out taken slots. */
  async busy(id: string, from?: string, to?: string) {
    const start = new Date(from ?? '');
    const end = new Date(to ?? '');
    if (Number.isNaN(start.getTime()) || Number.isNaN(end.getTime()) || end <= start) {
      throw new BadRequestException('Invalid range — expected ISO from < to');
    }
    // Wide enough for the longest booking window admins can set (60 days).
    if (end.getTime() - start.getTime() > 62 * 24 * 60 * 60 * 1000) {
      throw new BadRequestException('Range too long — at most 62 days');
    }
    const rows = await this.prisma.appointment.findMany({
      where: {
        therapistId: id,
        status: { in: OCCUPYING_STATUSES },
        scheduledAt: { gte: new Date(start.getTime() - 180 * 60 * 1000), lt: end },
      },
      select: { scheduledAt: true, durationMinutes: true },
      orderBy: { scheduledAt: 'asc' },
    });
    return rows
      .map((r) => ({
        start: r.scheduledAt,
        end: new Date(r.scheduledAt.getTime() + r.durationMinutes * 60_000),
      }))
      .filter((r) => r.end > start)
      .concat(
        (
          await this.prisma.therapistBlock.findMany({
            where: { therapistId: id, start: { lt: end }, end: { gt: start } },
            select: { start: true, end: true },
          })
        ).map((b) => ({ start: b.start, end: b.end })),
      )
      .sort((a, b) => a.start.getTime() - b.start.getTime());
  }

  // ----- blocked time (the therapist's own) -----

  listBlocks(therapistId: string, from?: string, to?: string) {
    const start = from ? new Date(from) : new Date();
    const end = to ? new Date(to) : new Date(start.getTime() + 60 * 24 * 60 * 60 * 1000);
    if (Number.isNaN(start.getTime()) || Number.isNaN(end.getTime())) {
      throw new BadRequestException('Invalid range');
    }
    return this.prisma.therapistBlock.findMany({
      where: { therapistId, start: { lt: end }, end: { gt: start } },
      orderBy: { start: 'asc' },
    });
  }

  /** Blocks [start, end). Refuses if a booking still sits in that window —
   * the therapist should move or decline it first so no patient is left
   * with a visit that silently won't happen. */
  async addBlock(therapistId: string, startIso: string, endIso: string) {
    const start = new Date(startIso);
    const end = new Date(endIso);
    if (Number.isNaN(start.getTime()) || Number.isNaN(end.getTime()) || end <= start) {
      throw new BadRequestException('Invalid period');
    }
    if (end.getTime() - start.getTime() > 31 * 24 * 60 * 60 * 1000) {
      throw new BadRequestException('Block at most 31 days at a time');
    }
    if (end.getTime() < Date.now()) throw new BadRequestException('That period has already passed');
    return this.prisma.$transaction(async (tx) => {
      await tx.$executeRaw`SELECT pg_advisory_xact_lock(hashtext(${therapistId}))`;
      const clashes = await tx.appointment.findMany({
        where: {
          therapistId,
          status: { in: OCCUPYING_STATUSES },
          scheduledAt: { gte: new Date(start.getTime() - 180 * 60 * 1000), lt: end },
        },
        select: { scheduledAt: true, durationMinutes: true },
      });
      if (clashes.some((a) => a.scheduledAt.getTime() + a.durationMinutes * 60_000 > start.getTime())) {
        throw new ConflictException('You have bookings in that period — reschedule or decline them first');
      }
      return tx.therapistBlock.create({ data: { therapistId, start, end } });
    });
  }

  async removeBlock(therapistId: string, id: string) {
    const { count } = await this.prisma.therapistBlock.deleteMany({ where: { id, therapistId } });
    if (count === 0) throw new NotFoundException('Blocked period not found');
    return { ok: true };
  }

  /** The signed-in therapist's full own profile, private fields included. */
  async me(userId: string) {
    const therapist = await this.prisma.therapistProfile.findUnique({
      where: { userId },
      include: { user: { select: { id: true, name: true, phone: true, avatarInitials: true } } },
    });
    if (!therapist) throw new NotFoundException('Therapist profile not found');
    return therapist;
  }

  updateSelf(
    userId: string,
    data: { isAvailable?: boolean; autoAcceptRequests?: boolean; lat?: number; lng?: number; price?: number },
  ) {
    return this.prisma.therapistProfile.update({
      where: { userId },
      data,
      include: THERAPIST_LIST_INCLUDE,
    });
  }
}
