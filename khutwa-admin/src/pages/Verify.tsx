import { useState } from 'react';
import { IconAlertTriangle, IconCheck, IconFileAlert, IconFileTypePdf, IconLock, IconPhoto, IconRosetteDiscountCheck } from '@tabler/icons-react';
import { useLang } from '../i18n/LangContext';
import { useToast } from '../components/ToastContext';
import { useApi } from '../lib/useApi';
import { documentLink, fetchSettings, fetchVerificationQueue, updateSettings, updateVerificationStage, type VerificationStage } from '../lib/adminApi';
import { ago, currency, dayMonth, initialsOf, localPhone } from '../lib/format';
import { checkedItems, checklistKey } from '../lib/followUps';
import { Avatar, Button, Card, Dialog, EmptyState, ErrorBanner, Skeleton } from '../components/ui';
import type { ApiSettings, ApiTherapistDocument, ApiVerificationQueueItem } from '../types';

type Stage = 'NEW' | 'REVIEW' | 'DOCS_MISSING';

const stageMeta: Record<Stage, { label: [string, string]; color: string; filter: [string, string] }> = {
  NEW: { label: ['جديد', 'New'], color: 'text-warning', filter: ['جديد', 'New'] },
  REVIEW: { label: ['قيد المراجعة', 'In review'], color: 'text-info', filter: ['مراجعة', 'Review'] },
  DOCS_MISSING: { label: ['مستندات ناقصة', 'Documents missing'], color: 'text-error', filter: ['ناقصة', 'Missing'] },
};

/** Dry cupping practitioners have no Ministry of Health licence (see the
 * backend's ApplicationService): they're checked on a training certificate
 * instead, and must confirm they do dry cupping only. */
const CUPPING = 'cupping';

/** What a reviewer confirms before a therapist goes live. */
const physioChecklist: [string, string][] = [
  ['الترخيص ساري المفعول', 'Licence is valid'],
  ['الهوية مطابقة للاسم', 'ID matches the name'],
  ['الشهادات الأكاديمية', 'Academic certificates'],
  ['عدم المحكومية', 'Criminal-record clearance'],
  ['مقابلة هاتفية', 'Phone interview'],
  ['الحساب البنكي', 'Bank account'],
];

const cuppingChecklist: [string, string][] = [
  ['شهادة دورة الحجامة حقيقية وموثوقة', 'Cupping course certificate is genuine'],
  ['الهوية مطابقة للاسم', 'ID matches the name'],
  ['عدم المحكومية', 'Criminal-record clearance'],
  ['مقابلة هاتفية: حجامة جافة فقط، بدون تشريط أو سحب دم', 'Phone interview: dry cupping only, no cuts or drawing blood'],
  ['الحساب البنكي', 'Bank account'],
];

const studentChecklist: [string, string][] = [
  ['إثبات تسجيل جامعي ساري (طالب علاج طبيعي)', 'Current enrolment letter (physiotherapy student)'],
  ['الهوية مطابقة للاسم', 'ID matches the name'],
  ['عدم المحكومية', 'Criminal-record clearance'],
  ['مقابلة هاتفية: يعرف حدود ما يقدّمه كطالب', 'Phone interview: understands the limits of practising as a student'],
  ['الحساب البنكي', 'Bank account'],
];

/** Category names, as the backend's THERAPIST_CATEGORIES. */
const categoryNames: Record<string, [string, string]> = {
  back: ['عظام ومفاصل', 'Bones & joints'],
  neuro: ['أعصاب', 'Neuro'],
  sports: ['رياضي', 'Sports'],
  peds: ['أطفال', 'Children'],
  postop: ['بعد الجراحة', 'Post-surgery'],
  [CUPPING]: ['حجامة جافة', 'Dry cupping'],
};

const offered = (a: ApiVerificationQueueItem) => (a.categories?.length ? a.categories : [a.category]);

/** The reviewer's checklist for what this person practises: licensed
 * therapist, student, or dry cupping only — plus the cupping checks for
 * anyone who also offers cupping. */
