import type {
  ApiAppointment,
  ApiAppointmentStatus,
  ApiFinance,
  ApiOverview,
  ApiPayout,
  ApiVerificationQueueItem,
  Bi,
  BookingRecord,
  Kpi,
  OpsStatus,
  OpsTab,
  Transaction,
  VerificationQueueItem,
  VerifyStage,
} from '../types';

function initialsOf(name: string): string {
  const parts = name.trim().split(/\s+/).filter(Boolean);
  if (parts.length === 0) return '—';
  if (parts.length === 1) return parts[0].slice(0, 2);
  return `${parts[0][0]}${parts[1][0]}`;
}

function bi(s: string): Bi {
  return [s, s];
}

// ---------------------------------------------------------------------------
// Overview -> Kpi[]
// The backend's /admin/overview returns five plain aggregates with no
// historical series (no trend %, no sparkline history, no completed-session
// footnote breakdown) — those are cosmetic flourishes from the mock data that
// have no backing endpoint yet. Trend/sparkline are zeroed out rather than
// invented; footers report the real underlying counts we do have.
export function mapOverviewToKpis(o: ApiOverview): Kpi[] {
  const flat = [50, 50, 50, 50, 50, 50, 50, 50, 50, 50];
  return [
    {
      label: ['إجمالي المبيعات (هذا الشهر)', 'Gross bookings value (this month)'],
      value: o.gmvThisMonth,
      kind: 'money',
      trendPct: 0,
      foot: bi(`${o.doneThisMonth} completed sessions`),
      spark: flat,
    },
    {
      label: ['الحجوزات هذا الشهر', 'Appointments this month'],
      value: o.appointmentsThisMonth,
      kind: 'count',
      trendPct: 0,
      foot: bi(`${o.doneThisMonth} completed`),
      spark: flat,
    },
    {
      label: ['أخصائيون نشطون', 'Active therapists'],
      value: o.activeTherapists,
      kind: 'count',
      trendPct: 0,
      foot: bi('Currently available'),
      spark: flat,
    },
    {
      label: ['مرضى جدد هذا الشهر', 'New patients this month'],
      value: o.newPatientsThisMonth,
      kind: 'count',
      trendPct: 0,
      foot: bi('Signed up this month'),
      spark: flat,
    },
  ];
}

// ---------------------------------------------------------------------------
// Appointments -> BookingRecord[]

const appointmentStatusToOpsStatus: Record<ApiAppointmentStatus, OpsStatus> = {
  PENDING: 'unfilled',
  CONFIRMED: 'confirmed',
  EN_ROUTE: 'enRoute',
  ARRIVED: 'enRoute',
  IN_SESSION: 'live',
  DONE: 'done',
  CANCELLED: 'cancelled',
  DECLINED: 'unfilled',
};

const appointmentStatusToTab: Record<ApiAppointmentStatus, Exclude<OpsTab, 'all'>> = {
  PENDING: 'issue',
  CONFIRMED: 'upcoming',
  EN_ROUTE: 'live',
  ARRIVED: 'live',
  IN_SESSION: 'live',
  DONE: 'done',
  CANCELLED: 'issue',
  DECLINED: 'issue',
};

const paymentMethodToPay: Record<ApiAppointment['paymentMethod'], BookingRecord['pay']> = {
  CASH: 'cash',
  CARD: 'card',
  CLIQ: 'cliq',
  WALLET: 'card',
};

function formatWhen(iso: string): string {
  const d = new Date(iso);
  return d.toLocaleString('en-GB', { weekday: 'short', hour: 'numeric', minute: '2-digit', day: 'numeric', month: 'short' });
}

export function mapAppointmentToBooking(a: ApiAppointment): BookingRecord {
  const refNum = Number.parseInt(a.id.slice(-6), 36) || 0;
  return {
    ref: refNum,
    tab: appointmentStatusToTab[a.status],
    patientInitials: bi(initialsOf(a.patient.name)),
    patient: bi(a.patient.name),
    area: [a.therapist.areaAr, a.therapist.areaEn],
    therapist: bi(a.therapist.user.name),
    spec: [a.therapist.specialtyAr, a.therapist.specialtyEn],
    when: bi(formatWhen(a.scheduledAt)),
    pay: paymentMethodToPay[a.paymentMethod],
    amount: a.fee,
    status: appointmentStatusToOpsStatus[a.status],
  };
}

// ---------------------------------------------------------------------------
// Verification queue -> VerificationQueueItem[]

const apiStageToVerifyStage: Record<ApiVerificationQueueItem['verificationStage'], VerifyStage> = {
  NEW: 'new',
  REVIEW: 'review',
  DOCS_MISSING: 'docsMissing',
  APPROVED: 'new', // not shown in the queue (backend filters these out), fallback only
  REJECTED: 'new',
};

function formatApplied(iso: string): string {
  const days = Math.floor((Date.now() - new Date(iso).getTime()) / 86_400_000);
  if (days <= 0) return 'Applied today';
  if (days === 1) return 'Applied yesterday';
  return `Applied ${days} days ago`;
}

export function mapVerificationItem(v: ApiVerificationQueueItem): VerificationQueueItem {
  // The backend has no per-document checklist (no AllieHealth-cert /
  // national-ID / experience-letter / criminal-record rows) — verification
  // is tracked only as a single `verificationStage` enum. `docsComplete` is
  // approximated from whether a licence number has been recorded (a real
  // signal we do have) since there's no genuine 0-4 count to read.
  const docsComplete = v.licenseNumber ? 4 : 1;
  return {
    initials: bi(initialsOf(v.user.name)),
    name: bi(v.user.name),
    spec: [v.specialtyAr, v.specialtyEn],
    stage: apiStageToVerifyStage[v.verificationStage],
    applied: bi(formatApplied(v.user.createdAt)),
    docs: bi(`${docsComplete} of 4 docs`),
    area: [v.areaAr, v.areaEn],
    licence: bi(v.licenseNumber ?? '—'),
    experience: bi(`${v.experienceYears} years`),
    requestedRate: v.price,
    docsComplete,
  };
}

// ---------------------------------------------------------------------------
// Finance -> Transaction[] (payout list)

export function mapPayoutToTransaction(p: ApiPayout): Transaction {
  return {
    initials: bi(initialsOf(p.therapist.user.name)),
    name: bi(p.therapist.user.name),
    meta: bi(p.status === 'SETTLED' ? `Settled ${p.settledAt ? new Date(p.settledAt).toLocaleDateString() : ''}` : 'Pending'),
    amount: p.amount,
    onHold: false,
  };
}

export function mapFinanceTotals(f: ApiFinance) {
  return f.totals;
}
