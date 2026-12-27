import { BadRequestException } from '@nestjs/common';

// Months are reported in Amman time: UTC+3 all year since Jordan dropped DST
// in 2022.
const AMMAN_OFFSET = '+03:00';
const AMMAN_OFFSET_MS = 3 * 60 * 60 * 1000;

/** The current month in Amman as "YYYY-MM". */
export function currentMonth(now = new Date()): string {
  const amman = new Date(now.getTime() + AMMAN_OFFSET_MS);
  return `${amman.getUTCFullYear()}-${String(amman.getUTCMonth() + 1).padStart(2, '0')}`;
}

/** Today's date in Amman as "YYYY-MM-DD". */
export function currentDay(now = new Date()): string {
  return new Date(now.getTime() + AMMAN_OFFSET_MS).toISOString().slice(0, 10);
}

/** Start (inclusive) and end (exclusive) of a "YYYY-MM" month in Amman. */
export function monthRange(month: string): { from: Date; to: Date } {
  if (!/^\d{4}-(0[1-9]|1[0-2])$/.test(month)) throw new BadRequestException('month must look like 2026-09');
  const [y, m] = month.split('-').map(Number);
  const next = m === 12 ? `${y + 1}-01` : `${y}-${String(m + 1).padStart(2, '0')}`;
  return { from: new Date(`${month}-01T00:00:00${AMMAN_OFFSET}`), to: new Date(`${next}-01T00:00:00${AMMAN_OFFSET}`) };
}
