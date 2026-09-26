import type {
  ApiAppointment,
  ApiAppointmentStatus,
  ApiFinance,
  ApiInsights,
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

const AR_DIGITS = '٠١٢٣٤٥٦٧٨٩';
/** Arabic-Indic digits for the Arabic half of generated copy. */
function ar(s: string): string {
  return s.replace(/[0-9]/g, (d) => AR_DIGITS[Number(d)]);
}

// ---------------------------------------------------------------------------
// Insights -> Kpi[] / alerts

const kpiLabels: Record<ApiInsights['kpis'][number]['key'], Bi> = {
  gmv: ['قيمة الجلسات المكتملة', 'Completed sessions value'],
  bookings: ['طلبات الحجز', 'Booking requests'],
  therapists: ['أخصائيون متاحون الآن', 'Therapists available now'],
  fillRate: ['نسبة تلبية الطلبات', 'Request fill rate'],
  newPatients: ['مرضى جدد', 'New patients'],
};

function kpiFoot(key: ApiInsights['kpis'][number]['key'], foot: number): Bi {
  switch (key) {
    case 'gmv':
    case 'bookings':
      return [ar(`${foot} جلسة مكتملة`), `${foot} completed sessions`];
    case 'therapists':
      return [ar(`من أصل ${foot} موثّقاً`), `of ${foot} verified`];
    case 'fillRate':
      return [ar(`${foot} طلباً بدون تلبية`), `${foot} requests went unfilled`];
    default:
      return ['', ''];
  }
}

/** The four headline cards; trend is vs. the previous period of equal length. */
export function mapInsightsToKpis(i: ApiInsights): Kpi[] {
  return i.kpis
    .filter((k) => k.key !== 'newPatients')
    .map((k) => ({
      label: kpiLabels[k.key],
      value: k.value,
      kind: k.kind,
      trendPct: k.trendPct,
      foot: kpiFoot(k.key, k.foot),
      spark: k.spark,
    }));
}

export interface InsightAlert {
  glyph: Bi;
  title: Bi;
  body: Bi;
  action: Bi;
  hot: boolean;
  /** Dashboard route where the admin can act on it. */
  to: string;
}

export function mapInsightsToAlerts(i: ApiInsights): InsightAlert[] {
  return i.alerts.map((a): InsightAlert => {
    switch (a.kind) {
      case 'unfilled':
        return {
          glyph: ['ط', '!'],
          title: [ar(`${a.count} طلبات بانتظار رد الأخصائي`), `${a.count} requests awaiting a therapist`],
          body: [ar(`أقدمها منذ ${a.oldestMinutes} دقيقة`), `Oldest waiting ${a.oldestMinutes} min`],
          action: ['عرض', 'View'],
          hot: a.hot,
          to: '/ops',
        };
      case 'licence':
        return {
          glyph: ['ر', 'L'],
          title: [ar(`${a.count} ترخيص منتهٍ`), `${a.count} expired licence${a.count > 1 ? 's' : ''}`],
          body: bi(a.names.join('، ')),
          action: ['راجع', 'Review'],
          hot: a.hot,
          to: '/verify',
        };
      case 'lowReviews':
        return {
          glyph: ['ت', '★'],
          title: [ar(`${a.count} تقييم منخفض`), `${a.count} low rating${a.count > 1 ? 's' : ''}`],
          body: ['تقييمات بنجمتين أو أقل في هذه الفترة', 'Two stars or fewer in this period'],
          action: ['راجع', 'Review'],
          hot: a.hot,
          to: '/quality',
        };
      case 'payouts':
        return {
          glyph: ['د', '$'],
          title: [ar(`${a.count} تحويلات معلّقة`), `${a.count} payouts pending`],
          body: [ar(`بقيمة ${a.amount} د.أ`), `Worth ${a.amount} JOD`],
          action: ['نفّذ', 'Run'],
          hot: a.hot,
          to: '/finance',
        };
      case 'verification':
        return {
          glyph: ['و', 'V'],
          title: [ar(`${a.count} طلبات توثيق`), `${a.count} verification request${a.count > 1 ? 's' : ''}`],
          body: ['أخصائيون بانتظار المراجعة', 'Therapists waiting for review'],
          action: ['راجع', 'Review'],
          hot: a.hot,
          to: '/verify',
        };
    }
  });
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
    settled: p.status === 'SETTLED',
  };
}

export function mapFinanceTotals(f: ApiFinance) {
  return f.totals;
}
