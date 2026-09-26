/** A bilingual string: [Arabic, English] */
export type Bi = [string, string];

export type PageKey = 'overview' | 'ops' | 'verify' | 'finance' | 'quality' | 'settings';
export type Lang = 'ar' | 'en';

export interface KpiSpark {
  h: number; // percentage height
  last: boolean;
}

export interface Kpi {
  label: Bi;
  value: number; // in thousands (JOD) or plain
  kind: 'kmoney' | 'money' | 'pct' | 'count';
  trendPct: number; // signed
  foot: Bi;
  spark: number[];
}

export interface ChartPoint {
  done: number;
  cancelled: number;
  label: Bi;
}

export interface District {
  name: Bi;
  pct: number;
}

export interface AlertItem {
  glyph: Bi;
  title: Bi;
  body: Bi;
  action: Bi;
  hot: boolean;
  toastMsg: Bi;
}

export interface Leader {
  initials: Bi;
  name: Bi;
  sessions: number;
  rating: number;
  gmv: number;
}

export type OpsTab = 'all' | 'live' | 'upcoming' | 'done' | 'issue';
export type PayMethod = 'cash' | 'card' | 'cliq';
export type OpsStatus =
  | 'live'
  | 'enRoute'
  | 'confirmed'
  | 'done'
  | 'cancelled'
  | 'unfilled'
  | 'disputed';

export interface BookingRecord {
  ref: number;
  tab: Exclude<OpsTab, 'all'>;
  patientInitials: Bi;
  patient: Bi;
  area: Bi;
  therapist: Bi;
  spec: Bi;
  when: Bi;
  pay: PayMethod;
  amount: number;
  status: OpsStatus;
}

export type VerifyStage = 'new' | 'review' | 'docsMissing';

export interface VerificationQueueItem {
  initials: Bi;
  name: Bi;
  spec: Bi;
  stage: VerifyStage;
  applied: Bi;
  docs: Bi;
  area: Bi;
  licence: Bi;
  experience: Bi;
  requestedRate: number;
  docsComplete: number; // 0-4, how many of the 4 checklist items are pre-checked
}

export type Severity = 'high' | 'med' | 'low';

export interface Complaint {
  title: Bi;
  meta: Bi;
  body: Bi;
  severity: Severity;
}

export interface QualityKpi {
  label: Bi;
  value: Bi;
  meta: Bi;
  colorful: boolean; // teal/orange highlight vs ink
}

export interface RatingBucket {
  stars: number;
  count: number;
  pct: number;
}

export interface PriceSetting {
  key: 'home' | 'online' | 'travel' | 'cancel';
  label: Bi;
  meta: Bi;
  value: number;
  kind: 'pct' | 'money';
  min: number;
  max: number;
  step: number;
}

export interface ToggleSetting {
  key: 'auto' | 'plan' | 'family';
  label: Bi;
  meta: Bi;
}

// ---------------------------------------------------------------------------
// Real API shapes (src/lib/api.ts, src/lib/authApi.ts) and the mapper
// functions in src/lib/mappers.ts that adapt them into the Bi-tuple UI types
// above. The backend has no Arabic/English split for operational data like
// person names or enum statuses — those are single flat strings. Mappers use
// the same string for both halves of a Bi tuple in that case, and the real
// per-language fields (nameAr/nameEn, conditionAr/conditionEn, etc.) where
// the schema actually has them.

export type ApiRole = 'PATIENT' | 'THERAPIST' | 'ADMIN';

export interface AdminUser {
  id: string;
  phone: string;
  name: string;
  role: ApiRole;
  avatarInitials: string | null;
  createdAt: string;
}

export interface ApiOverview {
  appointmentsThisMonth: number;
  doneThisMonth: number;
  gmvThisMonth: number;
  activeTherapists: number;
  newPatientsThisMonth: number;
}

export type ApiAppointmentStatus =
  | 'PENDING'
  | 'CONFIRMED'
  | 'EN_ROUTE'
  | 'ARRIVED'
  | 'IN_SESSION'
  | 'DONE'
  | 'CANCELLED'
  | 'DECLINED';

export type ApiPaymentMethod = 'CASH' | 'CARD' | 'CLIQ' | 'WALLET';