function checklistFor(a: ApiVerificationQueueItem | null): [string, string][] {
  if (!a) return physioChecklist;
  const cupping = offered(a).includes(CUPPING);
  if (!a.isStudent && !a.mohLicensed) return cuppingChecklist;
  const base = a.isStudent ? studentChecklist : physioChecklist;
  return cupping ? [...base.slice(0, -1), cuppingChecklist[0], cuppingChecklist[3], base[base.length - 1]] : base;
}

const stageOf = (a: ApiVerificationQueueItem) => a.verificationStage as Stage;

type Decision = 'APPROVED' | 'DOCS_MISSING' | 'REJECTED';

/** One-tap reasons for the decision dialog; the reviewer can edit them. */
const quickReasons: Record<'DOCS_MISSING' | 'REJECTED', [string, string][]> = {
  DOCS_MISSING: [
    ['صورة الرخصة غير واضحة، يرجى رفع صورة أوضح.', 'The licence photo is unclear; please upload a clearer one.'],
    ['الرخصة منتهية، يرجى رفع الرخصة المجددة.', 'The licence has expired; please upload the renewed one.'],
    ['شهادة عدم المحكومية غير مرفقة أو قديمة.', 'The criminal-record clearance is missing or out of date.'],
    ['الاسم في الهوية لا يطابق الاسم في الطلب.', 'The name on the ID does not match the application.'],
  ],
  REJECTED: [
    ['الترخيص غير صالح لمزاولة المهنة في الأردن.', 'The licence is not valid for practice in Jordan.'],
    ['المعلومات لا تطابق المستندات المرفقة.', 'The details do not match the documents.'],
    ['التخصص خارج نطاق خدمات خطوة حالياً.', "The specialty is outside Khutwa's services for now."],
  ],
};

/**
 * D · Therapist verification: application list with status filters, and a
 * detail pane whose "Approve & activate" unlocks only once every checklist
 * item is ticked. Ticks are shared team state (see lib/followUps).
 */
