/** A bilingual string: [Arabic, English] */
export type Bi = [string, string];

export type Lang = 'ar' | 'en';

// ---------------------------------------------------------------------------
// API shapes (src/lib/adminApi.ts, src/lib/authApi.ts). Person names are
// single strings; catalogue fields come in Ar/En pairs.

export type ApiRole = 'PATIENT' | 'THERAPIST' | 'ADMIN';

export interface AdminUser {
  id: string;
  phone: string;
  name: string;
  nameEn?: string | null;
  role: ApiRole;
  avatarInitials: string | null;
  createdAt: string;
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
  createdAt: string;
  status: ApiAppointmentStatus;
  mode: 'HOME' | 'ONLINE';
  fee: number;
  transportFee: number;
  promoDiscount: number;
  paymentMethod: ApiPaymentMethod;
  conditionAr: string;
  conditionEn: string;
  patient: { id: string; name: string; phone: string };
  therapist: ApiTherapistProfile;
}

export interface ApiVerificationQueueItem {
  userId: string;
  /** The main category; [categories] has every one offered, it first. */
  category: string;
  categories: string[];
  /** A physiotherapy student: no licence, checked on an enrolment letter. */
  isStudent: boolean;
  university: string | null;
  /** Practises under a checked Ministry of Health licence (not a student,
   * not dry cupping only); patients are warned about the rest. */
  mohLicensed: boolean;
  /** Papers this application needs (depends on the above). */
  requiredDocuments: ApiTherapistDocument['kind'][];
  specialtyAr: string;
  specialtyEn: string;
  areaAr: string;
  areaEn: string;
  price: number;
  experienceYears: number;
  licenseNumber: string | null;
  licenseValidUntil: string | null;
  gender: 'MALE' | 'FEMALE';
  bioAr: string;
  verificationStage: 'NEW' | 'REVIEW' | 'DOCS_MISSING' | 'APPROVED' | 'REJECTED';
  /** When the therapist sent (or last re-sent) the application. */
  submittedAt: string;
  /** The last decision and the reason the therapist was shown. */
  reviewedAt: string | null;
  reviewNote: string | null;
  user: { id: string; name: string; phone: string; createdAt: string };
  /** Papers the therapist uploaded (metadata only). */
  documents: ApiTherapistDocument[];
}

export interface ApiTherapistDocument {
  id: string;
  kind: 'LICENSE' | 'CERTIFICATE' | 'STUDENT_ID' | 'ID' | 'DEGREE' | 'CLEARANCE' | 'OTHER';
  name: string;
  mimeType: string;
  sizeBytes: number;
  createdAt: string;
}

/** WAIVED: an admin let the therapist off it (see note). */
export type CommissionStatus = 'PENDING' | 'SETTLED' | 'WAIVED';

/** GET /api/admin/therapists/:id — one therapist to manage. */
export interface ApiTherapistDetail {
  userId: string;
  category: string;
  specialtyAr: string;
  specialtyEn: string;
  areaAr: string;
  areaEn: string;
  price: number;
  rating: number;
  ratingCount: number;
  sessionsCount: number;
  isAvailable: boolean;
  verificationStage: 'NEW' | 'REVIEW' | 'DOCS_MISSING' | 'APPROVED' | 'REJECTED';
  suspendedAt: string | null;
  suspendReason: string | null;
  /** Null: the platform-wide rates in [rates] apply. */
  commissionPctOverride: number | null;
  photoUpdatedAt: string | null;
  user: { name: string; nameEn: string | null; phone: string | null; email: string | null; createdAt: string; bannedAt: string | null; deletedAt: string | null };
  /** Bookings not yet finished (pending through in session). */
  activeBookings: number;
  rates: { home: number; online: number };
  balance: { owed: number; owedCount: number; overdue: number; nextDueAt: string | null; received: number; waived: number; dueDays: number };
  ledger: {
    id: string;
    amount: number;
    pct: number;
    baseAmount: number;
    lateFees: number;
    status: CommissionStatus;
    note: string | null;
    createdAt: string;
    settledAt: string | null;
    appointment: { scheduledAt: string; mode: 'HOME' | 'ONLINE'; patient: { name: string } };
  }[];
}

