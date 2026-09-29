import { BadRequestException, ConflictException, Injectable, NotFoundException } from '@nestjs/common';
import { Gender, Role, VerificationStage } from '@prisma/client';
import { AdminNotificationsService } from '../admin/admin-notifications.service';
import { assertPhoneVerified } from '../auth/phone-gate';
import { PrismaService } from '../prisma/prisma.service';
import { RealtimeGateway } from '../realtime/realtime.gateway';

/**
 * Dry cupping practitioners aren't licensed by the Ministry of Health, so
 * instead of a licence the team verifies a training certificate, ID and a
 * clean criminal record — and patients are told plainly (the app labels the
 * category). Dry cupping only: nothing that breaks the skin.
 */
export const CUPPING = 'cupping';

type Practice = { category: string; categories: string[]; isStudent: boolean };

/** Every category a therapist offers (older rows only have [category]). */
export function offeredCategories(p: Practice): string[] {
  return p.categories.length ? p.categories : [p.category];
}

/** Whether the therapist practises under a Ministry of Health licence (the
 * team checked it): not a student, and offering more than dry cupping.
 * Patients are warned about, and must accept a disclaimer for, the rest. */
export function isMohLicensed(p: Practice): boolean {
  return !p.isStudent && offeredCategories(p).some((c) => c !== CUPPING);
}

/** Whether the application asks for a licence number and expiry. */
const needsLicense = (p: Practice) => isMohLicensed(p);

/** Papers an application needs before it can be sent for review: a licence
 * and degree for licensed therapists, an enrolment letter for students, and
 * a course certificate for anyone offering dry cupping. */
export function requiredDocuments(p: Practice): readonly string[] {
  const cupping = offeredCategories(p).includes(CUPPING);
  const docs = p.isStudent ? ['STUDENT_ID', 'ID', 'CLEARANCE'] : needsLicense(p) ? ['LICENSE', 'ID', 'DEGREE', 'CLEARANCE'] : ['ID', 'CLEARANCE'];
  return cupping ? [...docs, 'CERTIFICATE'] : docs;
}

/** How many categories one therapist may offer. */
export const MAX_CATEGORIES = 4;

/** The categories patients browse by (`TherapistProfile.category`). */
export const THERAPIST_CATEGORIES: Record<string, [string, string]> = {
  back: ['عظام ومفاصل', 'Bones & joints'],
  neuro: ['أعصاب', 'Neuro'],
  sports: ['رياضي', 'Sports'],
  peds: ['أطفال', 'Children'],
  postop: ['بعد الجراحة', 'Post-surgery'],
  [CUPPING]: ['حجامة جافة', 'Dry cupping'],
};

export interface ApplicationInput {
  name: string;
  gender: Gender;
  /** Main category; used when [categories] isn't sent (older app builds). */
  category?: string;
  /** Every category offered, the main one first. */
  categories?: string[];
  isStudent?: boolean;
  /** Required for students. */
  university?: string;
  specialtyAr: string;
  specialtyEn?: string;
  bioAr: string;
  experienceYears: number;
  price: number;
  area: string;
  /** Required unless [isMohLicensed] is false (students, dry cupping only). */
  licenseNumber?: string;
  licenseValidUntil?: string;
}

/** Whether the therapist may still edit and (re)send their application:
 * a draft (NEW, not sent yet) or one sent back for documents. */
const isEditable = (p: { verificationStage: VerificationStage; submittedAt: Date | null }) =>
  (p.verificationStage === VerificationStage.NEW && !p.submittedAt) || p.verificationStage === VerificationStage.DOCS_MISSING;

/** What each review decision tells the therapist (in-app and on WhatsApp). */
const DECISION_TEXT: Partial<Record<VerificationStage, (note: string | null) => [string, string, string, string]>> = {
  APPROVED: () => [
    'تم قبولك في خطوة',
    'Welcome to Khutwa',
    'تمت الموافقة على طلبك وأصبح ملفك ظاهراً للمرضى. افتح التطبيق لتبدأ باستقبال الطلبات.',
    'Your application is approved and your profile is now visible to patients. Open the app to start receiving requests.',
  ],
  DOCS_MISSING: (note) => [
    'طلبك يحتاج مستندات',
    'Your application needs documents',
    `${note ?? ''}\nارفع المطلوب من التطبيق ثم أعد إرسال الطلب.`.trim(),
    `${note ?? ''}\nUpload what's needed in the app, then send your application again.`.trim(),
  ],
  REJECTED: (note) => [
    'تعذّر قبول طلبك',
    'Your application was not approved',
    note ?? 'للاستفسار تواصل مع دعم خطوة.',
    note ?? 'Contact Khutwa support if you have questions.',
  ],
};