export function Verify() {
  const { pick, isAr } = useLang();
  const { showToast } = useToast();
  const { data: queue, loading, error, reload } = useApi(fetchVerificationQueue);
  const { data: settings } = useApi(fetchSettings);
  // Ticks made here, shown at once on top of what the server returned.
  const [edits, setEdits] = useState<ApiSettings>({});
  const checks: ApiSettings = { ...settings, ...edits };
  const [filter, setFilter] = useState<Stage | null>(null);
  const [selId, setSelId] = useState<string | null>(null);
  const [acting, setActing] = useState(false);
  const [decision, setDecision] = useState<Decision | null>(null);
  const [note, setNote] = useState('');

  const list = (queue ?? []).filter((a) => !filter || stageOf(a) === filter);
  const sel = (queue ?? []).find((a) => a.userId === selId) ?? list[0] ?? null;
  const ticked = sel ? checkedItems(checks, sel.userId) : [];
  const checklist = checklistFor(sel);
  const complete = ticked.length >= checklist.length;

  const setStage = async (a: ApiVerificationQueueItem, stage: VerificationStage, toast?: string, reason?: string) => {
    setActing(true);
    try {
      await updateVerificationStage(a.userId, stage, reason);
      if (toast) showToast(toast);
      setDecision(null);
      if (stage === 'APPROVED' || stage === 'REJECTED') setSelId(null);
      reload();
    } catch (e) {
      showToast(e instanceof Error ? e.message : pick(['تعذّر تنفيذ الإجراء', 'Could not complete that']), { tone: 'error' });
    } finally {
      setActing(false);
    }
  };

  const toggle = async (i: number) => {
    if (!sel) return;
    const next = ticked.includes(i) ? ticked.filter((x) => x !== i) : [...ticked, i].sort();
    const key = checklistKey(sel.userId);
    const prev = checks[key];
    setEdits((c) => ({ ...c, [key]: next.join(',') }));
    try {
      await updateSettings({ [key]: next.join(',') });
      // Someone has started on a new application: it's now under review.
      if (stageOf(sel) === 'NEW' && next.length) void setStage(sel, 'REVIEW');
    } catch {
      setEdits((c) => ({ ...c, [key]: prev ?? '' }));
      showToast(pick(['تعذّر الحفظ — تحقّق من الاتصال', 'Could not save — check your connection']), { tone: 'error' });
    }
  };

  const openDecision = (d: Decision) => {
    setNote('');
    setDecision(d);
  };

  const decide = () => {
    if (!sel || !decision) return;
    const toast = {
      APPROVED: pick(['تم تفعيل المعالج وإبلاغه — أصبح ظاهراً في البحث', 'Therapist activated and notified — now listed in search']),
      DOCS_MISSING: pick(['أُرسل طلب المستندات للمعالج', 'Document request sent to the therapist']),
      REJECTED: pick(['رُفض الطلب وأُبلغ المعالج', 'Application rejected and the therapist notified']),
    }[decision];
    void setStage(sel, decision, toast, decision === 'APPROVED' ? undefined : note.trim());
  };

  const counts = (s: Stage) => (queue ?? []).filter((a) => stageOf(a) === s).length;

  return (
    <div className="animate-fadeIn flex min-h-screen flex-col wide:flex-row">
      <div className="flex shrink-0 flex-col border-b border-line bg-surface-alt wide:w-[360px] wide:border-b-0 wide:border-e">
        <div className="flex flex-col gap-3 px-5 pt-6 pb-3">
          <h1 className="m-0 text-[22px] font-semibold">{pick(['طلبات التحقق', 'Verification requests'])}</h1>
          <div className="flex flex-wrap gap-1.5 text-[13px]">
            {(Object.keys(stageMeta) as Stage[]).map((s) => {
              const on = filter === s;
              return (
                <button
                  key={s}
                  type="button"
                  onClick={() => setFilter(on ? null : s)}
                  aria-pressed={on}
                  className={`flex h-8 items-center whitespace-nowrap rounded-[6px] px-2.5 ${on ? 'bg-ink text-on-accent' : 'border border-line-strong hover:bg-surface'}`}
                >
                  {pick(stageMeta[s].filter)} · {counts(s)}
                </button>
              );
            })}
          </div>
        </div>
        {error ? (
          <div className="px-5 pb-3">
            <ErrorBanner message={error} onRetry={reload} />
          </div>
        ) : null}
        <div className="flex max-h-[320px] flex-col overflow-y-auto wide:max-h-none">
          {loading && !queue
            ? Array.from({ length: 4 }, (_, i) => (
                <div key={i} className="flex gap-3 border-t border-surface-sunken px-5 py-3.5">
                  <Skeleton className="h-10 w-10 rounded-full" />
                  <div className="flex flex-1 flex-col gap-2">
                    <Skeleton className="h-3.5 w-1/2" />
                    <Skeleton className="h-3 w-3/4" />
                  </div>
                </div>
              ))
            : null}
          {queue && list.length === 0 ? (
            <span className="border-t border-surface-sunken px-5 py-8 text-center text-sm text-ink-2">
              {filter ? pick(['لا طلبات بهذه الحالة', 'No applications with this status']) : pick(['لا طلبات بانتظار المراجعة', 'No applications waiting'])}
            </span>
          ) : null}
          {list.map((a) => {
            const on = sel?.userId === a.userId;
            const st = stageMeta[stageOf(a)];
            return (
              <button
                key={a.userId}
                type="button"
                onClick={() => setSelId(a.userId)}
                className={`flex gap-3 border-t border-s-[3px] border-t-surface-sunken px-5 py-3.5 text-start ${on ? 'border-s-accent bg-surface' : 'border-s-transparent hover:bg-surface'}`}
              >
                <Avatar initials={initialsOf(a.user.name)} size={40} />
                <span className="flex min-w-0 flex-1 flex-col gap-0.5">
                  <span className="text-[15px] font-semibold">{a.user.name}</span>
                  <span className="truncate text-[13px] text-ink-2">
                    {isAr ? a.specialtyAr : a.specialtyEn} · {isAr ? a.areaAr : a.areaEn}
                  </span>
                  <span className="text-xs text-ink-3">{ago(a.submittedAt ?? a.user.createdAt, isAr)}</span>
                </span>
                <span className={`whitespace-nowrap text-xs font-medium ${st.color}`}>{pick(st.label)}</span>
              </button>
            );
          })}
        </div>
      </div>

      <div className="flex min-w-0 flex-1 flex-col gap-5 px-5 py-6 wide:px-8">
        {!sel ? (
          queue ? (
            <Card>
              <EmptyState icon={IconRosetteDiscountCheck} title={pick(['لا طلبات بانتظار المراجعة', 'No applications waiting'])} body={pick(['نعلمك هنا عند وصول طلب انضمام جديد.', 'New therapist applications will show up here.'])} />
            </Card>
          ) : null
        ) : (
          <>
            <div className="flex flex-wrap items-start justify-between gap-3">
              <div className="flex items-center gap-3.5">
                <Avatar initials={initialsOf(sel.user.name)} size={56} />
                <div className="flex flex-col gap-0.5">
                  <span className="text-[22px] font-semibold">{sel.user.name}</span>
                  <span className="text-sm text-ink-2">
                    {pick([`أُرسل الطلب ${dayMonth(sel.submittedAt ?? sel.user.createdAt, true)}`, `Sent ${dayMonth(sel.submittedAt ?? sel.user.createdAt, false)}`])} · {pick(stageMeta[stageOf(sel)].label)}
                  </span>
                </div>
              </div>
              <div className="flex flex-wrap gap-2.5">
                {stageOf(sel) !== 'DOCS_MISSING' ? (
                  <Button
                    size={44}
                    icon={IconFileAlert}
                    disabled={acting}
                    onClick={() => openDecision('DOCS_MISSING')}
                  >
                    {pick(['مستندات ناقصة', 'Missing documents'])}
                  </Button>
                ) : null}
                <Button
                  size={44}
                  variant="danger"
                  disabled={acting}
                  onClick={() => openDecision('REJECTED')}
                >
                  {pick(['رفض', 'Reject'])}
                </Button>
                <Button
                  size={44}
                  variant="primary"
                  icon={complete ? IconCheck : IconLock}
                  disabled={!complete || acting}
                  title={complete ? undefined : pick(['أكمل قائمة التحقق أولاً', 'Complete the checklist first'])}
                  onClick={() => openDecision('APPROVED')}
                >
                  {pick(['قبول وتفعيل', 'Approve & activate'])}
                </Button>
              </div>
            </div>

            {stageOf(sel) === 'DOCS_MISSING' && sel.reviewNote ? (
              <div className="flex items-start gap-3 rounded-control border border-warning-bar/40 bg-warning-soft px-3.5 py-3 text-sm text-warning-ink">
                <IconAlertTriangle size={18} stroke={1.8} className="mt-0.5 shrink-0" />
                <span className="flex flex-col gap-0.5">
                  <span className="font-medium">
                    {pick(['بانتظار المعالج', 'Waiting on the therapist'])}
                    {sel.reviewedAt ? ` · ${ago(sel.reviewedAt, isAr)}` : ''}
                  </span>
                  <span dir="auto">{sel.reviewNote}</span>
                </span>
              </div>
            ) : null}

            {sel.isStudent ? (
              <div className="flex items-start gap-3 rounded-control border border-warning-bar/40 bg-warning-soft px-3.5 py-3 text-sm text-warning-ink">
                <IconAlertTriangle size={18} stroke={1.8} className="mt-0.5 shrink-0" />
                <span>
                  {pick([
                    'طالب علاج طبيعي — غير مرخّص من وزارة الصحة بعد. يُراجَع على إثبات التسجيل الجامعي بدل الترخيص، ويظهر للمرضى كطالب غير موثّق مع إخلاء المسؤولية.',
                    "Physiotherapy student — not licensed by the Ministry of Health yet. Reviewed on an enrolment letter instead of a licence, and shown to patients as an unverified student with the disclaimer.",
                  ])}
                </span>
              </div>
            ) : null}

            {!sel.isStudent && !sel.mohLicensed ? (
              <div className="flex items-start gap-3 rounded-control border border-warning-bar/40 bg-warning-soft px-3.5 py-3 text-sm text-warning-ink">
                <IconAlertTriangle size={18} stroke={1.8} className="mt-0.5 shrink-0" />
                <span>
                  {pick([
                    'ممارس حجامة جافة — غير مرخّص من وزارة الصحة. يُراجَع على شهادة الدورة بدل الترخيص، ويظهر للمرضى مع هذا التوضيح. تأكّد في المقابلة أنه يمارس الحجامة الجافة فقط.',
                    "Dry cupping practitioner — not licensed by the Ministry of Health. Reviewed on their course certificate instead of a licence, and shown to patients with that label. Confirm in the interview they only do dry cupping.",
                  ])}
                </span>
              </div>
            ) : null}

            <div className="grid grid-cols-2 gap-px overflow-hidden rounded-card border border-line bg-surface-sunken wide:grid-cols-3">
              {[
                ...(sel.isStudent
                  ? [[pick(['الجامعة', 'University']), sel.university ?? '—', false] as const]
                  : !sel.mohLicensed
                  ? [[pick(['الخدمة', 'Service']), pick(['حجامة جافة (غير مرخّصة)', 'Dry cupping (unlicensed)']), false] as const]
                  : [
                      [pick(['رقم الترخيص', 'Licence number']), sel.licenseNumber ?? '—', true] as const,
                      [
                        pick(['الترخيص ساري حتى', 'Licence valid until']),
                        sel.licenseValidUntil ? new Date(sel.licenseValidUntil).toLocaleDateString(isAr ? 'ar-JO-u-nu-latn' : 'en-GB', { day: 'numeric', month: 'short', year: 'numeric' }) : '—',
                        false,
                      ] as const,
                    ]),
                [pick(['الجنس', 'Gender']), sel.gender === 'FEMALE' ? pick(['أنثى', 'Female']) : pick(['ذكر', 'Male']), false],
                [pick(['سنوات الخبرة', 'Experience']), pick([`${sel.experienceYears} سنوات`, `${sel.experienceYears} years`]), false],
                [pick(['التخصص', 'Specialty']), isAr ? sel.specialtyAr : sel.specialtyEn, false],
                [pick(['الفئات', 'Categories']), offered(sel).map((c) => pick(categoryNames[c] ?? [c, c])).join('، '), false],
                [pick(['منطقة الخدمة', 'Service area']), isAr ? sel.areaAr : sel.areaEn, false],
                [pick(['السعر المطلوب', 'Requested rate']), pick([`${sel.price} ${currency(true)} / جلسة`, `${sel.price} ${currency(false)} / session`]), false],
                [pick(['الهاتف', 'Phone']), localPhone(sel.user.phone), true],
              ].map(([k, v, ltr]) => (
                <div key={k as string} className="flex min-w-0 flex-col gap-1 bg-surface px-[18px] py-3.5">
                  <span className="text-xs text-ink-2">{k}</span>
                  <span dir={ltr ? 'ltr' : undefined} className="truncate text-[15px] font-medium rtl:text-right">
                    {v}
                  </span>
                </div>
              ))}
            </div>

            {sel.bioAr ? (
              <Card className="flex flex-col gap-1.5 px-[18px] py-4">
                <span className="text-xs text-ink-2">{pick(['نبذة المعالج', 'About'])}</span>
                <span dir="auto" className="text-[15px] leading-relaxed">
                  {sel.bioAr}
                </span>
              </Card>
            ) : null}

            <div className="grid items-start gap-5 wide:grid-cols-[minmax(0,1.3fr)_minmax(0,1fr)]">
            <Documents docs={sel.documents ?? []} />
            <Card className="flex flex-col px-[18px] py-4">
              <div className="flex items-center justify-between pb-2">
                <span className="text-base font-semibold">{pick(['قائمة التحقق', 'Checklist'])}</span>
                <span dir="ltr" className="text-[13px] font-semibold">
                  {ticked.length} / {checklist.length}
                </span>
              </div>
              <div className="mb-1.5 h-1.5 overflow-hidden rounded-[3px] bg-surface-sunken">
                <div className="h-full bg-accent transition-[width]" style={{ width: `${(ticked.length / checklist.length) * 100}%` }} />
              </div>
              {checklist.map((c, i) => {
                const on = ticked.includes(i);
                return (
                  <button key={c[1]} type="button" onClick={() => void toggle(i)} role="checkbox" aria-checked={on} className="flex items-center gap-2.5 border-b border-surface-sunken py-2.5 text-start">
                    <span className={`flex h-[22px] w-[22px] shrink-0 items-center justify-center rounded-[6px] ${on ? 'bg-accent text-white' : 'border-2 border-line-strong'}`}>
                      {on ? <IconCheck size={15} stroke={2.6} /> : null}
                    </span>
                    <span className="flex-1 text-sm">{pick(c)}</span>
                    <span className={`text-xs font-medium ${on ? 'text-accent-strong' : 'text-warning'}`}>{on ? pick(['تم', 'Done']) : pick(['بانتظار', 'Pending'])}</span>
                  </button>
                );
              })}
              <span className="pt-2.5 text-[13px] leading-normal text-ink-2">
                {complete ? pick(['كل البنود مكتملة — يمكن القبول والتفعيل.', 'Every item is done — ready to approve.']) : pick(['يتفعّل زر القبول بعد إكمال كل البنود.', 'Approve unlocks once every item is done.'])}
              </span>
            </Card>
            </div>
            <Dialog
              open={decision !== null}
              onClose={() => setDecision(null)}
              title={
                decision === 'APPROVED'
                  ? pick([`قبول ${sel.user.name} وتفعيله؟`, `Approve ${sel.user.name}?`])
                  : decision === 'DOCS_MISSING'
                    ? pick(['طلب مستندات من المعالج', 'Ask the therapist for documents'])
                    : pick([`رفض طلب ${sel.user.name}`, `Reject ${sel.user.name}'s application`])
              }
              actions={
                <>
                  <Button onClick={() => setDecision(null)}>{pick(['إلغاء', 'Cancel'])}</Button>
                  <Button
                    variant={decision === 'REJECTED' ? 'danger' : 'primary'}
                    disabled={acting || (decision !== 'APPROVED' && note.trim().length < 5)}
                    onClick={decide}
                  >
                    {decision === 'APPROVED'
                      ? pick(['قبول وتفعيل', 'Approve & activate'])
                      : decision === 'DOCS_MISSING'
                        ? pick(['إرسال للمعالج', 'Send to therapist'])
                        : pick(['رفض الطلب', 'Reject application'])}
                  </Button>
                </>
              }
            >
              {decision === 'APPROVED' ? (
                <span className="text-sm leading-relaxed text-ink-2">
                  {pick([
                    'سيظهر المعالج للمرضى في البحث فوراً ويستطيع استقبال الطلبات، ويصله إشعار في التطبيق وعلى واتساب.',
                    'The therapist will appear in search right away and can receive requests. They are notified in the app and on WhatsApp.',
                  ])}
                </span>
              ) : decision ? (
                <>
                  <div className="flex flex-wrap gap-1.5">
                    {quickReasons[decision].map((r) => (
                      <button
                        key={r[1]}
                        type="button"
                        onClick={() => setNote(pick(r))}
                        className="rounded-[6px] border border-line-strong px-2.5 py-1 text-start text-[13px] hover:bg-surface-alt"
                      >
                        {pick(r)}
                      </button>
                    ))}
                  </div>
                  <label className="flex flex-col gap-1.5 text-sm">
                    <span className="font-medium">{pick(['السبب (يصل للمعالج)', 'Reason (sent to the therapist)'])}</span>
                    <textarea
                      value={note}
                      onChange={(e) => setNote(e.target.value)}
                      maxLength={500}
                      rows={4}
                      dir="auto"
                      autoFocus
                      className="rounded-control border border-line-strong bg-surface px-2.5 py-2 text-sm outline-none placeholder:text-ink-3 focus:border-accent"
                      placeholder={
                        decision === 'DOCS_MISSING'
                          ? pick(['اكتب ما يجب على المعالج رفعه أو تصحيحه', 'What should the therapist upload or fix?'])
                          : pick(['اكتب سبب الرفض بوضوح واحترام', 'Explain the reason clearly and politely'])
                      }
                    />
                  </label>
                  <span className="text-[13px] text-ink-2">
                    {decision === 'DOCS_MISSING'
                      ? pick(['يصل السبب للمعالج في التطبيق وعلى واتساب، ويستطيع الرفع وإعادة الإرسال.', 'The therapist sees this in the app and on WhatsApp, and can upload and send again.'])
                      : pick(['يصل السبب للمعالج في التطبيق وعلى واتساب. لا يمكنه إعادة التقديم من التطبيق.', 'The therapist sees this in the app and on WhatsApp. They cannot re-apply from the app.'])}
                  </span>
                </>
              ) : null}
            </Dialog>
          </>
        )}
      </div>
    </div>
  );
}

