import { BadRequestException, Injectable } from '@nestjs/common';
import { SLOT_TIMES } from '../appointments/slots';
import { PrismaService } from '../prisma/prisma.service';

// Keys written by the admin dashboard's Settings page (PlatformSetting is a
// flat key/value store). Defaults match what the dashboard shows before
// anything has been saved.
const DEFAULTS = {
  travel_allowance_jod: '3',
  allow_family_bookings: 'true',
  // Platform commission, % of the session fee (transport excluded).
  commission_home_pct: '22',
  commission_online_pct: '15',
  // Charged when a patient cancels a confirmed visit this close to its start.
  late_cancel_fee_jod: '5',
  // A visit can't be closed without at least one home-plan exercise.
  require_home_plan: 'true',
  // Re-route requests the therapist declines or lets expire.
  auto_assign_requests: 'false',
  // The number patients and therapists reach for help (WhatsApp).
  support_whatsapp: '962770600234',
  // Copy booking notifications to WhatsApp (needs the OpenWA gateway).
  whatsapp_notifications: 'true',
  // How many days ahead patients can book.
  booking_window_days: '7',
  // Days a therapist has to pay a session's commission before it is overdue.
  commission_due_days: '14',
} as const;

/** How close to the start a cancellation counts as late. */
export const LATE_CANCEL_WINDOW_HOURS = 3;

type SettingKey = keyof typeof DEFAULTS;

/** Refuses unknown keys and values of the wrong shape: an amount or a
 * percentage must be a number, a switch true or false. */
export function assertValidSettings(patch: unknown): asserts patch is Partial<Record<SettingKey, string>> {
  if (!patch || typeof patch !== 'object' || Array.isArray(patch)) throw new BadRequestException('Invalid settings');
  for (const [key, value] of Object.entries(patch)) {
    if (!Object.keys(DEFAULTS).includes(key)) throw new BadRequestException(`Unknown setting: ${key.slice(0, 40)}`);
    const fallback = DEFAULTS[key as SettingKey];
    const ok =
      typeof value === 'string' &&
      (fallback === 'true' || fallback === 'false'
        ? value === 'true' || value === 'false'
        : key === 'support_whatsapp'
          ? /^[+\d\s-]{8,20}$/.test(value)
          : /^\d{1,4}(\.\d{1,2})?$/.test(value) && (!key.endsWith('_pct') || Number(value) <= 100));
    if (!ok) throw new BadRequestException(`Invalid value for ${key}`);
  }
}

@Injectable()
export class SettingsService {
  constructor(private prisma: PrismaService) {}

  private async raw(key: SettingKey): Promise<string> {
    const row = await this.prisma.platformSetting.findUnique({ where: { key } });
    return row?.value ?? DEFAULTS[key];
  }

  async number(key: SettingKey): Promise<number> {
    const n = Number(await this.raw(key));
    return Number.isFinite(n) ? n : Number(DEFAULTS[key]);
  }

  async flag(key: SettingKey): Promise<boolean> {
    return (await this.raw(key)) !== 'false';
  }

  /** Arabic area names of switched-off service zones (therapists there are
   * hidden and can't be booked). */
  async inactiveAreas(): Promise<string[]> {
    const zones = await this.prisma.serviceZone.findMany({ where: { active: false }, select: { nameAr: true } });
    return zones.map((z) => z.nameAr);
  }

  /** Current commission % for a session mode, clamped to 0–100. */
  async commissionPct(mode: 'HOME' | 'ONLINE'): Promise<number> {
    const n = await this.number(mode === 'ONLINE' ? 'commission_online_pct' : 'commission_home_pct');
    return Math.min(100, Math.max(0, Math.round(n)));
  }

  /** Days ahead patients can book, 1–60. */
  async bookingDays(): Promise<number> {
    return Math.min(60, Math.max(1, Math.round(await this.number('booking_window_days'))));
  }

  /** Days after a session its commission falls due, 1–90. */
  async commissionDueDays(): Promise<number> {
    return Math.min(90, Math.max(1, Math.round(await this.number('commission_due_days'))));
  }

  /** The subset of platform settings the apps need before booking. */
  async publicConfig() {
    const [transportFee, allowFamilyBookings, lateCancelFee, requireHomePlan, bookingDays, commissionDueDays] = await Promise.all([
      this.number('travel_allowance_jod'),
      this.flag('allow_family_bookings'),
      this.number('late_cancel_fee_jod'),
      this.flag('require_home_plan'),
      this.bookingDays(),
      this.commissionDueDays(),
    ]);
    return {
      transportFee: Math.round(transportFee),
      allowFamilyBookings,
      lateCancelFee: Math.max(0, Math.round(lateCancelFee)),
      lateCancelWindowHours: LATE_CANCEL_WINDOW_HOURS,
      requireHomePlan,
      slotTimes: SLOT_TIMES,
      bookingDays,
      commissionDueDays,
      // Digits only, international format (e.g. 962770600234), for wa.me links.
      supportWhatsapp: (await this.raw('support_whatsapp')).replace(/\D/g, ''),
    };
  }
}
