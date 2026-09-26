import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { Gender, Prisma, VerificationStage } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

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
    include: { author: { select: { id: true, name: true, avatarInitials: true } } },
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
    lat,
    lng,
    ...rest
  } = profile;
  const coarse = (v: unknown) => (typeof v === 'number' ? Math.round(v * 100) / 100 : null);
  return { ...rest, lat: coarse(lat), lng: coarse(lng) };
}

@Injectable()
export class TherapistsService {
  constructor(private prisma: PrismaService) {}

  async list(filters: { category?: string; gender?: Gender; q?: string }) {
    const where: Prisma.TherapistProfileWhereInput = {
      // Only vetted therapists are bookable; NEW/REVIEW/REJECTED profiles
      // stay out of patient search until an admin approves them.
      verificationStage: VerificationStage.APPROVED,
      ...(filters.category ? { category: filters.category } : {}),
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
    return rows.map(toPublic);
  }

  async detail(id: string) {
    const therapist = await this.prisma.therapistProfile.findUnique({
      where: { userId: id },
      include: THERAPIST_DETAIL_INCLUDE,
    });
    if (!therapist || therapist.verificationStage !== VerificationStage.APPROVED) {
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
    if (end.getTime() - start.getTime() > 31 * 24 * 60 * 60 * 1000) {
      throw new BadRequestException('Range too long — at most 31 days');
    }
    const rows = await this.prisma.appointment.findMany({
      where: {
        therapistId: id,
        status: { in: ['PENDING', 'CONFIRMED', 'EN_ROUTE', 'ARRIVED', 'IN_SESSION'] },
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
      .filter((r) => r.end > start);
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
    data: { isAvailable?: boolean; autoAcceptRequests?: boolean },
  ) {
    return this.prisma.therapistProfile.update({
      where: { userId },
      data,
      include: THERAPIST_LIST_INCLUDE,
    });
  }
}
