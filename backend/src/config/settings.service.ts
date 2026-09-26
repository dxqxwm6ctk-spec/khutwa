import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

// Keys written by the admin dashboard's Settings page (PlatformSetting is a
// flat key/value store). Defaults match what the dashboard shows before
// anything has been saved.
const DEFAULTS = {
  travel_allowance_jod: '3',
  allow_family_bookings: 'true',
} as const;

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

  /** The subset of platform settings the apps need before booking. */
  async publicConfig() {
    const [transportFee, allowFamilyBookings] = await Promise.all([
      this.number('travel_allowance_jod'),
      this.flag('allow_family_bookings'),
    ]);
    return { transportFee: Math.round(transportFee), allowFamilyBookings };
  }
}
