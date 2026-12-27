import {
  BadRequestException,
  Logger,
  OnModuleDestroy,
  OnModuleInit,
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import {
  AppointmentStatus,
  NotificationKind,
  PaymentCollection,
  Prisma,
  Role,
  VerificationStage,
} from '@prisma/client';
import { assertPhoneVerified } from '../auth/phone-gate';
import { isMohLicensed } from '../therapists/application.service';
import { LATE_CANCEL_WINDOW_HOURS, SettingsService } from '../config/settings.service';
import { PrismaService } from '../prisma/prisma.service';
import { FILE_META_SELECT } from './files.service';
import { lockAndAssertFree } from './slots';

const REQUEST_TTL_MS = 15 * 60 * 1000;
// Lets a slot picked a moment before it started still go through.
const BOOKING_GRACE_MS = 5 * 60 * 1000;
const MAX_AGENDA_RANGE_MS = 31 * 24 * 60 * 60 * 1000;

function serverDay(day: Date) {
  const start = new Date(day);
  start.setHours(0, 0, 0, 0);
  const end = new Date(start);
  end.setDate(end.getDate() + 1);
  return { start, end };
}

function parseRange(from?: string, to?: string) {
  const start = new Date(from ?? '');
  const end = new Date(to ?? '');
  if (Number.isNaN(start.getTime()) || Number.isNaN(end.getTime()) || end <= start) {
    throw new BadRequestException('Invalid range — expected ISO from < to');
  }
  return { start, end };
}

// Statuses that still belong to the therapist's active pipeline, used by the
// patient "upcoming" tab filter below.
const ACTIVE_STATUSES: AppointmentStatus[] = [
  AppointmentStatus.PENDING,
  AppointmentStatus.CONFIRMED,
  AppointmentStatus.EN_ROUTE,
  AppointmentStatus.ARRIVED,
  AppointmentStatus.IN_SESSION,
];

const APPOINTMENT_INCLUDE = {
  patient: { select: { id: true, name: true, phone: true, avatarInitials: true } },
  // Listed field by field: the patient sees this, so no licence, bank or
  // commission details.
  therapist: {
    select: {
      userId: true,
      category: true,
      categories: true,
      isStudent: true,
      university: true,
      gender: true,
      specialtyAr: true,
      specialtyEn: true,
      areaAr: true,
      areaEn: true,
      price: true,
      experienceYears: true,
      rating: true,
      ratingCount: true,
      photoUpdatedAt: true,
      user: { select: { id: true, name: true, phone: true, avatarInitials: true } },
    },
  },
  address: true,
  statusHistory: { orderBy: { createdAt: 'asc' as const } },
  exerciseChecks: true,
  homePlanItems: true,
  files: { select: FILE_META_SELECT, orderBy: { createdAt: 'asc' as const } },
  review: true,
} satisfies Prisma.AppointmentInclude;

export interface CreateAppointmentInput {
  therapistId: string;
  familyMemberId?: string;
  addressId?: string;
  mode?: 'HOME' | 'ONLINE';
  scheduledAt: string;
  durationMinutes?: number;
  conditionAr: string;
  conditionEn: string;
  patientNoteAr?: string;
  patientNoteEn?: string;
  paymentMethod?: 'CASH' | 'CARD' | 'CLIQ' | 'WALLET';
  acceptedUnlicensedDisclaimer?: boolean;
}

export interface SessionUpdateInput {
  exerciseChecks?: { exerciseId: string; done: boolean }[];
  painScore?: number;
  sessionNoteAr?: string;
  sessionNoteEn?: string;
  elapsedSeconds?: number;
}

export interface HomePlanDose {
  exerciseId: string;
  sets?: number;
  reps?: number;
  holdSeconds?: number;
  timesPerDay?: number;
}

export interface WrapUpInput {
  homePlanSelected: string[];
  homePlanDoses?: HomePlanDose[];
  paymentCollection: PaymentCollection;
}

/** Commission in whole JOD, rounded half up (fees are whole JOD). */
export function commissionAmount(fee: number, pct: number) {
  return Math.round((fee * pct) / 100);
}

/** How many times one request may be passed on to another therapist. */
const MAX_REASSIGNMENTS = 3;

const EXPIRY_SWEEP_MS = 60 * 1000;

@Injectable()
export class AppointmentsService implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(AppointmentsService.name);
  private sweepTimer?: NodeJS.Timeout;

  constructor(
    private prisma: PrismaService,
    private settings: SettingsService,
  ) {}

  onModuleInit() {
    this.sweepTimer = setInterval(() => {
      this.expireStaleRequests().catch((e) => this.logger.error('Request expiry sweep failed', e));
    }, EXPIRY_SWEEP_MS);
    this.sweepTimer.unref();
  }

  onModuleDestroy() {
    clearInterval(this.sweepTimer);
  }

  /**
   * Declines PENDING requests whose response window has passed, freeing the
   * slot and telling the patient. Each row is claimed with a conditional
   * update, so running this on several instances (or racing an accept)
   * never double-notifies. Returns how many requests were expired.
   */
  async expireStaleRequests(): Promise<number> {
    const stale = await this.prisma.appointment.findMany({
      where: { status: AppointmentStatus.PENDING, requestExpiresAt: { lt: new Date() } },
      select: { id: true },
      take: 200,
    });
    let expired = 0;
    for (const { id } of stale) {
      const { count } = await this.prisma.appointment.updateMany({
        where: { id, status: AppointmentStatus.PENDING, requestExpiresAt: { lt: new Date() } },
        data: { status: AppointmentStatus.DECLINED },
      });
      if (count === 0) continue;
      expired++;
      await this.appendStatusEvent(id, AppointmentStatus.DECLINED);
      await this.releaseLateFees(id);
      const appointment = await this.prisma.appointment.findUniqueOrThrow({
        where: { id },
        include: { therapist: { include: { user: { select: { name: true } } } } },
      });
      if (await this.reassign(id)) continue; // the patient was told about the new therapist
      await this.prisma.notification.create({
        data: {
          userId: appointment.patientId,
          kind: NotificationKind.REMINDER,
          titleAr: 'انتهت مهلة الطلب',
          titleEn: 'Request expired',
          bodyAr: `لم يرد ${appointment.therapist.user.name} على طلبك في الوقت المحدد — اختر موعداً أو أخصائياً آخر`,
          bodyEn: `${appointment.therapist.user.name} didn't respond in time — please pick another time or therapist`,
        },
      });
    }
    return expired;
  }

  /**
   * With "auto-assign" on in Settings, re-routes a request that was declined
   * or went unanswered to another therapist: same specialty, approved and
   * available, no more expensive than the original, free at that time, and
   * not tried before for this request (at most MAX_REASSIGNMENTS hops).
   * Nearest to the visit address first when locations are known, otherwise
   * best rated. Returns the new appointment, or null if none could take it.
   */
  async reassign(originalId: string) {
    if (!(await this.settings.flag('auto_assign_requests'))) return null;
    const original = await this.prisma.appointment.findUniqueOrThrow({
      where: { id: originalId },
      include: { address: true, therapist: { select: { category: true } } },
    });
    if (original.scheduledAt.getTime() < Date.now()) return null;

    // Walk the chain back to collect every therapist already asked.
    const tried = new Set<string>([original.therapistId]);
    let hops = 0;
    for (let prevId = original.reassignedFromId; prevId; hops++) {
      const prev = await this.prisma.appointment.findUnique({
        where: { id: prevId },
        select: { therapistId: true, reassignedFromId: true },
      });
      if (!prev) break;
      tried.add(prev.therapistId);
      prevId = prev.reassignedFromId;
    }
    if (hops >= MAX_REASSIGNMENTS) return null;

    const candidates = await this.prisma.therapistProfile.findMany({
      where: {
        userId: { notIn: [...tried] },
        categories: { has: original.therapist.category },
        verificationStage: VerificationStage.APPROVED,
        isAvailable: true,
        suspendedAt: null,
        price: { lte: original.fee },
      },
      include: { user: { select: { name: true } } },
    });
    const home = original.address?.lat != null && original.address?.lng != null ? original.address : null;
    const distance = (t: { lat: number | null; lng: number | null }) =>
      home && t.lat != null && t.lng != null ? Math.hypot(t.lat - home.lat!, (t.lng - home.lng!) * Math.cos((home.lat! * Math.PI) / 180)) : Infinity;
    candidates.sort((a, b) => distance(a) - distance(b) || b.rating - a.rating);

    for (const candidate of candidates) {
      try {
        const created = await this.create(original.patientId, {
          therapistId: candidate.userId,
          familyMemberId: original.familyMemberId ?? undefined,
          addressId: original.addressId ?? undefined,
          mode: original.mode,
          scheduledAt: original.scheduledAt.toISOString(),
          durationMinutes: original.durationMinutes,
          conditionAr: original.conditionAr,
          conditionEn: original.conditionEn,
          patientNoteAr: original.patientNoteAr ?? undefined,
          patientNoteEn: original.patientNoteEn ?? undefined,
          paymentMethod: original.paymentMethod,
        });
        await this.prisma.appointment.update({ where: { id: created.id }, data: { reassignedFromId: originalId } });
        await this.prisma.notification.create({
          data: {
            userId: original.patientId,
            kind: NotificationKind.REMINDER,
            titleAr: 'حوّلنا طلبك لأخصائي آخر',
            titleEn: 'We passed your request to another therapist',
            bodyAr: `تعذّر على الأخصائي الأول تلبية طلبك، فأرسلناه إلى ${candidate.user.name} لنفس الموعد`,
            bodyEn: `Your first therapist couldn't take it, so we sent it to ${candidate.user.name} for the same time`,
          },
        });
        return created;
      } catch (e) {
        // Busy at that time, blocked, or otherwise unable — try the next one.
        if (e instanceof ConflictException || e instanceof BadRequestException || e instanceof NotFoundException) continue;
        throw e;
      }
    }
    return null;
  }

  // ============== Patient ==============

  async create(patientId: string, input: CreateAppointmentInput) {
    await assertPhoneVerified(this.prisma, patientId);
    const therapist = await this.prisma.therapistProfile.findUnique({
      where: { userId: input.therapistId },
    });
    if (!therapist || therapist.verificationStage !== VerificationStage.APPROVED) {
      throw new NotFoundException('Therapist not found');
    }
    if (!therapist.isAvailable || therapist.suspendedAt) {
      throw new BadRequestException('This therapist is not currently accepting requests');
    }
    if ((await this.settings.inactiveAreas()).includes(therapist.areaAr)) {
      throw new BadRequestException('Khutwa is not serving this area at the moment');
    }
    // Dry cupping practitioners aren't licensed by the Ministry of Health:
    // the patient must accept that Khutwa isn't responsible for their
    // service, and when they did is kept on the booking.
    const unlicensed = !isMohLicensed(therapist);
    if (unlicensed && input.acceptedUnlicensedDisclaimer !== true) {
      throw new BadRequestException({
        message: 'Accept the notice about practitioners not licensed by the Ministry of Health to book',
        code: 'DISCLAIMER_REQUIRED',
      });
    }
    const scheduledAt = new Date(input.scheduledAt);
    if (scheduledAt.getTime() < Date.now() - BOOKING_GRACE_MS) {
      throw new BadRequestException('That time has already passed');
    }
    await this.assertWithinBookingWindow(scheduledAt);
    const mode = input.mode ?? 'HOME';
    const durationMinutes = input.durationMinutes ?? (mode === 'ONLINE' ? 30 : 60);
    if (input.familyMemberId) {
      if (!(await this.settings.flag('allow_family_bookings'))) {
        throw new BadRequestException('Booking for family members is currently disabled');
      }
      const member = await this.prisma.familyMember.findFirst({
        where: { id: input.familyMemberId, userId: patientId },
      });
      if (!member) throw new NotFoundException('Family member not found');
    }
    const transportFee = mode === 'HOME' ? Math.round(await this.settings.number('travel_allowance_jod')) : 0;
    // A per-therapist rate set by an admin takes precedence.
    const commissionPct = therapist.commissionPctOverride ?? (await this.settings.commissionPct(mode));
    // Unpaid late-cancellation fees ride on this booking (reserved below,
    // inside the transaction, so no other booking can carry them too).
    const carried = await this.prisma.appointment.aggregate({
      where: { patientId, lateCancelFee: { gt: 0 }, lateFeeSettledById: null },
      _sum: { lateCancelFee: true },
    });
    const carriedLateFees = carried._sum.lateCancelFee ?? 0;
    if (input.addressId) {
      const address = await this.prisma.address.findFirst({
        where: { id: input.addressId, userId: patientId },
      });
      if (!address) throw new NotFoundException('Address not found');
    }

    // Therapists who opted into auto-accept skip the PENDING step entirely.
    const initialStatus = therapist.autoAcceptRequests
      ? AppointmentStatus.CONFIRMED
      : AppointmentStatus.PENDING;

    const appointment = await this.prisma.$transaction(async (tx) => {
      const end = new Date(scheduledAt.getTime() + durationMinutes * 60_000);
      await lockAndAssertFree(tx, input.therapistId, scheduledAt, end);
      const created = await tx.appointment.create({
        data: {
          patientId,
          therapistId: input.therapistId,
          familyMemberId: input.familyMemberId,
          addressId: input.addressId,
          mode,
          scheduledAt,
          durationMinutes,
          fee: therapist.price,
          transportFee,
          commissionPct,
          carriedLateFees,
          conditionAr: input.conditionAr,
          conditionEn: input.conditionEn,
          patientNoteAr: input.patientNoteAr,
          patientNoteEn: input.patientNoteEn,
          paymentMethod: input.paymentMethod ?? 'CASH',
          unlicensedDisclaimerAcceptedAt: unlicensed ? new Date() : null,
          status: initialStatus,
          requestExpiresAt: therapist.autoAcceptRequests ? null : new Date(Date.now() + REQUEST_TTL_MS),
          statusHistory: {
            create: therapist.autoAcceptRequests
              ? [{ status: AppointmentStatus.PENDING }, { status: AppointmentStatus.CONFIRMED }]
              : [{ status: AppointmentStatus.PENDING }],
          },
        },
        include: APPOINTMENT_INCLUDE,
      });
      if (carriedLateFees > 0) {
        await tx.appointment.updateMany({
          where: { patientId, lateCancelFee: { gt: 0 }, lateFeeSettledById: null, id: { not: created.id } },
          data: { lateFeeSettledById: created.id },
        });
      }
      await tx.notification.create({
        data: {
          userId: input.therapistId,
          kind: NotificationKind.REQUEST,
          titleAr: therapist.autoAcceptRequests ? 'حجز جديد مؤكد' : 'طلب حجز جديد',
          titleEn: therapist.autoAcceptRequests ? 'New confirmed booking' : 'New booking request',
          bodyAr: `لديك ${therapist.autoAcceptRequests ? 'حجز جديد' : 'طلب حجز جديد'} بتاريخ ${created.scheduledAt.toLocaleDateString('ar')}`,
          bodyEn: `You have a new ${therapist.autoAcceptRequests ? 'booking' : 'booking request'} for ${created.scheduledAt.toLocaleDateString('en-US')}`,
        },
      });
      if (therapist.autoAcceptRequests) {
        await tx.notification.create({
          data: {
            userId: patientId,
            kind: NotificationKind.REMINDER,
            titleAr: 'تم تأكيد الحجز',
            titleEn: 'Booking confirmed',
            bodyAr: `${created.therapist.user.name} أكد حجزك`,
            bodyEn: `${created.therapist.user.name} confirmed your booking`,
          },
        });
      }
      return created;
    });
    return appointment;
  }

  async outstandingLateFees(patientId: string) {
    const agg = await this.prisma.appointment.aggregate({
      where: { patientId, lateCancelFee: { gt: 0 }, lateFeeSettledById: null },
      _sum: { lateCancelFee: true },
    });
    return { amount: agg._sum.lateCancelFee ?? 0 };
  }

  /**
   * Split purely by status rather than by scheduledAt vs. now, so every
   * appointment lands in exactly one tab with no date-window edge cases:
   * - "upcoming" = still active in the pipeline (PENDING..IN_SESSION) — this
   *   includes a CONFIRMED visit whose scheduledAt has technically passed
   *   but the therapist hasn't started yet, which the patient still needs
   *   to see as something to expect/follow up on, not archived history.
   * - "past" = terminal status (DONE/CANCELLED/DECLINED), regardless of
   *   when scheduledAt was.
   */
  async myAppointments(patientId: string, tab: 'upcoming' | 'past') {
    await this.expireStaleRequests();
    const where: Prisma.AppointmentWhereInput =
      tab === 'upcoming'
        ? { patientId, status: { in: ACTIVE_STATUSES } }
        : {
            patientId,
            status: {
              in: [AppointmentStatus.DONE, AppointmentStatus.CANCELLED, AppointmentStatus.DECLINED],
            },
          };
    return this.prisma.appointment.findMany({
      where,
      include: APPOINTMENT_INCLUDE,
      orderBy: { scheduledAt: tab === 'upcoming' ? 'asc' : 'desc' },
    });
  }

  // ============== Therapist ==============

  /** Today's schedule plus any PENDING request regardless of date — matches
   * the product's "new requests always surface" behavior. "Today" is the
   * caller's local day when [range] is given (the client knows its own
   * timezone; the server usually runs in UTC), else the server's day. */
  async therapistToday(therapistId: string, range?: { from?: string; to?: string }) {
    await this.expireStaleRequests();
    const { start, end } = range?.from || range?.to
      ? parseRange(range.from, range.to)
      : serverDay(new Date());
    return this.prisma.appointment.findMany({
      where: {
        therapistId,
        OR: [
          { scheduledAt: { gte: start, lt: end } },
          { status: AppointmentStatus.PENDING },
        ],
      },
      include: APPOINTMENT_INCLUDE,
      orderBy: { scheduledAt: 'asc' },
    });
  }

  /** Appointments scheduled in [from, to) — the client sends its local week
   * as absolute instants. The legacy `date=YYYY-MM-DD` form is still
   * accepted and means that day in the server's timezone. */
  therapistAgenda(therapistId: string, query: { date?: string; from?: string; to?: string }) {
    let range: { start: Date; end: Date };
    if (query.from || query.to) {
      range = parseRange(query.from, query.to);
    } else {
      const day = new Date(`${query.date}T00:00:00`);
      if (Number.isNaN(day.getTime())) {
        throw new BadRequestException('Invalid date — expected YYYY-MM-DD');
      }
      range = serverDay(day);
    }
    if (range.end.getTime() - range.start.getTime() > MAX_AGENDA_RANGE_MS) {
      throw new BadRequestException('Range too long — at most 31 days');
    }
    return this.prisma.appointment.findMany({
      where: {
        therapistId,
        scheduledAt: { gte: range.start, lt: range.end },
        status: { notIn: [AppointmentStatus.DECLINED, AppointmentStatus.CANCELLED] },
      },
      include: APPOINTMENT_INCLUDE,
      orderBy: { scheduledAt: 'asc' },
    });
  }

  // ============== Shared ==============

  async getForUser(id: string, user: { id: string; role: Role }) {
    const appointment = await this.prisma.appointment.findUnique({
      where: { id },
      include: APPOINTMENT_INCLUDE,
    });
    if (!appointment) throw new NotFoundException('Appointment not found');
    const isOwner =
      appointment.patientId === user.id ||
      appointment.therapistId === user.id ||
      user.role === Role.ADMIN;
    if (!isOwner) throw new ForbiddenException('You do not have access to this appointment');
    return appointment;
  }

  private async appendStatusEvent(id: string, status: AppointmentStatus) {
    await this.prisma.appointmentStatusEvent.create({ data: { appointmentId: id, status } });
  }

  async accept(id: string, therapistId: string) {
    // Atomic claim: only succeeds if the appointment is still PENDING and
    // owned by this therapist at the moment of the write — protects against
    // a race with a concurrent decline/expiry.
    const { count } = await this.prisma.appointment.updateMany({
      where: {
        id,
        therapistId,
        status: AppointmentStatus.PENDING,
        // An expired request can't be accepted even before the sweep runs.
        OR: [{ requestExpiresAt: null }, { requestExpiresAt: { gt: new Date() } }],
      },
      data: { status: AppointmentStatus.CONFIRMED },
    });
    if (count === 0) {
      throw new BadRequestException('This request is no longer available to accept');
    }
    await this.appendStatusEvent(id, AppointmentStatus.CONFIRMED);
    const appointment = await this.prisma.appointment.findUniqueOrThrow({
      where: { id },
      include: APPOINTMENT_INCLUDE,
    });
    await this.prisma.notification.create({
      data: {
        userId: appointment.patientId,
        kind: NotificationKind.REMINDER,
        titleAr: 'تم تأكيد الحجز',
        titleEn: 'Booking confirmed',
        bodyAr: `${appointment.therapist.user.name} أكد حجزك`,
        bodyEn: `${appointment.therapist.user.name} confirmed your booking`,
      },
    });
    return appointment;
  }

  async decline(id: string, therapistId: string) {
    const { count } = await this.prisma.appointment.updateMany({
      where: { id, therapistId, status: AppointmentStatus.PENDING },
      data: { status: AppointmentStatus.DECLINED },
    });
    if (count === 0) {
      throw new BadRequestException('This request is no longer available to decline');
    }
    await this.appendStatusEvent(id, AppointmentStatus.DECLINED);
    await this.releaseLateFees(id);
    const appointment = await this.prisma.appointment.findUniqueOrThrow({
      where: { id },
      include: APPOINTMENT_INCLUDE,
    });
    if (await this.reassign(id)) return appointment;
    await this.prisma.notification.create({
      data: {
        userId: appointment.patientId,
        kind: NotificationKind.REMINDER,
        titleAr: 'تم رفض الحجز',
        titleEn: 'Booking declined',
        bodyAr: `${appointment.therapist.user.name} لم يتمكن من قبول حجزك`,
        bodyEn: `${appointment.therapist.user.name} was unable to accept your booking`,
      },
    });
    return appointment;
  }

  /** Therapist leaves for a confirmed visit; the patient is told and can
   * follow the therapist's position (see [reportLocation]) until arrival. */
  async markEnRoute(id: string, therapistId: string) {
    const { count } = await this.prisma.appointment.updateMany({
      where: { id, therapistId, status: AppointmentStatus.CONFIRMED },
      data: { status: AppointmentStatus.EN_ROUTE },
    });
    if (count === 0) {
      throw new BadRequestException('Appointment must be confirmed to set out');
    }
    await this.appendStatusEvent(id, AppointmentStatus.EN_ROUTE);
    const appointment = await this.prisma.appointment.findUniqueOrThrow({
      where: { id },
      include: APPOINTMENT_INCLUDE,
    });
    await this.prisma.notification.create({
      data: {
        userId: appointment.patientId,
        kind: NotificationKind.REMINDER,
        titleAr: 'الأخصائي في الطريق',
        titleEn: 'Your therapist is on the way',
        bodyAr: `${appointment.therapist.user.name} انطلق إليك — تابع موقعه من التطبيق`,
        bodyEn: `${appointment.therapist.user.name} has set out — follow them live in the app`,
      },
    });
    return appointment;
  }

  /** Stores the therapist's latest position while EN_ROUTE. Returns only a
   * tiny ack — this is called every few seconds. */
  async reportLocation(id: string, therapistId: string, lat: number, lng: number) {
    const { count } = await this.prisma.appointment.updateMany({
      where: { id, therapistId, status: AppointmentStatus.EN_ROUTE },
      data: { therapistLat: lat, therapistLng: lng, therapistLocatedAt: new Date() },
    });
    if (count === 0) throw new BadRequestException('Location is only shared while on the way');
    return { ok: true };
  }

  async markArrived(id: string, therapistId: string) {
    const { count } = await this.prisma.appointment.updateMany({
      where: {
        id,
        therapistId,
        status: { in: [AppointmentStatus.CONFIRMED, AppointmentStatus.EN_ROUTE] },
      },
      // Live position is only for the trip; drop it once there.
      data: { status: AppointmentStatus.ARRIVED, therapistLat: null, therapistLng: null, therapistLocatedAt: null },
    });
    if (count === 0) {
      throw new BadRequestException('Appointment must be confirmed or en route to mark as arrived');
    }
    await this.appendStatusEvent(id, AppointmentStatus.ARRIVED);
    const appointment = await this.prisma.appointment.findUniqueOrThrow({
      where: { id },
      include: APPOINTMENT_INCLUDE,
    });
    await this.prisma.notification.create({
      data: {
        userId: appointment.patientId,
        kind: NotificationKind.REMINDER,
        titleAr: 'وصل المعالج',
        titleEn: 'Your therapist has arrived',
        bodyAr: `${appointment.therapist.user.name} وصل إلى موقع الجلسة`,
        bodyEn: `${appointment.therapist.user.name} has arrived for your session`,
      },
    });
    return appointment;
  }

  async startSession(id: string, therapistId: string) {
    const { count } = await this.prisma.appointment.updateMany({
      where: { id, therapistId, status: AppointmentStatus.ARRIVED },
      data: { status: AppointmentStatus.IN_SESSION, startedAt: new Date() },
    });
    if (count === 0) {
      throw new BadRequestException('Appointment must be arrived to start the session');
    }
    await this.appendStatusEvent(id, AppointmentStatus.IN_SESSION);
    return this.prisma.appointment.findUniqueOrThrow({ where: { id }, include: APPOINTMENT_INCLUDE });
  }

  async updateSession(id: string, therapistId: string, input: SessionUpdateInput) {
    const appointment = await this.prisma.appointment.findFirst({
      where: { id, therapistId },
    });
    if (!appointment) throw new NotFoundException('Appointment not found');
    if (appointment.status !== AppointmentStatus.IN_SESSION) {
      throw new BadRequestException('Appointment must be in session to record progress');
    }

    await this.prisma.$transaction(async (tx) => {
      for (const check of input.exerciseChecks ?? []) {
        await tx.appointmentExercise.upsert({
          where: { appointmentId_exerciseId: { appointmentId: id, exerciseId: check.exerciseId } },
          create: { appointmentId: id, exerciseId: check.exerciseId, done: check.done },
          update: { done: check.done },
        });
      }
      const scalarUpdate: Prisma.AppointmentUpdateInput = {};
      if (input.painScore !== undefined) scalarUpdate.painScore = input.painScore;
      if (input.sessionNoteAr !== undefined) scalarUpdate.sessionNoteAr = input.sessionNoteAr;
      if (input.sessionNoteEn !== undefined) scalarUpdate.sessionNoteEn = input.sessionNoteEn;
      if (input.elapsedSeconds !== undefined) scalarUpdate.elapsedSeconds = input.elapsedSeconds;
      if (Object.keys(scalarUpdate).length) {
        await tx.appointment.update({ where: { id }, data: scalarUpdate });
      }
    });

    return this.prisma.appointment.findUniqueOrThrow({ where: { id }, include: APPOINTMENT_INCLUDE });
  }

  async wrapUp(id: string, therapistId: string, input: WrapUpInput) {
    const appointment = await this.prisma.appointment.findFirst({
      where: { id, therapistId },
    });
    if (!appointment) throw new NotFoundException('Appointment not found');
    if (appointment.status !== AppointmentStatus.IN_SESSION) {
      throw new BadRequestException('Appointment must be in session to wrap up');
    }
    if (input.homePlanSelected.length === 0 && (await this.settings.flag('require_home_plan'))) {
      throw new BadRequestException('Pick at least one home-plan exercise before closing the visit');
    }
    const pct = appointment.commissionPct ?? (await this.settings.commissionPct(appointment.mode));

    await this.prisma.$transaction(async (tx) => {
      await tx.appointment.update({
        where: { id },
        data: {
          status: AppointmentStatus.DONE,
          paymentCollection: input.paymentCollection,
          paidAt: new Date(),
        },
      });
      await tx.appointmentStatusEvent.create({
        data: { appointmentId: id, status: AppointmentStatus.DONE },
      });
      for (const exerciseId of input.homePlanSelected) {
        const d = input.homePlanDoses?.find((x) => x.exerciseId === exerciseId);
        // Reps and a hold time are alternatives; a hold wins if both came.
        const dose = d
          ? { sets: d.sets ?? null, reps: d.holdSeconds ? null : (d.reps ?? null), holdSeconds: d.holdSeconds ?? null, timesPerDay: d.timesPerDay ?? null }
          : {};
        await tx.appointmentHomePlanItem.upsert({
          where: { appointmentId_exerciseId: { appointmentId: id, exerciseId } },
          create: { appointmentId: id, exerciseId, selected: true, ...dose },
          update: { selected: true, ...dose },
        });
      }
      // Late-cancellation fees reserved on this booking were collected with
      // it; they belong to Khutwa, like the commission.
      const lateFees = appointment.carriedLateFees;
      // The patient paid the therapist in cash, so the therapist now owes
      // Khutwa its cut of the session fee (transport stays with them).
      await tx.commission.create({
        data: {
          therapistId,
          appointmentId: id,
          baseAmount: appointment.fee,
          pct,
          lateFees,
          amount: commissionAmount(appointment.fee, pct) + lateFees,
        },
      });
      await tx.therapistProfile.update({
        where: { userId: therapistId },
        data: { sessionsCount: { increment: 1 } },
      });
    });

    return this.prisma.appointment.findUniqueOrThrow({ where: { id }, include: APPOINTMENT_INCLUDE });
  }

  /**
   * Moves a booking that hasn't started to [newStart]. Either side may do it:
   * - the therapist moving it confirms it at the new time;
   * - the patient moving a confirmed booking sends it back to PENDING for the
   *   therapist to accept again (unless they auto-accept).
   * The other party is notified.
   */
  /** Bookings open [bookingDays] days ahead (a setting); a day of slack
   * covers the patient's calendar running on local days. */
  private async assertWithinBookingWindow(start: Date) {
    const days = await this.settings.bookingDays();
    if (start.getTime() > Date.now() + (days + 1) * 24 * 60 * 60 * 1000) {
      throw new BadRequestException(`Bookings open up to ${days} days ahead`);
    }
  }

  async reschedule(id: string, user: { id: string; role: Role }, newStart: string) {
    const start = new Date(newStart);
    if (Number.isNaN(start.getTime()) || start.getTime() < Date.now() - BOOKING_GRACE_MS) {
      throw new BadRequestException('Pick a time in the future');
    }
    await this.assertWithinBookingWindow(start);
    const existing = await this.prisma.appointment.findUnique({
      where: { id },
      include: { therapist: { select: { autoAcceptRequests: true } } },
    });
    const byPatient = existing?.patientId === user.id;
    const byTherapist = existing?.therapistId === user.id;
    if (!existing || (!byPatient && !byTherapist)) throw new NotFoundException('Appointment not found');
    if (existing.status !== AppointmentStatus.PENDING && existing.status !== AppointmentStatus.CONFIRMED) {
      throw new BadRequestException('Only bookings that have not started can be rescheduled');
    }
    const nextStatus = byTherapist
      ? AppointmentStatus.CONFIRMED
      : existing.therapist.autoAcceptRequests
        ? AppointmentStatus.CONFIRMED
        : AppointmentStatus.PENDING;

    await this.prisma.$transaction(async (tx) => {
      const end = new Date(start.getTime() + existing.durationMinutes * 60_000);
      await lockAndAssertFree(tx, existing.therapistId, start, end, id);
      const { count } = await tx.appointment.updateMany({
        where: { id, status: existing.status },
        data: {
          scheduledAt: start,
          status: nextStatus,
          requestExpiresAt: nextStatus === AppointmentStatus.PENDING ? new Date(Date.now() + REQUEST_TTL_MS) : null,
        },
      });
      if (count === 0) throw new ConflictException('The booking changed meanwhile — please try again');
      if (nextStatus !== existing.status) {
        await tx.appointmentStatusEvent.create({ data: { appointmentId: id, status: nextStatus } });
      }
    });

    const appointment = await this.prisma.appointment.findUniqueOrThrow({ where: { id }, include: APPOINTMENT_INCLUDE });
    const when = { ar: start.toLocaleString('ar', { dateStyle: 'medium', timeStyle: 'short' }), en: start.toLocaleString('en-US', { dateStyle: 'medium', timeStyle: 'short' }) };
    await this.prisma.notification.create({
      data: byTherapist
        ? {
            userId: appointment.patientId,
            kind: NotificationKind.REMINDER,
            titleAr: 'تغيّر موعد جلستك',
            titleEn: 'Your session was moved',
            bodyAr: `${appointment.therapist.user.name} نقل الموعد إلى ${when.ar}`,
            bodyEn: `${appointment.therapist.user.name} moved it to ${when.en}`,
          }
        : {
            userId: appointment.therapistId,
            kind: NotificationKind.REQUEST,
            titleAr: 'طلب تغيير موعد',
            titleEn: 'Booking moved by the patient',
            bodyAr: `${appointment.patient.name} نقل الموعد إلى ${when.ar}`,
            bodyEn: `${appointment.patient.name} moved it to ${when.en}`,
          },
    });
    return appointment;
  }

  /** Frees late fees reserved on a booking that won't happen, so the
   * patient's next booking carries them instead. */
  private releaseLateFees(appointmentId: string) {
    return this.prisma.appointment.updateMany({
      where: { lateFeeSettledById: appointmentId, lateCancelFee: { gt: 0 } },
      data: { lateFeeSettledById: null },
    });
  }

  /** Patient cancels a booking that hasn't started yet. Once the therapist
   * is on the way (EN_ROUTE onward) cancelling has to go through support. */
  async cancel(id: string, patientId: string) {
    const existing = await this.prisma.appointment.findFirst({ where: { id, patientId } });
    if (!existing) throw new NotFoundException('Appointment not found');
    // Cancelling a confirmed visit shortly before it starts costs the
    // therapist the slot, so it carries the late-cancellation fee from
    // Settings. Withdrawing an unanswered request is always free.
    const late =
      existing.status === AppointmentStatus.CONFIRMED &&
      existing.scheduledAt.getTime() - Date.now() < LATE_CANCEL_WINDOW_HOURS * 60 * 60 * 1000;
    const fee = late ? Math.max(0, Math.round(await this.settings.number('late_cancel_fee_jod'))) : 0;
    const { count } = await this.prisma.appointment.updateMany({
      where: {
        id,
        patientId,
        status: existing.status,
        AND: { status: { in: [AppointmentStatus.PENDING, AppointmentStatus.CONFIRMED] } },
      },
      data: { status: AppointmentStatus.CANCELLED, lateCancelFee: fee },
    });
    if (count === 0) {
      throw new BadRequestException('This booking can no longer be cancelled from the app');
    }
    await this.appendStatusEvent(id, AppointmentStatus.CANCELLED);
    await this.releaseLateFees(id);
    const appointment = await this.prisma.appointment.findUniqueOrThrow({
      where: { id },
      include: APPOINTMENT_INCLUDE,
    });
    await this.prisma.notification.create({
      data: {
        userId: appointment.therapistId,
        kind: NotificationKind.REMINDER,
        titleAr: 'تم إلغاء حجز',
        titleEn: 'Booking cancelled',
        bodyAr: `${appointment.patient.name} ألغى الحجز بتاريخ ${appointment.scheduledAt.toLocaleDateString('ar')}`,
        bodyEn: `${appointment.patient.name} cancelled the booking on ${appointment.scheduledAt.toLocaleDateString('en-US')}`,
      },
    });
    return appointment;
  }

  async addReview(id: string, patientId: string, stars: number, textAr: string, textEn: string) {
    const appointment = await this.prisma.appointment.findFirst({
      where: { id, patientId, status: AppointmentStatus.DONE },
    });
    if (!appointment) throw new NotFoundException('Appointment not found or not completed yet');

    try {
      await this.prisma.review.create({
        data: {
          appointmentId: id,
          therapistId: appointment.therapistId,
          authorId: patientId,
          stars,
          textAr,
          textEn,
        },
      });
    } catch (e) {
      if (e instanceof Prisma.PrismaClientKnownRequestError && e.code === 'P2002') {
        throw new BadRequestException('This appointment has already been reviewed');
      }
      throw e;
    }

    const agg = await this.prisma.review.aggregate({
      where: { therapistId: appointment.therapistId },
      _avg: { stars: true },
      _count: { stars: true },
    });
    await this.prisma.therapistProfile.update({
      where: { userId: appointment.therapistId },
      data: {
        rating: agg._avg.stars ?? 5,
        ratingCount: agg._count.stars,
      },
    });

    return this.prisma.appointment.findUniqueOrThrow({ where: { id }, include: APPOINTMENT_INCLUDE });
  }
}
