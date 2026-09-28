import { BadRequestException, Injectable, NotFoundException, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { AdminNotificationsService } from '../admin/admin-notifications.service';
import { LINK_TTL } from '../appointments/files.service';
import { PrismaService } from '../prisma/prisma.service';

export const MAX_PHOTO_BYTES = 5 * 1024 * 1024;

type UploadedFile = { buffer: Buffer; size: number };

/** The image type from the file's first bytes — the declared MIME type is
 * the client's word, this is what the bytes actually are. */
function sniffImage(b: Buffer): string | null {
  if (b.length > 3 && b[0] === 0xff && b[1] === 0xd8 && b[2] === 0xff) return 'image/jpeg';
  if (b.length > 8 && b.subarray(0, 8).equals(Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]))) return 'image/png';
  if (b.length > 12 && b.toString('ascii', 0, 4) === 'RIFF' && b.toString('ascii', 8, 12) === 'WEBP') return 'image/webp';
  return null;
}

/**
 * Therapist profile photos. A therapist uploads a photo, which waits as
 * "pending" until an admin approves it; only an approved photo is ever
 * served to patients. A rejection clears the pending upload and keeps the
 * admin's reason for the therapist to read. Uploading again replaces
 * whatever is pending; the currently published photo stays up meanwhile.
 */
@Injectable()
export class PhotosService {
  constructor(
    private prisma: PrismaService,
    private jwt: JwtService,
    private adminNotifications: AdminNotificationsService,
  ) {}

  async status(therapistId: string) {
    const [profile, photo] = await Promise.all([
      this.prisma.therapistProfile.findUnique({ where: { userId: therapistId }, select: { photoUpdatedAt: true } }),
      this.prisma.therapistPhoto.findUnique({
        where: { therapistId },
        select: { pendingAt: true, rejectNote: true, rejectedAt: true },
      }),
    ]);
    if (!profile) throw new NotFoundException('Therapist profile not found');
    return {
      photoUpdatedAt: profile.photoUpdatedAt,
      pendingAt: photo?.pendingAt ?? null,
      rejectNote: photo?.rejectNote ?? null,
      rejectedAt: photo?.rejectedAt ?? null,
    };
  }

  async upload(therapistId: string, file: UploadedFile | undefined) {
    if (!file) throw new BadRequestException('Attach a photo');
    if (file.size > MAX_PHOTO_BYTES) throw new BadRequestException('Photos must be 5 MB or smaller');
    const mime = sniffImage(file.buffer);
    if (!mime) throw new BadRequestException('Only JPG, PNG or WEBP photos are allowed');
    const profile = await this.prisma.therapistProfile.findUnique({
      where: { userId: therapistId },
      select: { user: { select: { name: true } } },
    });
    if (!profile) throw new NotFoundException('Therapist profile not found');
    const now = new Date();
    const data = { pendingData: file.buffer, pendingMime: mime, pendingAt: now, rejectNote: null, rejectedAt: null };
    await this.prisma.therapistPhoto.upsert({ where: { therapistId }, create: { therapistId, ...data }, update: data });
    await this.adminNotifications.create({
      kind: 'PHOTO_PENDING',
      titleAr: 'صورة شخصية بانتظار الموافقة',
      titleEn: 'Profile photo awaiting approval',
      bodyAr: `${profile.user.name} رفع صورة جديدة`,
      bodyEn: `${profile.user.name} uploaded a new photo`,
      link: '/photos',
    });
    return this.status(therapistId);
  }

  /** The published photo, for anyone (patients browse without signing in). */
  async approvedImage(therapistId: string) {
    const photo = await this.prisma.therapistPhoto.findUnique({
      where: { therapistId },
      select: { approvedData: true, approvedMime: true },
    });
    if (!photo?.approvedData || !photo.approvedMime) throw new NotFoundException('No photo');
    return { data: photo.approvedData, mime: photo.approvedMime };
  }

