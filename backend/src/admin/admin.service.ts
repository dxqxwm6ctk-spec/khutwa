import { BadRequestException, ConflictException, Injectable, NotFoundException } from '@nestjs/common';
import { AppointmentStatus, PayoutStatus, Prisma, Role, VerificationStage } from '@prisma/client';
import { normalizeJordanPhone } from '../auth/auth.service';
import { monthRange } from '../config/month';
import { WhatsappService } from '../auth/whatsapp.service';
import { assertValidSettings, SettingsService } from '../config/settings.service';
import { DOCUMENT_META_SELECT } from '../documents/documents.service';
import { PrismaService } from '../prisma/prisma.service';
import { isMohLicensed, requiredDocuments } from '../therapists/application.service';

const ADMIN_APPOINTMENT_INCLUDE = {
  patient: { select: { id: true, name: true, phone: true } },
  therapist: {
    include: { user: { select: { id: true, name: true, phone: true } } },
  },
} satisfies Prisma.AppointmentInclude;

@Injectable()
export class AdminService {
  constructor(
    private prisma: PrismaService,
    private settings: SettingsService,
    private whatsapp: WhatsappService,
  ) {}

  /** The OpenWA gateway as the dashboard sees it: whether it is set up, the
   * admin switch, the linked session's state, and the last day's traffic. */
  async whatsappStatus() {
    const dayAgo = new Date(Date.now() - 24 * 60 * 60 * 1000);
    const [enabled, session, sent, failed] = await Promise.all([
      this.settings.flag('whatsapp_notifications'),
      this.whatsapp.sessionStatus(),
      this.prisma.notification.count({ where: { whatsappSentAt: { gte: dayAgo } } }),
      this.prisma.notification.count({ where: { whatsappSentAt: null, whatsappAttempts: { gte: 3 }, createdAt: { gte: dayAgo } } }),
    ]);
    return { configured: this.whatsapp.isRealProvider, enabled, session, sentLastDay: sent, failedLastDay: failed };
  }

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
      take: 300,
    });
  }

  async verificationQueue() {
    const rows = await this.prisma.therapistProfile.findMany({
      where: {
        verificationStage: {
          in: [VerificationStage.NEW, VerificationStage.REVIEW, VerificationStage.DOCS_MISSING],
        },
        // Sign-ups still filling in their application aren't in the queue yet.
        submittedAt: { not: null },
      },
      include: {
        user: { select: { id: true, name: true, phone: true, createdAt: true } },
        documents: { select: DOCUMENT_META_SELECT, orderBy: { createdAt: 'asc' } },
      },
      orderBy: { submittedAt: 'asc' },
    });
    // The papers each one needs depend on what they practise (see
    // ApplicationService), so the checklist comes from the same rule.
    return rows.map((r) => ({ ...r, requiredDocuments: requiredDocuments(r), mohLicensed: isMohLicensed(r) }));
  }

  /**
   * Commission ledger. Patients pay therapists in cash, so each completed
   * session leaves the therapist owing Khutwa its commission until an admin
   * records it as received.
   *
   * With [month] ("2026-09", Amman time) the ledger and the period figures
   * cover that month; balances and totals are always what is outstanding now.
   */
  async finance(month?: string) {
    const range = month ? monthRange(month) : null;
    // A session's commission falls due [dueDays] after it (a setting).
    const dueDays = await this.settings.commissionDueDays();
    const overdueBefore = new Date(Date.now() - dueDays * 24 * 60 * 60 * 1000);
    const [byTherapist, recent, owedAgg, receivedAgg, period, overdueBy] = await Promise.all([
      this.prisma.commission.groupBy({
        by: ['therapistId', 'status'],
        _sum: { amount: true },
        _count: { id: true },
        _min: { createdAt: true },
      }),
      this.prisma.commission.findMany({
        where: range ? { createdAt: { gte: range.from, lt: range.to } } : undefined,
        orderBy: { createdAt: 'desc' },
        take: range ? 1000 : 100,
        select: {
          id: true,
          amount: true,
          pct: true,
          baseAmount: true,
          lateFees: true,
          status: true,
          note: true,
          createdAt: true,
          settledAt: true,
          therapist: { select: { userId: true, user: { select: { name: true } } } },
          appointment: { select: { scheduledAt: true, patient: { select: { name: true } } } },
        },
      }),
      this.prisma.commission.aggregate({
        where: { status: PayoutStatus.PENDING },
        _sum: { amount: true },
        _count: { id: true },
      }),
      this.prisma.commission.aggregate({
        where: { status: PayoutStatus.SETTLED },
        _sum: { amount: true },
        _count: { id: true },
      }),
      range ? this.financePeriod(range) : null,
      this.prisma.commission.groupBy({
        by: ['therapistId'],
        where: { status: PayoutStatus.PENDING, createdAt: { lt: overdueBefore } },
        _sum: { amount: true },
        _count: { id: true },
      }),
    ]);
    const overdueMap = new Map(overdueBy.map((g) => [g.therapistId, { amount: g._sum.amount ?? 0, count: g._count.id }]));

    const names = new Map(
      (
        await this.prisma.user.findMany({
          where: { id: { in: [...new Set(byTherapist.map((g) => g.therapistId))] } },
          select: { id: true, name: true, phone: true },
        })
      ).map((u) => [u.id, u]),
    );
    const therapists = new Map<
      string,
      {
        therapistId: string;
        name: string;
        phone: string;
        owed: number;
        owedCount: number;
        oldestOwedAt: Date | null;
        /** When the oldest unpaid commission falls due. */
        nextDueAt: Date | null;
        overdue: number;
        overdueCount: number;
        received: number;
      }
    >();
    for (const g of byTherapist) {
      const row = therapists.get(g.therapistId) ?? {
        therapistId: g.therapistId,
        name: names.get(g.therapistId)?.name ?? '',
        phone: names.get(g.therapistId)?.phone ?? '',
        owed: 0,
        owedCount: 0,
        oldestOwedAt: null,
        nextDueAt: null,
        overdue: overdueMap.get(g.therapistId)?.amount ?? 0,
        overdueCount: overdueMap.get(g.therapistId)?.count ?? 0,
        received: 0,
      };
      if (g.status === PayoutStatus.PENDING) {
        row.owed += g._sum.amount ?? 0;
        row.owedCount += g._count.id;
        row.oldestOwedAt = g._min.createdAt;
        row.nextDueAt = g._min.createdAt && new Date(g._min.createdAt.getTime() + dueDays * 24 * 60 * 60 * 1000);
      } else if (g.status === PayoutStatus.SETTLED) {
        row.received += g._sum.amount ?? 0;
      }
      therapists.set(g.therapistId, row);
    }

    return {
      therapists: [...therapists.values()].sort((a, b) => b.owed - a.owed),
      recent,
      totals: {
        owedAmount: owedAgg._sum.amount ?? 0,
        owedCount: owedAgg._count.id,
        receivedAmount: receivedAgg._sum.amount ?? 0,
        receivedCount: receivedAgg._count.id,
        overdueAmount: overdueBy.reduce((s, g) => s + (g._sum.amount ?? 0), 0),
        overdueCount: overdueBy.reduce((s, g) => s + g._count.id, 0),
      },
      dueDays,
      period: period && { month, ...period },
    };
  }

  /** Sessions completed in [range]: cash the therapists collected (fee,
   * transport and late fees, as on their earnings screen), the commission
   * they generated, and commission recorded as received in the range. */
  private async financePeriod(range: { from: Date; to: Date }) {
    const [rows, received] = await Promise.all([
      this.prisma.commission.findMany({
        where: { createdAt: { gte: range.from, lt: range.to } },
        select: { amount: true, lateFees: true, status: true, appointment: { select: { fee: true, transportFee: true } } },
      }),
      this.prisma.commission.aggregate({
        where: { status: PayoutStatus.SETTLED, settledAt: { gte: range.from, lt: range.to } },
        _sum: { amount: true },
      }),
    ]);
    return {
      sessions: rows.length,
      collected: rows.reduce((s, r) => s + r.appointment.fee + r.appointment.transportFee + r.lateFees, 0),
      commission: rows.reduce((s, r) => s + (r.status === PayoutStatus.WAIVED ? 0 : r.amount), 0),
      received: received._sum.amount ?? 0,
    };
  }

  /** Records that [therapistId] paid everything they owed. */
  async settleCommissions(therapistId: string) {
    const pending = await this.prisma.commission.findMany({
      where: { therapistId, status: PayoutStatus.PENDING },
      select: { id: true, amount: true },
    });
    if (!pending.length) return { settledCount: 0, settledAmount: 0 };
    const { count } = await this.prisma.commission.updateMany({
      where: { id: { in: pending.map((p) => p.id) }, status: PayoutStatus.PENDING },
      data: { status: PayoutStatus.SETTLED, settledAt: new Date() },
    });
    const settledAmount = pending.reduce((s, p) => s + p.amount, 0);
    await this.prisma.notification.create({
      data: {
        userId: therapistId,
        kind: 'PAYOUT',
        titleAr: 'تم استلام العمولة',
        titleEn: 'Commission received',
        bodyAr: `سجّلت خطوة استلام ${settledAmount} د.أ منك — شكراً`,
        bodyEn: `Khutwa recorded ${settledAmount} JOD received from you — thank you`,
      },
    });
    return { settledCount: count, settledAmount };
  }

  /** Records one session's commission as received. */
  async settleCommission(id: string) {
    const row = await this.prisma.commission.findUnique({ where: { id } });
    if (!row) throw new NotFoundException('Commission not found');
    if (row.status === PayoutStatus.SETTLED) return row;
    const settled = await this.prisma.commission.update({
      where: { id },
      data: { status: PayoutStatus.SETTLED, settledAt: new Date() },
    });
    await this.prisma.notification.create({
      data: {
        userId: row.therapistId,
        kind: 'PAYOUT',
        titleAr: 'تم استلام العمولة',
        titleEn: 'Commission received',
        bodyAr: `سجّلت خطوة استلام ${row.amount} د.أ منك — شكراً`,
        bodyEn: `Khutwa recorded ${row.amount} JOD received from you — thank you`,
      },
    });
    return settled;
  }

  /** Lets the therapist off one session's commission; [note] says why. */
  async waiveCommission(id: string, note: string) {
    const row = await this.prisma.commission.findUnique({ where: { id } });
    if (!row) throw new NotFoundException('Commission not found');
    if (row.status !== PayoutStatus.PENDING) throw new BadRequestException('Only an unpaid commission can be waived');
    const waived = await this.prisma.commission.update({
      where: { id },
      data: { status: PayoutStatus.WAIVED, note: note.trim() },
    });
    await this.prisma.notification.create({
      data: {
        userId: row.therapistId,
        kind: 'PAYOUT',
        titleAr: 'أُعفيت من عمولة',
        titleEn: 'Commission waived',
        bodyAr: `أعفتك خطوة من عمولة ${row.amount} د.أ`,
        bodyEn: `Khutwa waived a ${row.amount} JOD commission`,
      },
    });
    return waived;
  }

  /** Puts a commission marked received or waived by mistake back to owed. */
  async reopenCommission(id: string) {
    const row = await this.prisma.commission.findUnique({ where: { id } });
    if (!row) throw new NotFoundException('Commission not found');
    if (row.status === PayoutStatus.PENDING) return row;
    return this.prisma.commission.update({
      where: { id },
      data: { status: PayoutStatus.PENDING, settledAt: null, note: null },
    });
  }

  // ----- therapist management -----

  /** Everything the dashboard needs to manage one therapist: profile and
   * status, their balance with Khutwa, and their full commission ledger. */
  async therapistDetail(id: string) {
    const profile = await this.prisma.therapistProfile.findUnique({
      where: { userId: id },
      select: {
        userId: true,
        category: true,
        specialtyAr: true,
        specialtyEn: true,
        areaAr: true,
        areaEn: true,
        price: true,
        rating: true,
        ratingCount: true,
        sessionsCount: true,
        isAvailable: true,
        verificationStage: true,
        suspendedAt: true,
        suspendReason: true,
        commissionPctOverride: true,
        photoUpdatedAt: true,
        user: { select: { name: true, nameEn: true, phone: true, email: true, createdAt: true, bannedAt: true, deletedAt: true } },
      },
    });
    if (!profile) throw new NotFoundException('Therapist not found');

    const dueDays = await this.settings.commissionDueDays();
    const overdueBefore = new Date(Date.now() - dueDays * 24 * 60 * 60 * 1000);
    const [byStatus, overdue, oldest, ledger, upcoming, homePct, onlinePct] = await Promise.all([
      this.prisma.commission.groupBy({
        by: ['status'],
        where: { therapistId: id },
        _sum: { amount: true },
        _count: { id: true },
      }),
      this.prisma.commission.aggregate({
        where: { therapistId: id, status: PayoutStatus.PENDING, createdAt: { lt: overdueBefore } },
        _sum: { amount: true },
      }),
      this.prisma.commission.findFirst({
        where: { therapistId: id, status: PayoutStatus.PENDING },
        orderBy: { createdAt: 'asc' },
        select: { createdAt: true },
      }),
      this.prisma.commission.findMany({
        where: { therapistId: id },
        orderBy: { createdAt: 'desc' },
        take: 500,
        select: {
          id: true,
          amount: true,
          pct: true,
          baseAmount: true,
          lateFees: true,
          status: true,
          note: true,
          createdAt: true,
          settledAt: true,
          appointment: { select: { scheduledAt: true, mode: true, patient: { select: { name: true } } } },
        },
      }),
      this.prisma.appointment.count({
        where: {
          therapistId: id,
          status: { in: [AppointmentStatus.PENDING, AppointmentStatus.CONFIRMED, AppointmentStatus.EN_ROUTE, AppointmentStatus.ARRIVED, AppointmentStatus.IN_SESSION] },
        },
      }),
      this.settings.commissionPct('HOME'),
      this.settings.commissionPct('ONLINE'),
    ]);
    const sum = (status: PayoutStatus) => byStatus.find((g) => g.status === status);
    return {
      ...profile,
      activeBookings: upcoming,
      rates: { home: homePct, online: onlinePct },
      balance: {
        owed: sum(PayoutStatus.PENDING)?._sum.amount ?? 0,
        owedCount: sum(PayoutStatus.PENDING)?._count.id ?? 0,
        overdue: overdue._sum.amount ?? 0,
        nextDueAt: oldest && new Date(oldest.createdAt.getTime() + dueDays * 24 * 60 * 60 * 1000),
        received: sum(PayoutStatus.SETTLED)?._sum.amount ?? 0,
        waived: sum(PayoutStatus.WAIVED)?._sum.amount ?? 0,
        dueDays,
      },
      ledger,
    };
  }

  /** Takes a therapist off the platform for patients (search, profile, new
   * bookings) without locking them out: they can still finish booked
   * sessions and settle what they owe. */
  async suspendTherapist(id: string, reason?: string) {
    const profile = await this.prisma.therapistProfile.findUnique({ where: { userId: id } });
    if (!profile) throw new NotFoundException('Therapist not found');
    const note = reason?.trim() || null;
    await this.prisma.therapistProfile.update({
      where: { userId: id },
      data: { suspendedAt: new Date(), suspendReason: note },
    });
    await this.prisma.notification.create({
      data: {
        userId: id,
        kind: 'LICENSE',
        titleAr: 'تم إيقاف حسابك مؤقتاً',
        titleEn: 'Your account is suspended',
        bodyAr: note
          ? `لن يظهر ملفك للمرضى ولن تصلك طلبات جديدة. السبب: ${note}`
          : 'لن يظهر ملفك للمرضى ولن تصلك طلبات جديدة. تواصل مع الدعم للتفاصيل.',
        bodyEn: note
          ? `Patients won't see your profile and you won't get new requests. Reason: ${note}`
          : "Patients won't see your profile and you won't get new requests. Contact support for details.",
      },
    });
    return { ok: true };
  }

  async unsuspendTherapist(id: string) {
    const profile = await this.prisma.therapistProfile.findUnique({ where: { userId: id } });
    if (!profile) throw new NotFoundException('Therapist not found');
    if (!profile.suspendedAt) return { ok: true };
    await this.prisma.therapistProfile.update({
      where: { userId: id },
      data: { suspendedAt: null, suspendReason: null },
    });
    await this.prisma.notification.create({
      data: {
        userId: id,
        kind: 'LICENSE',
        titleAr: 'أُعيد تفعيل حسابك',
        titleEn: 'Your account is active again',
        bodyAr: 'ملفك ظاهر للمرضى من جديد ويمكنك استقبال الطلبات',
        bodyEn: 'Patients can see your profile again and you can take requests',
      },
    });
    return { ok: true };
  }

  /** Sets (or with null clears) this therapist's own commission rate. It
   * applies to bookings made from now on; existing ones keep their rate. */
  async setTherapistCommission(id: string, pct: number | null) {
    const profile = await this.prisma.therapistProfile.findUnique({ where: { userId: id } });
    if (!profile) throw new NotFoundException('Therapist not found');
    await this.prisma.therapistProfile.update({ where: { userId: id }, data: { commissionPctOverride: pct } });
    return { ok: true, commissionPctOverride: pct };
  }

  // ----- service zones -----

  /** Zones with how many approved therapists are based in each (matched by
   * Arabic area name, the same rule search uses). */
  async listZones() {
    const [zones, counts] = await Promise.all([
      this.prisma.serviceZone.findMany({ orderBy: [{ sortOrder: 'asc' }, { nameEn: 'asc' }] }),
      this.prisma.therapistProfile.groupBy({
        by: ['areaAr'],
        where: { verificationStage: VerificationStage.APPROVED },
        _count: { userId: true },
      }),
    ]);
    const byArea = new Map(counts.map((c) => [c.areaAr, c._count.userId]));
    return zones.map((z) => ({ ...z, therapistCount: byArea.get(z.nameAr) ?? 0 }));
  }

  async setZoneActive(id: string, active: boolean) {
    const zone = await this.prisma.serviceZone.findUnique({ where: { id } });
    if (!zone) throw new NotFoundException('Zone not found');
    return this.prisma.serviceZone.update({ where: { id }, data: { active } });
  }

  async addZone(nameAr: string, nameEn: string) {
    const max = await this.prisma.serviceZone.aggregate({ _max: { sortOrder: true } });
    try {
      return await this.prisma.serviceZone.create({
        data: { nameAr: nameAr.trim(), nameEn: nameEn.trim(), sortOrder: (max._max.sortOrder ?? 0) + 1 },
      });
    } catch (e) {
      if (e instanceof Prisma.PrismaClientKnownRequestError && e.code === 'P2002') {
        throw new ConflictException('That zone already exists');
      }
      throw e;
    }
  }

  // ----- all users (patients, therapists, admins) -----

  /** Paged, searchable directory across every account. [search] matches name
   * (either language) or phone; results are newest first. Soft-deleted
   * accounts are hidden unless [opts.includeDeleted]. */
  async listUsers(opts: { role?: Role; search?: string; page: number; pageSize: number; includeDeleted?: boolean }) {
    const where: Prisma.UserWhereInput = {
      ...(opts.includeDeleted ? {} : { deletedAt: null }),
      ...(opts.role ? { role: opts.role } : {}),
      ...(opts.search
        ? {
            OR: [
              { name: { contains: opts.search, mode: 'insensitive' } },
              { nameEn: { contains: opts.search, mode: 'insensitive' } },
              { phone: { contains: opts.search } },
            ],
          }
        : {}),
    };
    const [total, users] = await Promise.all([
      this.prisma.user.count({ where }),
      this.prisma.user.findMany({
        where,
        select: {
          id: true,
          name: true,
          nameEn: true,
          phone: true,
          role: true,
          createdAt: true,
          bannedAt: true,
          banReason: true,
          deletedAt: true,
          therapistProfile: {
            select: { verificationStage: true, isAvailable: true, suspendedAt: true, rating: true, sessionsCount: true },
          },
          _count: { select: { patientAppointments: true } },
        },
        orderBy: { createdAt: 'desc' },
        skip: opts.page * opts.pageSize,
        take: opts.pageSize,
      }),
    ]);
    return { total, users };
  }

  /** Suspends a user's access immediately: blocks future logins and revokes
   * every current session. Admins can't ban themselves or another admin
   * (use [removeTeamMember] to remove dashboard access instead). */
  async banUser(id: string, byUserId: string, reason?: string) {
    if (id === byUserId) throw new BadRequestException("You can't ban yourself");
    const target = await this.prisma.user.findUnique({ where: { id } });
    if (!target || target.deletedAt) throw new NotFoundException('User not found');
    if (target.role === Role.ADMIN) throw new BadRequestException('Admins cannot be banned here');
    await this.prisma.$transaction([
      this.prisma.user.update({ where: { id }, data: { bannedAt: new Date(), banReason: reason?.trim() || null } }),
      this.prisma.refreshToken.updateMany({ where: { userId: id, revokedAt: null }, data: { revokedAt: new Date() } }),
    ]);
    return { ok: true };
  }

  async unbanUser(id: string) {
    const target = await this.prisma.user.findUnique({ where: { id } });
    if (!target || target.deletedAt) throw new NotFoundException('User not found');
    await this.prisma.user.update({ where: { id }, data: { bannedAt: null, banReason: null } });
    return { ok: true };
  }

  /** Edits a user's own profile fields from the dashboard. Changing [phone]
   * changes how they log in (OTP goes to the new number) — the caller is
   * expected to have warned about that in the UI. */
  async updateUser(id: string, patch: { name?: string; nameEn?: string; phone?: string }) {
    const target = await this.prisma.user.findUnique({ where: { id } });
    if (!target || target.deletedAt) throw new NotFoundException('User not found');
    const data: Prisma.UserUpdateInput = {};
    if (patch.name !== undefined) data.name = patch.name.trim();
    if (patch.nameEn !== undefined) data.nameEn = patch.nameEn.trim() || null;
    if (patch.phone !== undefined) {
      const phone = normalizeJordanPhone(patch.phone);
      if (phone !== target.phone) {
        const clash = await this.prisma.user.findUnique({ where: { phone } });
        if (clash) throw new ConflictException('That phone number is already in use');
        data.phone = phone;
      }
    }
    return this.prisma.user.update({
      where: { id },
      data,
      select: { id: true, name: true, nameEn: true, phone: true, role: true },
    });
  }

  /** Soft-deletes a user: hides them from the directory and blocks login,
   * without touching their historical data (bookings, chats, commissions,
   * reviews) — a hard delete would violate foreign-key constraints on any
   * account with real activity. Frees up their phone number for reuse by
   * suffixing it, since [phone] is unique. */
  async deleteUser(id: string, byUserId: string) {
    if (id === byUserId) throw new BadRequestException("You can't delete yourself");
    const target = await this.prisma.user.findUnique({ where: { id } });
    if (!target || target.deletedAt) throw new NotFoundException('User not found');
    if (target.role === Role.ADMIN) throw new BadRequestException('Admins cannot be deleted here');
    const deletedAt = new Date();
    await this.prisma.$transaction([
      this.prisma.user.update({
        where: { id },
        data: {
          deletedAt,
          bannedAt: target.bannedAt ?? deletedAt,
          phone: target.phone ? `${target.phone}__deleted__${id}` : null,
        },
      }),
      this.prisma.refreshToken.updateMany({ where: { userId: id, revokedAt: null }, data: { revokedAt: new Date() } }),
    ]);
    return { ok: true };
  }

  // ----- dashboard team (ADMIN accounts) -----

  listTeam() {
    return this.prisma.user.findMany({
      where: { role: Role.ADMIN },
      select: { id: true, name: true, nameEn: true, phone: true, createdAt: true },
      orderBy: { createdAt: 'asc' },
    });
  }

  /** Creates an admin account for a phone number that isn't registered yet;
   * they sign in to the dashboard with the normal OTP flow. Existing patient
   * or therapist accounts are never promoted. */
  async inviteTeamMember(rawPhone: string, name: string, nameEn?: string) {
    const phone = normalizeJordanPhone(rawPhone);
    const existing = await this.prisma.user.findUnique({ where: { phone } });
    if (existing) {
      throw new ConflictException(
        existing.role === Role.ADMIN ? 'Already on the team' : 'That number belongs to a patient or therapist account',
      );
    }
    const clean = name.trim();
    const parts = clean.split(/\s+/).filter(Boolean);
    return this.prisma.user.create({
      data: {
        phone,
        name: clean,
        nameEn: nameEn?.trim() || null,
        role: Role.ADMIN,
        avatarInitials: (parts.length > 1 ? parts[0][0] + parts[parts.length - 1][0] : clean.slice(0, 2)).toUpperCase(),
      },
      select: { id: true, name: true, nameEn: true, phone: true, createdAt: true },
    });
  }

  /** Removes dashboard access: the account drops to a plain patient role and
   * its sessions are revoked. You can't remove yourself or the last admin. */
  async removeTeamMember(id: string, byUserId: string) {
    if (id === byUserId) throw new BadRequestException("You can't remove yourself");
    const admins = await this.prisma.user.count({ where: { role: Role.ADMIN } });
    const target = await this.prisma.user.findFirst({ where: { id, role: Role.ADMIN } });
    if (!target) throw new NotFoundException('Team member not found');
    if (admins <= 1) throw new BadRequestException('The dashboard needs at least one admin');
    await this.prisma.$transaction([
      this.prisma.user.update({ where: { id }, data: { role: Role.PATIENT } }),
      this.prisma.refreshToken.deleteMany({ where: { userId: id } }),
    ]);
    return { ok: true };
  }

  async getSettings() {
    const rows = await this.prisma.platformSetting.findMany();
    return Object.fromEntries(rows.map((r) => [r.key, r.value]));
  }

  async updateSettings(patch: Record<string, string>) {
    assertValidSettings(patch);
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
