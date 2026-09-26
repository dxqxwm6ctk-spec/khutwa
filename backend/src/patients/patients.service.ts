import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { toPublic } from '../therapists/therapists.service';

export interface AddressInput {
  titleAr: string;
  titleEn: string;
  detailAr: string;
  detailEn: string;
  lat?: number;
  lng?: number;
  isDefault?: boolean;
}

export interface FamilyMemberInput {
  nameAr: string;
  nameEn: string;
  relationAr: string;
  relationEn: string;
  age: number;
  initials: string;
}

@Injectable()
export class PatientsService {
  constructor(private prisma: PrismaService) {}

  // ============== Addresses ==============

  listAddresses(userId: string) {
    // Default first, then a stable order so the app's pre-selection doesn't shift.
    return this.prisma.address.findMany({ where: { userId }, orderBy: [{ isDefault: 'desc' }, { id: 'asc' }] });
  }

  async createAddress(userId: string, input: AddressInput) {
    if (input.isDefault) {
      await this.prisma.address.updateMany({
        where: { userId },
        data: { isDefault: false },
      });
    }
    return this.prisma.address.create({ data: { ...input, userId } });
  }

  async updateAddress(userId: string, id: string, input: Partial<AddressInput>) {
    const existing = await this.prisma.address.findFirst({ where: { id, userId } });
    if (!existing) throw new NotFoundException('Address not found');
    if (input.isDefault) {
      await this.prisma.address.updateMany({
        where: { userId, id: { not: id } },
        data: { isDefault: false },
      });
    }
    return this.prisma.address.update({ where: { id }, data: input });
  }

  async deleteAddress(userId: string, id: string) {
    const existing = await this.prisma.address.findFirst({ where: { id, userId } });
    if (!existing) throw new NotFoundException('Address not found');
    await this.prisma.address.delete({ where: { id } });
    return { ok: true };
  }

  // ============== Family members ==============

  listFamilyMembers(userId: string) {
    return this.prisma.familyMember.findMany({ where: { userId } });
  }

  createFamilyMember(userId: string, input: FamilyMemberInput) {
    return this.prisma.familyMember.create({ data: { ...input, userId } });
  }

  async updateFamilyMember(userId: string, id: string, input: Partial<FamilyMemberInput>) {
    const existing = await this.prisma.familyMember.findFirst({ where: { id, userId } });
    if (!existing) throw new NotFoundException('Family member not found');
    return this.prisma.familyMember.update({ where: { id }, data: input });
  }

  async deleteFamilyMember(userId: string, id: string) {
    const existing = await this.prisma.familyMember.findFirst({ where: { id, userId } });
    if (!existing) throw new NotFoundException('Family member not found');
    await this.prisma.familyMember.delete({ where: { id } });
    return { ok: true };
  }

  // ============== Bookmarks ==============

  // Bookmark.therapistId has no declared Prisma relation to TherapistProfile
  // (only Bookmark.userId -> User is a real FK relation), so a plain
  // `include` can't join it — the therapist profiles are fetched separately
  // and merged in below.
  async listBookmarks(userId: string) {
    const bookmarks = await this.prisma.bookmark.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
    });
    const therapistIds = bookmarks.map((b) => b.therapistId);
    const therapists = await this.prisma.therapistProfile.findMany({
      where: { userId: { in: therapistIds } },
      include: { user: { select: { id: true, name: true, avatarInitials: true } } },
    });
    const byId = new Map(therapists.map((t) => [t.userId, t]));
    return bookmarks
      .map((b) => byId.get(b.therapistId))
      .filter((t): t is NonNullable<typeof t> => !!t)
      .map(toPublic);
  }

  async addBookmark(userId: string, therapistId: string) {
    const therapist = await this.prisma.therapistProfile.findUnique({ where: { userId: therapistId } });
    if (!therapist) throw new NotFoundException('Therapist not found');
    return this.prisma.bookmark.upsert({
      where: { userId_therapistId: { userId, therapistId } },
      create: { userId, therapistId },
      update: {},
    });
  }

  async removeBookmark(userId: string, therapistId: string) {
    await this.prisma.bookmark.deleteMany({ where: { userId, therapistId } });
    return { ok: true };
  }
}