export interface ApiTherapistProfile {
  userId: string;
  category: string;
  specialtyAr: string;
  specialtyEn: string;
  areaAr: string;
  areaEn: string;
  price: number;
  experienceYears: number;
  licenseNumber: string | null;
  verificationStage: 'NEW' | 'REVIEW' | 'DOCS_MISSING' | 'APPROVED' | 'REJECTED';
  rating: number;
  ratingCount: number;
  sessionsCount: number;
  user: { id: string; name: string; phone: string; createdAt?: string };
}

export interface ApiAppointment {
  id: string;
  scheduledAt: string;
  status: ApiAppointmentStatus;
  fee: number;
  paymentMethod: ApiPaymentMethod;
  conditionAr: string;
  conditionEn: string;
  patient: { id: string; name: string; phone: string };
  therapist: ApiTherapistProfile;
}

export interface ApiVerificationQueueItem {
  userId: string;
  category: string;
  specialtyAr: string;
  specialtyEn: string;
  areaAr: string;
  areaEn: string;
  price: number;
  experienceYears: number;
  licenseNumber: string | null;
  verificationStage: 'NEW' | 'REVIEW' | 'DOCS_MISSING' | 'APPROVED' | 'REJECTED';
  user: { id: string; name: string; phone: string; createdAt: string };
}

/** GET /api/admin/finance — the commission ledger. */
export interface ApiFinance {
  therapists: {
    therapistId: string;
    name: string;
    phone: string;
    owed: number;
    owedCount: number;
    received: number;
  }[];
  recent: {
    id: string;
    amount: number;
    pct: number;
    baseAmount: number;
    /** Late-cancellation fees collected on this visit, included in amount. */
    lateFees: number;
    status: 'PENDING' | 'SETTLED';
    createdAt: string;
    settledAt: string | null;
    therapist: { userId: string; user: { name: string } };
    appointment: { scheduledAt: string; patient: { name: string } };
  }[];
  totals: { owedAmount: number; owedCount: number; receivedAmount: number; receivedCount: number };
}

export type ApiSettings = Record<string, string>;

// ---------------------------------------------------------------------------
// GET /api/admin/insights?range=week|month|quarter

export type ApiKpiKey = 'gmv' | 'bookings' | 'therapists' | 'fillRate' | 'newPatients';

export interface ApiInsights {
  range: 'week' | 'month' | 'quarter';
  from: string;
  to: string;
  kpis: {
    key: ApiKpiKey;
    value: number;
    kind: 'money' | 'count' | 'pct';
    trendPct: number;
    /** gmv/bookings: completed sessions; therapists: approved total;
     *  fillRate: requests nobody took. */
    foot: number;
    spark: number[];
  }[];
  chart: { start: string; done: number; lost: number; doneH: number; lostH: number }[];
  areas: { name: Bi; requests: number; fillPct: number }[];
  alerts: (
    | { kind: 'unfilled'; hot: boolean; count: number; oldestMinutes: number }
    | { kind: 'licence'; hot: boolean; count: number; names: string[] }
    | { kind: 'lowReviews'; hot: boolean; count: number }
    | { kind: 'commissions'; hot: boolean; count: number; amount: number }
    | { kind: 'verification'; hot: boolean; count: number }
  )[];
  leaders: { name: string; initials: string; rating: number; sessions: number; gmv: number }[];
  paySplit: { method: 'cash' | 'card' | 'cliq' | 'wallet'; count: number; pct: number }[];
  takeRate: { homePct: number; onlinePct: number; revenue: number; effectivePct: number };
  quality: {
    avgRating: number;
    avgRatingPrev: number;
    reviewCount: number;
    onTimePct: number;
    arrivedCount: number;
    cancelPct: number;
    repeatPct: number;
    ratingDist: { stars: number; count: number; pct: number }[];
    lowReviews: {
      stars: number;
      textAr: string;
      textEn: string;
      createdAt: string;
      therapist: string;
      patient: string;
      appointmentId: string;
    }[];
  };
}

export interface ApiZone {
  id: string;
  nameAr: string;
  nameEn: string;
  active: boolean;
  sortOrder: number;
}

export interface ApiTeamMember {
  id: string;
  name: string;
  phone: string;
  createdAt: string;
}