/**
 * A therapist's application to join: they fill in their professional
 * details and upload papers, send it for review, and wait. Admins approve,
 * ask for documents, or reject from the dashboard; each decision reaches the
 * therapist as a notification (copied to WhatsApp) and a live
 * `verification:update` event so the waiting screen updates at once.
 * Only APPROVED therapists appear in search or can be booked.
 */
@Injectable()
export class ApplicationService {
  constructor(
    private prisma: PrismaService,
    private realtime: RealtimeGateway,
    private adminNotifications: AdminNotificationsService,
  ) {}

  /** The application as the therapist sees it, with what is still missing. */
  async status(userId: string) {
    const p = await this.prisma.therapistProfile.findUnique({
      where: { userId },
      include: {
        user: { select: { name: true } },
        documents: { select: { kind: true } },
      },
    });
    if (!p) throw new NotFoundException('Therapist profile not found');
    const kinds = new Set(p.documents.map((d) => d.kind));
    return {
      stage: p.verificationStage,
      submittedAt: p.submittedAt,
      reviewedAt: p.reviewedAt,
      reviewNote: p.reviewNote,
      editable: isEditable(p),
      profileComplete: ApplicationService.profileComplete(p),
      licenseRequired: needsLicense(p),
      requiredDocuments: requiredDocuments(p),
      missingDocuments: requiredDocuments(p).filter((k) => !kinds.has(k)),
      maxCategories: MAX_CATEGORIES,
      categories: Object.entries(THERAPIST_CATEGORIES).map(([id, [ar, en]]) => ({ id, nameAr: ar, nameEn: en })),
      zones: await this.prisma.serviceZone.findMany({
        where: { active: true },
        select: { nameAr: true, nameEn: true },
        orderBy: [{ sortOrder: 'asc' }, { nameEn: 'asc' }],
      }),
    };
  }

  /** Saves the professional details (while the application is editable). */
  async update(userId: string, input: ApplicationInput) {
    const p = await this.prisma.therapistProfile.findUnique({ where: { userId }, select: { verificationStage: true, submittedAt: true } });
    if (!p) throw new NotFoundException('Therapist profile not found');
    if (!isEditable(p)) {
      throw new ConflictException('The application is under review and cannot be edited now');
    }
    const categories = [...new Set(input.categories?.length ? input.categories : input.category ? [input.category] : [])];
    if (!categories.length) throw new BadRequestException('Choose at least one category');
    if (categories.length > MAX_CATEGORIES) throw new BadRequestException(`Choose up to ${MAX_CATEGORIES} categories`);
    if (categories.some((c) => !THERAPIST_CATEGORIES[c])) throw new BadRequestException('Unknown category');
    const category = THERAPIST_CATEGORIES[categories[0]];
    const isStudent = !!input.isStudent;
    const university = input.university?.trim() || null;
    if (isStudent && !university) throw new BadRequestException('Enter your university');
    const zone = await this.prisma.serviceZone.findFirst({ where: { nameAr: input.area, active: true } });
    if (!zone) throw new BadRequestException('Choose one of the service areas');
    const licensed = isMohLicensed({ category: categories[0], categories, isStudent });
    let validUntil: Date | null = null;
    if (licensed) {
      if (!input.licenseNumber?.trim() || !input.licenseValidUntil) {
        throw new BadRequestException('Enter your Ministry of Health licence number and expiry date');
      }
      validUntil = new Date(input.licenseValidUntil);
      if (Number.isNaN(validUntil.getTime()) || validUntil <= new Date()) {
        throw new BadRequestException('The licence has expired');
      }
    }
    const name = input.name.trim().replace(/\s+/g, ' ');
    const parts = name.split(' ');
    const initials = parts.length > 1 ? parts[0][0] + parts[parts.length - 1][0] : parts[0].slice(0, 2);
    await this.prisma.$transaction([
      this.prisma.user.update({ where: { id: userId }, data: { name, avatarInitials: initials.toUpperCase() } }),
      this.prisma.therapistProfile.update({
        where: { userId },
        data: {
          gender: input.gender,
          category: categories[0],
          categories,
          isStudent,
          university: isStudent ? university : null,
          specialtyAr: input.specialtyAr.trim(),
          specialtyEn: input.specialtyEn?.trim() || category[1],
          bioAr: input.bioAr.trim(),
          bioEn: input.bioAr.trim(),
          experienceYears: input.experienceYears,
          price: input.price,
          areaAr: zone.nameAr,
          areaEn: zone.nameEn,
          licenseNumber: licensed ? input.licenseNumber!.trim() : null,
          licenseValidUntil: validUntil,
        },
      }),
    ]);
    return this.status(userId);
  }

