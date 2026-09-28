// Formatting shared by the dashboard pages. Mirrors khutwa_physio's
// lib/core/format.dart so both surfaces print dates and references alike.

const monthsAr = [
  'كانون الثاني', 'شباط', 'آذار', 'نيسان', 'أيار', 'حزيران',
  'تموز', 'آب', 'أيلول', 'تشرين الأول', 'تشرين الثاني', 'كانون الأول',
];
const monthsEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

const toDate = (d: Date | string) => (typeof d === 'string' ? new Date(d) : d);

/** `31,420` — Western digits with thousands separators. */
export const int = (n: number) => Math.round(n).toLocaleString('en-US');

/** `23.00` */
export const amount = (n: number) => n.toFixed(2);

/** `د.أ` / `JOD` */
export const currency = (ar: boolean) => (ar ? 'د.أ' : 'JOD');

/** `14 أيلول` / `14 Sep` */
export function dayMonth(d: Date | string, ar: boolean): string {
  const x = toDate(d);
  return `${x.getDate()} ${(ar ? monthsAr : monthsEn)[x.getMonth()]}`;
}

const monthsEnFull = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

/** `أيلول 2026` / `September 2026` for a "YYYY-MM" key. */
export function monthYear(key: string, ar: boolean): string {
  const [y, m] = key.split('-').map(Number);
  return `${(ar ? monthsAr : monthsEnFull)[m - 1]} ${y}`;
}

/** "YYYY-MM" keys for this month and the [n] - 1 before it, newest first. */
export function recentMonths(n: number, now = new Date()): string[] {
  return Array.from({ length: n }, (_, i) => {
    const d = new Date(now.getFullYear(), now.getMonth() - i, 1);
    return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
  });
}

/** `4:00 م` / `4:00 PM` */
export function clockTime(d: Date | string, ar: boolean): string {
  const x = toDate(d);
  const h = x.getHours() % 12 === 0 ? 12 : x.getHours() % 12;
  const suffix = x.getHours() < 12 ? (ar ? 'ص' : 'AM') : ar ? 'م' : 'PM';
  return `${h}:${String(x.getMinutes()).padStart(2, '0')} ${suffix}`;
}

/** Whole days between the start of [d]'s day and today's (negative = past). */
export function dayOffset(d: Date | string, now = new Date()): number {
  const x = toDate(d);
  const a = new Date(x.getFullYear(), x.getMonth(), x.getDate()).getTime();
  const b = new Date(now.getFullYear(), now.getMonth(), now.getDate()).getTime();
  return Math.round((a - b) / 86_400_000);
}

/** `اليوم` / `أمس` / `غداً` / `14 أيلول` */
export function relativeDay(d: Date | string, ar: boolean): string {
  switch (dayOffset(d)) {
    case 0:
      return ar ? 'اليوم' : 'Today';
    case -1:
      return ar ? 'أمس' : 'Yesterday';
    case 1:
      return ar ? 'غداً' : 'Tomorrow';
    default:
      return dayMonth(d, ar);
  }
}

/** `اليوم 5:00 م` */
export const dayTime = (d: Date | string, ar: boolean) => `${relativeDay(d, ar)} ${clockTime(d, ar)}`;

/** `منذ 3 أيام` / `3 days ago`, for application and review ages. */
export function ago(d: Date | string, ar: boolean): string {
  const days = -dayOffset(d);
  if (days <= 0) return ar ? 'اليوم' : 'Today';
  if (days === 1) return ar ? 'أمس' : 'Yesterday';
  if (days === 2) return ar ? 'منذ يومين' : '2 days ago';
  if (days < 7) return ar ? `منذ ${days} أيام` : `${days} days ago`;
  if (days < 14) return ar ? 'منذ أسبوع' : 'A week ago';
  return ar ? `منذ ${days} يوماً` : `${days} days ago`;
}

/** A booking's short reference, e.g. `KH-8F2K1Q`, from its id. */
export const bookingRef = (id: string) => (id ? `KH-${id.slice(-6).toUpperCase()}` : '—');

const titles = new Set(['د.', 'د', 'دكتور', 'دكتورة', 'Dr.', 'Dr', 'dr.', 'dr']);

/** Two-letter initials ("رامي العبادي" → "رع"), ignoring a title and "ال". */
export function initialsOf(name: string): string {
  const parts = name.trim().split(/\s+/).filter(Boolean);
  while (parts.length > 1 && titles.has(parts[0])) parts.shift();
  if (parts.length === 0) return '?';
  const first = (w: string) => (w.length > 2 && w.startsWith('ال') ? w.slice(2, 3) : w.slice(0, 1));
  return parts.length === 1 ? first(parts[0]) : first(parts[0]) + first(parts[parts.length - 1]);
}

/** Local `07XXXXXXXX` form of a stored `+9627XXXXXXXX` number. */
/** Google sign-in accounts have no phone until they verify one — shown as "—". */
export const localPhone = (p: string | null) => (!p ? '—' : p.startsWith('+962') ? `0${p.slice(4)}` : p);
