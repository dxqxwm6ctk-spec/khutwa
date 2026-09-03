import {
  BadRequestException,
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
} from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

const REQUEST_TTL_MS = 15 * 60 * 1000;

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
  therapist: {
    include: { user: { select: { id: true, name: true, phone: true, avatarInitials: true } } },
  },
  statusHistory: { orderBy: { createdAt: 'asc' as const } },
  exerciseChecks: true,
  homePlanItems: true,
  files: true,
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
}

export interface SessionUpdateInput {
  exerciseChecks?: { exerciseId: string; done: boolean }[];
  painScore?: number;
  sessionNoteAr?: string;
  sessionNoteEn?: string;
  elapsedSeconds?: number;
}

export interface WrapUpInput {
  homePlanSelected: string[];
  paymentCollection: PaymentCollection;
}

@Injectable()
export class AppointmentsService {
  constructor(private prisma: PrismaService) {}

  // ============== Patient ==============

  async create(patientId: string, input: CreateAppointmentInput) {
    const therapist = await this.prisma.therapistProfile.findUnique({
      where: { userId: input.therapistId },
    });
    if (!therapist) throw new NotFoundException('Therapist not found');
    if (!therapist.isAvailable) {
      throw new BadRequestException('This therapist is not currently accepting requests');
    }

    const appointment = await this.prisma.$transaction(async (tx) => {
      const created = await tx.appointment.create({
        data: {
          patientId,
          therapistId: input.therapistId,
          familyMemberId: input.familyMemberId,
          addressId: input.addressId,
          mode: input.mode ?? 'HOME',
          scheduledAt: new Date(input.scheduledAt),
          durationMinutes: input.durationMinutes ?? 60,
          fee: therapist.price,
          conditionAr: input.conditionAr,
          conditionEn: input.conditionEn,
          patientNoteAr: input.patientNoteAr,
          patientNoteEn: input.patientNoteEn,
          paymentMethod: input.paymentMethod ?? 'CASH',
          requestExpiresAt: new Date(Date.now() + REQUEST_TTL_MS),
          statusHistory: { create: { status: AppointmentStatus.PENDING } },
        },
        include: APPOINTMENT_INCLUDE,
      });
      await tx.notification.create({
        data: {
          userId: input.therapistId,
          kind: NotificationKind.REQUEST,
          titleAr: 'طلب حجز جديد',
          titleEn: 'New booking request',
          bodyAr: `لديك طلب حجز جديد بتاريخ ${created.scheduledAt.toLocaleDateString('ar')}`,
          bodyEn: `You have a new booking request for ${created.scheduledAt.toLocaleDateString('en-US')}`,
        },
      });
      return created;
    });
    return appointment;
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
  myAppointments(patientId: string, tab: 'upcoming' | 'past') {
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
   * the product's "new requests always surface" behavior. */
  therapistToday(therapistId: string) {
    const startOfDay = new Date();
    startOfDay.setHours(0, 0, 0, 0);
    const endOfDay = new Date();
    endOfDay.setHours(23, 59, 59, 999);
    return this.prisma.appointment.findMany({
      where: {
        therapistId,
        OR: [
          { scheduledAt: { gte: startOfDay, lte: endOfDay } },
          { status: AppointmentStatus.PENDING },
        ],
      },
      include: APPOINTMENT_INCLUDE,
      orderBy: { scheduledAt: 'asc' },
    });
  }

  therapistAgenda(therapistId: string, date: string) {
    const day = new Date(`${date}T00:00:00`);
    if (Number.isNaN(day.getTime())) {
      throw new BadRequestException('Invalid date — expected YYYY-MM-DD');
    }
    const startOfDay = new Date(day);
    const endOfDay = new Date(day);
    endOfDay.setHours(23, 59, 59, 999);
    return this.prisma.appointment.findMany({
      where: { therapistId, scheduledAt: { gte: startOfDay, lte: endOfDay } },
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
      where: { id, therapistId, status: AppointmentStatus.PENDING },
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
    const appointment = await this.prisma.appointment.findUniqueOrThrow({
      where: { id },
      include: APPOINTMENT_INCLUDE,
    });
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

  async markArrived(id: string, therapistId: string) {
    const { count } = await this.prisma.appointment.updateMany({
      where: {
        id,
        therapistId,
        status: { in: [AppointmentStatus.CONFIRMED, AppointmentStatus.EN_ROUTE] },
      },
      data: { status: AppointmentStatus.ARRIVED },
    });
    if (count === 0) {
      throw new BadRequestException('Appointment must be confirmed or en route to mark as arrived');
    }
    await this.appendStatusEvent(id, AppointmentStatus.ARRIVED);
    return this.prisma.appointment.findUniqueOrThrow({ where: { id }, include: APPOINTMENT_INCLUDE });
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
        await tx.appointmentHomePlanItem.upsert({
          where: { appointmentId_exerciseId: { appointmentId: id, exerciseId } },
          create: { appointmentId: id, exerciseId, selected: true },
          update: { selected: true },
        });
      }
      await tx.payout.create({
        data: { therapistId, appointmentId: id, amount: appointment.fee },
      });
      await tx.therapistProfile.update({
        where: { userId: therapistId },
        data: { sessionsCount: { increment: 1 } },
      });
    });

    return this.prisma.appointment.findUniqueOrThrow({ where: { id }, include: APPOINTMENT_INCLUDE });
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