/** GET /api/admin/finance — the commission ledger. */
export interface ApiFinance {
  therapists: {
    therapistId: string;
    name: string;
    phone: string;
    owed: number;
    owedCount: number;
    /** When the oldest unpaid commission was recorded. */
    oldestOwedAt: string | null;
    /** When the oldest unpaid commission falls due. */
    nextDueAt: string | null;
    /** Unpaid commission past its due date. */
    overdue: number;
    overdueCount: number;
    received: number;
  }[];
  recent: {
    id: string;
    amount: number;
    pct: number;
    baseAmount: number;
    /** Late-cancellation fees collected on this visit, included in amount. */
    lateFees: number;
    status: CommissionStatus;
    note: string | null;
    createdAt: string;
    settledAt: string | null;
    therapist: { userId: string; user: { name: string } };
    appointment: { scheduledAt: string; patient: { name: string } };
  }[];
  totals: { owedAmount: number; owedCount: number; receivedAmount: number; receivedCount: number; overdueAmount: number; overdueCount: number };
  /** Days after a session its commission falls due (a setting). */
  dueDays: number;
  /** Present when a month was asked for. */
  period: { month: string; sessions: number; collected: number; commission: number; received: number } | null;
}

export type ApiSettings = Record<string, string>;

// ---------------------------------------------------------------------------
// GET /api/admin/insights?range=week|month|quarter

export type ApiKpiKey = 'gmv' | 'bookings' | 'done' | 'commission' | 'therapists' | 'fillRate' | 'newPatients';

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
  leaders: { name: string; initials: string; rating: number; sessions: number; gmv: number; onTimePct: number | null }[];
  paySplit: { method: 'cash' | 'card' | 'cliq' | 'wallet'; count: number; pct: number }[];
  takeRate: { homePct: number; onlinePct: number; revenue: number; effectivePct: number };
  quality: {
    avgRating: number;
    avgRatingPrev: number;
    reviewCount: number;
    onTimePct: number;
    onTimePctPrev: number | null;
    arrivedCount: number;
    cancelPct: number;
    cancelPctPrev: number | null;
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

/** GET /api/admin/whatsapp — the OpenWA gateway. */
export interface ApiWhatsappStatus {
  configured: boolean;
  enabled: boolean;
  session: { status: string; phone: string | null } | null;
  sentLastDay: number;
  failedLastDay: number;
}

export interface ApiZone {
  id: string;
  nameAr: string;
  nameEn: string;
  active: boolean;
  sortOrder: number;
  /** Approved therapists based in this district. */
  therapistCount: number;
}

export interface ApiTeamMember {
  id: string;
  name: string;
  nameEn: string | null;
  phone: string;
  createdAt: string;
}

export type ApiUserRole = 'PATIENT' | 'THERAPIST' | 'ADMIN';

export interface ApiUser {
  id: string;
  name: string;
  nameEn: string | null;
  phone: string | null;
  role: ApiUserRole;
  createdAt: string;
  bannedAt: string | null;
  banReason: string | null;
  deletedAt: string | null;
  therapistProfile: {
    verificationStage: 'NEW' | 'REVIEW' | 'DOCS_MISSING' | 'APPROVED' | 'REJECTED';
    isAvailable: boolean;
    suspendedAt: string | null;
    rating: number;
    sessionsCount: number;
  } | null;
  _count: { patientAppointments: number };
}

export interface ApiUsersPage {
  total: number;
  users: ApiUser[];
}

export type AdminNotificationKind = 'NEW_USER' | 'VERIFICATION_PENDING' | 'SUPPORT_MESSAGE' | 'PHOTO_PENDING';

export interface ApiAdminNotification {
  id: string;
  kind: AdminNotificationKind;
  titleAr: string;
  titleEn: string;
  bodyAr: string;
  bodyEn: string;
  link: string | null;
  isRead: boolean;
  createdAt: string;
}

export type SupportThreadStatus = 'PENDING' | 'ACTIVE' | 'CLOSED';

export interface ApiSupportMessage {
  id: string;
  threadId?: string;
  senderId: string;
  fromAdmin: boolean;
  text: string;
  createdAt: string;
  readAt: string | null;
  sender: { id: string; name: string; avatarInitials: string | null };
}

export interface ApiSupportThread {
  id: string;
  userId: string;
  status: SupportThreadStatus;
  createdAt: string;
  acceptedAt: string | null;
  closedAt: string | null;
  user: { id: string; name: string; nameEn: string | null; phone: string; role: ApiUserRole };
  messages: ApiSupportMessage[];
  _count?: { messages: number };
}

export interface ApiPendingPhoto {
  therapistId: string;
  pendingAt: string;
  therapist: {
    verificationStage: 'NEW' | 'REVIEW' | 'DOCS_MISSING' | 'APPROVED' | 'REJECTED';
    /** When the currently published photo was approved; null when there is none. */
    photoUpdatedAt: string | null;
    specialtyAr: string;
    specialtyEn: string;
    user: { name: string; nameEn: string | null; phone: string | null };
  };
}