  /** Sends the application for review once the details and papers are in,
   * and lets the admins know (their copy goes out on WhatsApp). */
  async submit(userId: string) {
    await assertPhoneVerified(this.prisma, userId);
    const s = await this.status(userId);
    if (!s.editable) throw new ConflictException('The application has already been sent');
    if (!s.profileComplete) throw new BadRequestException('Fill in your professional details first');
    if (s.missingDocuments.length) throw new BadRequestException(`Upload the missing documents: ${s.missingDocuments.join(', ')}`);
    // A first application waits as NEW until a reviewer picks it up; one
    // sent back with the missing papers goes straight back to review.
    const resent = s.stage === VerificationStage.DOCS_MISSING;
    const { user } = await this.prisma.therapistProfile.update({
      where: { userId },
      data: { verificationStage: resent ? VerificationStage.REVIEW : VerificationStage.NEW, submittedAt: new Date() },
      include: { user: { select: { name: true } } },
    });
    const admins = await this.prisma.user.findMany({ where: { role: Role.ADMIN }, select: { id: true } });
    if (admins.length) {
      await this.prisma.notification.createMany({
        data: admins.map((a) => ({
          userId: a.id,
          kind: 'LICENSE' as const,
          titleAr: resent ? 'طلب انضمام أُعيد إرساله' : 'طلب انضمام جديد',
          titleEn: resent ? 'Application sent again' : 'New therapist application',
          bodyAr: `${user.name} — راجعه من لوحة الإدارة (التحقق).`,
          bodyEn: `${user.name} — review it in the dashboard (Verification).`,
        })),
      });
    }
    await this.adminNotifications.create({
      kind: 'VERIFICATION_PENDING',
      titleAr: resent ? 'طلب انضمام أُعيد إرساله' : 'طلب انضمام جديد',
      titleEn: resent ? 'Application sent again' : 'New therapist application',
      bodyAr: `${user.name} بانتظار المراجعة`,
      bodyEn: `${user.name} is waiting for review`,
      link: '/verify',
    });
    return this.status(userId);
  }

  /** Records a reviewer's decision and tells the therapist. A reason is
   * required when asking for documents or rejecting. */
  async decide(therapistId: string, stage: VerificationStage, note?: string) {
    const reason = note?.trim() || null;
    if ((stage === VerificationStage.DOCS_MISSING || stage === VerificationStage.REJECTED) && !reason) {
      throw new BadRequestException('Write the reason the therapist will see');
    }
    const current = await this.prisma.therapistProfile.findUnique({ where: { userId: therapistId }, select: { verificationStage: true } });
    if (!current) throw new NotFoundException('Therapist not found');
    const text = DECISION_TEXT[stage];
    const updated = await this.prisma.$transaction(async (tx) => {
      const row = await tx.therapistProfile.update({
        where: { userId: therapistId },
        data: {
          verificationStage: stage,
          // "In review" is the team picking it up, not a decision.
          ...(text ? { reviewedAt: new Date(), reviewNote: stage === VerificationStage.APPROVED ? null : reason } : {}),
          ...(stage === VerificationStage.APPROVED ? { isAvailable: true } : {}),
        },
      });
      if (text && current.verificationStage !== stage) {
        const [titleAr, titleEn, bodyAr, bodyEn] = text(reason);
        await tx.notification.create({ data: { userId: therapistId, kind: 'LICENSE', titleAr, titleEn, bodyAr, bodyEn } });
      }
      return row;
    });
    this.realtime.emitToUser(therapistId, 'verification:update', { stage });
    return updated;
  }

  private static profileComplete(p: {
    user: { name: string };
    category: string;
    categories: string[];
    isStudent: boolean;
    university: string | null;
    specialtyAr: string;
    areaAr: string;
    price: number;
    licenseNumber: string | null;
    licenseValidUntil: Date | null;
  }) {
    return (
      p.user.name.trim().length >= 3 &&
      p.user.name !== 'Khutwa User' &&
      !!THERAPIST_CATEGORIES[p.category] &&
      !!p.specialtyAr &&
      !!p.areaAr &&
      p.price > 0 &&
      (!p.isStudent || !!p.university) &&
      (!needsLicense(p) || (!!p.licenseNumber && !!p.licenseValidUntil))
    );
  }
}