  /** The waiting upload — only its owner, or an admin through [link]. */
  async pendingImage(therapistId: string) {
    const photo = await this.prisma.therapistPhoto.findUnique({
      where: { therapistId },
      select: { pendingData: true, pendingMime: true },
    });
    if (!photo?.pendingData || !photo.pendingMime) throw new NotFoundException('No pending photo');
    return { data: photo.pendingData, mime: photo.pendingMime };
  }

  // ----- admin -----

  listPending() {
    return this.prisma.therapistPhoto.findMany({
      where: { pendingAt: { not: null } },
      select: {
        therapistId: true,
        pendingAt: true,
        therapist: {
          select: {
            verificationStage: true,
            photoUpdatedAt: true,
            specialtyAr: true,
            specialtyEn: true,
            user: { select: { name: true, nameEn: true, phone: true } },
          },
        },
      },
      orderBy: { pendingAt: 'asc' },
    });
  }

  /** A 10-minute URL to view a pending photo in the dashboard (an <img>
   * can't send the admin's bearer token). */
  async link(therapistId: string) {
    const photo = await this.prisma.therapistPhoto.findUnique({ where: { therapistId }, select: { pendingAt: true } });
    if (!photo?.pendingAt) throw new NotFoundException('No pending photo');
    const token = await this.jwt.signAsync({ typ: 'photo', tid: therapistId }, { expiresIn: LINK_TTL });
    return { url: `/api/photos/pending/${therapistId}?token=${encodeURIComponent(token)}` };
  }

  async pendingImageByLink(therapistId: string, token: string | undefined) {
    try {
      const payload = await this.jwt.verifyAsync(token ?? '');
      if (payload.typ !== 'photo' || payload.tid !== therapistId) throw new Error('wrong photo');
    } catch {
      throw new UnauthorizedException('This link has expired');
    }
    return this.pendingImage(therapistId);
  }

  async approve(therapistId: string) {
    const photo = await this.prisma.therapistPhoto.findUnique({
      where: { therapistId },
      select: { pendingData: true, pendingMime: true },
    });
    if (!photo?.pendingData) throw new NotFoundException('No pending photo');
    const now = new Date();
    await this.prisma.$transaction([
      this.prisma.therapistPhoto.update({
        where: { therapistId },
        data: {
          approvedData: photo.pendingData,
          approvedMime: photo.pendingMime,
          pendingData: null,
          pendingMime: null,
          pendingAt: null,
          rejectNote: null,
          rejectedAt: null,
        },
      }),
      this.prisma.therapistProfile.update({ where: { userId: therapistId }, data: { photoUpdatedAt: now } }),
      this.prisma.notification.create({
        data: {
          userId: therapistId,
          kind: 'LICENSE',
          titleAr: 'تمت الموافقة على صورتك',
          titleEn: 'Your photo was approved',
          bodyAr: 'صورتك الشخصية ظاهرة الآن للمرضى في ملفك.',
          bodyEn: 'Your profile photo is now shown to patients.',
        },
      }),
    ]);
    return { ok: true };
  }

  async reject(therapistId: string, note: string) {
    const reason = note.trim();
    if (!reason) throw new BadRequestException('Write the reason the therapist will see');
    const photo = await this.prisma.therapistPhoto.findUnique({ where: { therapistId }, select: { pendingAt: true } });
    if (!photo?.pendingAt) throw new NotFoundException('No pending photo');
    await this.prisma.$transaction([
      this.prisma.therapistPhoto.update({
        where: { therapistId },
        data: { pendingData: null, pendingMime: null, pendingAt: null, rejectNote: reason, rejectedAt: new Date() },
      }),
      this.prisma.notification.create({
        data: {
          userId: therapistId,
          kind: 'LICENSE',
          titleAr: 'لم تتم الموافقة على صورتك',
          titleEn: 'Your photo wasn’t approved',
          bodyAr: `${reason}\nارفع صورة أخرى من ملفك.`,
          bodyEn: `${reason}\nUpload another one from your profile.`,
        },
      }),
    ]);
    return { ok: true };
  }
}
