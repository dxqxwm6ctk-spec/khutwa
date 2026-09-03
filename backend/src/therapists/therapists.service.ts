import { Injectable, NotFoundException } from '@nestjs/common';
import { Gender, Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

const THERAPIST_LIST_INCLUDE = {
  user: { select: { id: true, name: true, phone: true, avatarInitials: true } },
} satisfies Prisma.TherapistProfileInclude;

const THERAPIST_DETAIL_INCLUDE = {
  user: { select: { id: true, name: true, phone: true, avatarInitials: true } },
  reviews: {
    orderBy: { createdAt: 'desc' as const },
    take: 20,
    include: { author: { select: { id: true, name: true, avatarInitials: true } } },
  },
} satisfies Prisma.TherapistProfileInclude;

@Injectable()
export class TherapistsService {
  constructor(private prisma: PrismaService) {}

  list(filters: { category?: string; gender?: Gender; q?: string }) {
    const where: Prisma.TherapistProfileWhereInput = {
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
    return this.prisma.therapistProfile.findMany({
      where,
      include: THERAPIST_LIST_INCLUDE,
      orderBy: { rating: 'desc' },
    });
  }

  async detail(id: string) {
    const therapist = await this.prisma.therapistProfile.findUnique({
      where: { userId: id },
      include: THERAPIST_DETAIL_INCLUDE,
    });
    if (!therapist) throw new NotFoundException('Therapist not found');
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
