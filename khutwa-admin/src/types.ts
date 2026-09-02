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

export interface Transaction {
  initials: Bi;
  name: Bi;
  meta: Bi;
  amount: number;
  onHold: boolean;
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

export interface TeamMember {
  initials: Bi;
  name: Bi;
  email: string;
  role: Bi;
  owner: boolean;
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
  key: 'cash' | 'auto' | 'plan' | 'family' | 'insurance';
  label: Bi;
  meta: Bi;
}
