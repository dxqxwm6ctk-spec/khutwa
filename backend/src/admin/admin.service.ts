import { Injectable } from '@nestjs/common';
import { AppointmentStatus, PayoutStatus, Prisma, VerificationStage } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

const ADMIN_APPOINTMENT_INCLUDE = {
  patient: { select: { id: true, name: true, phone: true } },
  therapist: {
    include: { user: { select: { id: true, name: true, phone: true } } },
  },
} satisfies Prisma.AppointmentInclude;

@Injectable()
export class AdminService {
  constructor(private prisma: PrismaService) {}

  async overview() {
    const startOfMonth = new Date();
    startOfMonth.setDate(1);
    startOfMonth.setHours(0, 0, 0, 0);

    const [
      appointmentsThisMonth,
      doneThisMonth,
      gmvAgg,
      activeTherapists,
      newPatientsThisMonth,
    ] = await Promise.all([
      this.prisma.appointment.count({ where: { createdAt: { gte: startOfMonth } } }),
      this.prisma.appointment.count({
        where: { status: AppointmentStatus.DONE, createdAt: { gte: startOfMonth } },
      }),
      this.prisma.appointment.aggregate({
        where: { status: AppointmentStatus.DONE, createdAt: { gte: startOfMonth } },
        _sum: { fee: true },
      }),
      this.prisma.therapistProfile.count({ where: { isAvailable: true } }),
      this.prisma.user.count({ where: { role: 'PATIENT', createdAt: { gte: startOfMonth } } }),
    ]);

    return {
      appointmentsThisMonth,
      doneThisMonth,
      gmvThisMonth: gmvAgg._sum.fee ?? 0,
      activeTherapists,
      newPatientsThisMonth,
    };
  }

  opsBoard(filters: { status?: AppointmentStatus }) {
    return this.prisma.appointment.findMany({
      where: filters.status ? { status: filters.status } : undefined,
      include: ADMIN_APPOINTMENT_INCLUDE,
      orderBy: { scheduledAt: 'desc' },
      take: 100,
    });
  }

  verificationQueue() {
    return this.prisma.therapistProfile.findMany({
      where: {
        verificationStage: {
          in: [VerificationStage.NEW, VerificationStage.REVIEW, VerificationStage.DOCS_MISSING],
        },
      },
      include: { user: { select: { id: true, name: true, phone: true, createdAt: true } } },
      orderBy: { userId: 'asc' },
    });
  }

  updateVerificationStage(therapistId: string, stage: VerificationStage) {
    return this.prisma.therapistProfile.update({
      where: { userId: therapistId },
      data: { verificationStage: stage },
    });
  }

  async finance() {
    const [payouts, pendingAgg, settledAgg] = await Promise.all([
      this.prisma.payout.findMany({
        include: { therapist: { include: { user: { select: { id: true, name: true } } } } },
        orderBy: { createdAt: 'desc' },
        take: 100,
      }),
      this.prisma.payout.aggregate({
        where: { status: PayoutStatus.PENDING },
        _sum: { amount: true },
        _count: { id: true },
      }),
      this.prisma.payout.aggregate({
        where: { status: PayoutStatus.SETTLED },
        _sum: { amount: true },
        _count: { id: true },
      }),
    ]);
    return {
      payouts,
      totals: {
        pendingAmount: pendingAgg._sum.amount ?? 0,
        pendingCount: pendingAgg._count.id,
        settledAmount: settledAgg._sum.amount ?? 0,
        settledCount: settledAgg._count.id,
      },
    };
  }

  async getSettings() {
    const rows = await this.prisma.platformSetting.findMany();
    return Object.fromEntries(rows.map((r) => [r.key, r.value]));
  }

  async updateSettings(patch: Record<string, string>) {
    await this.prisma.$transaction(
      Object.entries(patch).map(([key, value]) =>
        this.prisma.platformSetting.upsert({
          where: { key },
          create: { key, value },
          update: { value },
        }),
      ),
    );
    return this.getSettings();
  }
}