const docKinds: Record<ApiTherapistDocument['kind'], [string, string]> = {
  LICENSE: ['رخصة مزاولة المهنة', 'Practising licence'],
  CERTIFICATE: ['شهادة دورة الحجامة', 'Cupping course certificate'],
  STUDENT_ID: ['إثبات التسجيل الجامعي', 'University enrolment letter'],
  ID: ['الهوية الشخصية', 'National ID'],
  DEGREE: ['الشهادة الجامعية', 'Degree certificate'],
  CLEARANCE: ['شهادة عدم محكومية', 'Criminal-record clearance'],
  OTHER: ['مستند آخر', 'Other document'],
};

const fileSize = (bytes: number) => (bytes >= 1024 * 1024 ? `${(bytes / (1024 * 1024)).toFixed(1)} MB` : `${Math.ceil(bytes / 1024)} KB`);

/** The therapist's uploaded papers; each card opens the file in a new tab. */
function Documents({ docs }: { docs: ApiTherapistDocument[] }) {
  const { pick } = useLang();
  const { showToast } = useToast();

  const open = async (d: ApiTherapistDocument) => {
    // Open the tab now (inside the click) so it isn't blocked, then point it at the signed link.
    const tab = window.open('', '_blank');
    try {
      const { url } = await documentLink(d.id);
      if (tab) tab.location.href = url;
      else window.location.assign(url);
    } catch (e) {
      tab?.close();
      showToast(e instanceof Error ? e.message : pick(['تعذّر فتح المستند', 'Could not open the document']), { tone: 'error' });
    }
  };

  return (
    <div className="flex flex-col gap-2.5">
      <span className="text-base font-semibold">{pick(['المستندات', 'Documents'])}</span>
      {docs.length === 0 ? (
        <Card className="px-5 py-8 text-center text-sm text-ink-2">
          {pick(['لم يرفع المعالج أي مستند بعد. يرفعها من تطبيق المعالج (حسابي ← الترخيص).', 'No documents yet. Therapists upload them in their app (Me → Licence).'])}
        </Card>
      ) : (
        <div className="grid grid-cols-2 gap-3">
          {docs.map((d) => {
            const Ico = d.mimeType === 'application/pdf' ? IconFileTypePdf : IconPhoto;
            return (
              <button
                key={d.id}
                type="button"
                onClick={() => void open(d)}
                className="overflow-hidden rounded-[10px] border border-line bg-surface text-start hover:border-line-strong"
              >
                <div
                  className="flex h-[110px] items-end justify-between p-2"
                  style={{ background: 'repeating-linear-gradient(135deg, var(--color-surface-sunken) 0 8px, #e8e4dc 8px 16px)' }}
                >
                  <span dir="auto" className="max-w-[80%] truncate rounded-[3px] bg-white/85 px-1.5 py-0.5 text-[11px] font-medium text-ink-2">
                    {d.name}
                  </span>
                  <Ico size={20} stroke={1.6} className="text-ink-2" />
                </div>
                <div className="flex items-center justify-between gap-2 px-3 py-2.5">
                  <span className="truncate text-sm font-medium">{pick(docKinds[d.kind] ?? docKinds.OTHER)}</span>
                  <span dir="ltr" className="shrink-0 text-xs text-ink-3">
                    {fileSize(d.sizeBytes)}
                  </span>
                </div>
              </button>
            );
          })}
        </div>
      )}
    </div>
  );
}
