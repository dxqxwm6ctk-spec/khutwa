import { Injectable } from '@nestjs/common';
import { BOOKING_DAYS, SLOT_TIMES } from '../appointments/slots';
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
} as const;

/** How close to the start a cancellation counts as late. */
export const LATE_CANCEL_WINDOW_HOURS = 3;

type SettingKey = keyof typeof DEFAULTS;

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

  /** The subset of platform settings the apps need before booking. */
  async publicConfig() {
    const [transportFee, allowFamilyBookings, lateCancelFee, requireHomePlan] = await Promise.all([
      this.number('travel_allowance_jod'),
      this.flag('allow_family_bookings'),
      this.number('late_cancel_fee_jod'),
      this.flag('require_home_plan'),
    ]);
    return {
      transportFee: Math.round(transportFee),
      allowFamilyBookings,
      lateCancelFee: Math.max(0, Math.round(lateCancelFee)),
      lateCancelWindowHours: LATE_CANCEL_WINDOW_HOURS,
      requireHomePlan,
      slotTimes: SLOT_TIMES,
      bookingDays: BOOKING_DAYS,
    };
  }
}
