import { useState } from 'react';
import { IconCheck, IconFileAlert, IconFileTypePdf, IconLock, IconPhoto, IconRosetteDiscountCheck } from '@tabler/icons-react';
import { useLang } from '../i18n/LangContext';
import { useToast } from '../components/ToastContext';
import { useApi } from '../lib/useApi';
import { documentLink, fetchSettings, fetchVerificationQueue, updateSettings, updateVerificationStage, type VerificationStage } from '../lib/adminApi';
import { ago, currency, dayMonth, initialsOf, localPhone } from '../lib/format';
import { checkedItems, checklistKey } from '../lib/followUps';
import { Avatar, Button, Card, EmptyState, ErrorBanner, Skeleton } from '../components/ui';
import type { ApiSettings, ApiTherapistDocument, ApiVerificationQueueItem } from '../types';

type Stage = 'NEW' | 'REVIEW' | 'DOCS_MISSING';

const stageMeta: Record<Stage, { label: [string, string]; color: string; filter: [string, string] }> = {
  NEW: { label: ['جديد', 'New'], color: 'text-warning', filter: ['جديد', 'New'] },
  REVIEW: { label: ['قيد المراجعة', 'In review'], color: 'text-info', filter: ['مراجعة', 'Review'] },
  DOCS_MISSING: { label: ['مستندات ناقصة', 'Documents missing'], color: 'text-error', filter: ['ناقصة', 'Missing'] },
};

/** What a reviewer confirms before a therapist goes live. */
const checklist: [string, string][] = [
  ['الترخيص ساري المفعول', 'Licence is valid'],
  ['الهوية مطابقة للاسم', 'ID matches the name'],
  ['الشهادات الأكاديمية', 'Academic certificates'],
  ['عدم المحكومية', 'Criminal-record clearance'],
  ['مقابلة هاتفية', 'Phone interview'],
  ['الحساب البنكي', 'Bank account'],
];

const stageOf = (a: ApiVerificationQueueItem) => a.verificationStage as Stage;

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


  const list = (queue ?? []).filter((a) => !filter || stageOf(a) === filter);
  const sel = (queue ?? []).find((a) => a.userId === selId) ?? list[0] ?? null;
  const ticked = sel ? checkedItems(checks, sel.userId) : [];
  const complete = ticked.length === checklist.length;

  const setStage = async (a: ApiVerificationQueueItem, stage: VerificationStage, toast?: string) => {
    setActing(true);
    try {
      await updateVerificationStage(a.userId, stage);
      if (toast) showToast(toast);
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
                  <span className="text-xs text-ink-3">{ago(a.user.createdAt, isAr)}</span>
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
                    {pick([`تقدّمت ${dayMonth(sel.user.createdAt, true)}`, `Applied ${dayMonth(sel.user.createdAt, false)}`])} · {pick(stageMeta[stageOf(sel)].label)}
                  </span>
                </div>
              </div>
              <div className="flex flex-wrap gap-2.5">
                {stageOf(sel) !== 'DOCS_MISSING' ? (
                  <Button
                    size={44}
                    icon={IconFileAlert}
                    disabled={acting}
                    onClick={() => void setStage(sel, 'DOCS_MISSING', pick(['عُلّم الطلب بمستندات ناقصة', 'Marked as missing documents']))}
                  >
                    {pick(['مستندات ناقصة', 'Missing documents'])}
                  </Button>
                ) : null}
                <Button
                  size={44}
                  variant="danger"
                  disabled={acting}
                  onClick={() => {
                    if (window.confirm(pick([`رفض طلب ${sel.user.name}؟`, `Reject ${sel.user.name}'s application?`]))) {
                      void setStage(sel, 'REJECTED', pick(['رُفض الطلب', 'Application rejected']));
                    }
                  }}
                >
                  {pick(['رفض', 'Reject'])}
                </Button>
                <Button
                  size={44}
                  variant="primary"
                  icon={complete ? IconCheck : IconLock}
                  disabled={!complete || acting}
                  title={complete ? undefined : pick(['أكمل قائمة التحقق أولاً', 'Complete the checklist first'])}
                  onClick={() => void setStage(sel, 'APPROVED', pick(['تم تفعيل المعالج وظهوره في البحث', 'Therapist activated and listed in search']))}
                >
                  {pick(['قبول وتفعيل', 'Approve & activate'])}
                </Button>
              </div>
            </div>

            <div className="grid grid-cols-2 gap-px overflow-hidden rounded-card border border-line bg-surface-sunken wide:grid-cols-3">
              {[
                [pick(['رقم الترخيص', 'Licence number']), sel.licenseNumber ?? '—', true],
                [pick(['سنوات الخبرة', 'Experience']), pick([`${sel.experienceYears} سنوات`, `${sel.experienceYears} years`]), false],
                [pick(['التخصص', 'Specialty']), isAr ? sel.specialtyAr : sel.specialtyEn, false],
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
          </>
        )}
      </div>
    </div>
  );
}

const docKinds: Record<ApiTherapistDocument['kind'], [string, string]> = {
  LICENSE: ['رخصة مزاولة المهنة', 'Practising licence'],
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
