import { useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { IconArrowLeft, IconArrowRight, IconLock, IconLockOpen, IconPencil, IconReceipt, IconStar } from '@tabler/icons-react';
import { useLang } from '../i18n/LangContext';
import { useToast } from '../components/ToastContext';
import { useApi } from '../lib/useApi';
import {
  fetchTherapist,
  reopenCommission,
  setTherapistCommission,
  settleCommission,
  settleCommissions,
  suspendTherapist,
  unsuspendTherapist,
  waiveCommission,
} from '../lib/adminApi';
import { ago, amount, currency, dayMonth, dayOffset, int, localPhone } from '../lib/format';
import { Button, Card, Dialog, EmptyState, ErrorBanner, Kpi, KpiStrip, Page, PageHeader, Pill, Segmented, Skeleton } from '../components/ui';
import type { ApiTherapistDetail, CommissionStatus } from '../types';

type LedgerFilter = 'ALL' | CommissionStatus;
type Entry = ApiTherapistDetail['ledger'][number];
type DialogState = { kind: 'suspend' } | { kind: 'rate' } | { kind: 'settleAll' } | { kind: 'waive'; entry: Entry } | null;

const LEDGER_STEP = 15;

const statusLabel: Record<CommissionStatus, [string, string]> = {
  PENDING: ['مستحقة', 'Owed'],
  SETTLED: ['مستلمة', 'Received'],
  WAIVED: ['معفاة', 'Waived'],
};

/**
 * Managing one therapist: suspend them (hidden from patients, no new
 * bookings, but they keep access to finish visits and pay), see what they
 * owe Khutwa, and control it — record payments, waive or undo entries, and
 * set a commission rate of their own.
 */
export function TherapistDetail() {
  const { id = '' } = useParams();
  const { pick, isAr, lang } = useLang();
  const { showToast } = useToast();
  const { data: t, loading, error, reload } = useApi(() => fetchTherapist(id), [id]);
  const [filter, setFilter] = useState<LedgerFilter>('ALL');
  const [shown, setShown] = useState(LEDGER_STEP);
  const [busy, setBusy] = useState<string | null>(null);
  const [dialog, setDialog] = useState<DialogState>(null);

  const cur = currency(isAr);
  const Back = isAr ? IconArrowRight : IconArrowLeft;
  const name = t ? (lang === 'en' && t.user.nameEn) || t.user.name : '';
  const ledger = (t?.ledger ?? []).filter((e) => filter === 'ALL' || e.status === filter);

  /** Runs [action] for the row/button [key], then reloads with a toast. */
  const run = async (key: string, action: () => Promise<unknown>, done: string) => {
    setBusy(key);
    try {
      await action();
      showToast(done);
      reload();
    } catch (e) {
      showToast(e instanceof Error ? e.message : pick(['تعذّرت العملية', 'Something went wrong']), { tone: 'error' });
    } finally {
      setBusy(null);
    }
  };

  const cols = 'grid-cols-[64px_minmax(0,1fr)_72px_76px_minmax(0,150px)] wide:grid-cols-[72px_minmax(0,1fr)_64px_60px_72px_80px_minmax(0,1fr)_190px]';

  return (
    <Page gap="gap-5">
      <Link to="/finance" className="flex w-fit items-center gap-1 text-[13px] font-medium text-ink-2 hover:text-ink">
        <Back size={15} stroke={2} />
        {pick(['المالية', 'Finance'])}
      </Link>

      <PageHeader
        title={t ? name : pick(['المعالج', 'Therapist'])}
        subtitle={
          t ? (
            <span className="flex flex-wrap items-center gap-x-3 gap-y-1">
              <span>{pick([t.specialtyAr, t.specialtyEn])}</span>
              <span>{pick([t.areaAr, t.areaEn])}</span>
              <span dir="ltr">{localPhone(t.user.phone)}</span>
              <span className="flex items-center gap-1">
                <IconStar size={13} stroke={1.8} className="text-warning" />
                {t.rating.toFixed(1)} · {pick([`${int(t.sessionsCount)} جلسة`, `${int(t.sessionsCount)} sessions`])}
              </span>
            </span>
          ) : undefined
        }
      >
        {t ? (
          t.suspendedAt ? (
            <Button
              variant="primary"
              icon={IconLockOpen}
              disabled={busy === 'suspend'}
              onClick={() => void run('suspend', () => unsuspendTherapist(id), pick(['أُعيد تفعيل المعالج', 'Therapist reinstated']))}
            >
              {pick(['إعادة التفعيل', 'Reinstate'])}
            </Button>
          ) : (
            <Button variant="danger" icon={IconLock} onClick={() => setDialog({ kind: 'suspend' })}>
              {pick(['إيقاف المعالج', 'Suspend therapist'])}
            </Button>
          )
        ) : null}
      </PageHeader>

      {error ? <ErrorBanner message={error} onRetry={reload} /> : null}

      {t ? (
        <div className="flex flex-wrap items-center gap-2">
          {t.suspendedAt ? <Pill tone="error">{pick(['موقوف', 'Suspended'])}</Pill> : null}
          {t.user.bannedAt ? <Pill tone="error">{pick(['محظور', 'Banned'])}</Pill> : null}
          {t.verificationStage === 'APPROVED' ? (
            <Pill tone="accent">{pick(['موثّق', 'Approved'])}</Pill>
          ) : (
            <Pill tone="neutral">{pick(['غير موثّق بعد', 'Not approved yet'])}</Pill>
          )}
          {!t.suspendedAt ? (
            <Pill tone={t.isAvailable ? 'accent' : 'neutral'}>{t.isAvailable ? pick(['يستقبل طلبات', 'Taking requests']) : pick(['أوقف الطلبات بنفسه', 'Paused by themselves'])}</Pill>
          ) : null}
          <span className="text-[13px] text-ink-3">
            {pick([`${t.activeBookings} حجز قائم`, `${t.activeBookings} open bookings`])} · {pick(['انضم', 'Joined'])} {ago(t.user.createdAt, isAr)}
          </span>
        </div>
      ) : null}

      {t?.suspendedAt ? (
        <div className="flex items-start gap-3 rounded-card border border-error-line bg-error-tint px-4 py-3.5 text-sm">
          <IconLock size={19} stroke={1.8} className="mt-0.5 shrink-0 text-error" />
          <span className="flex flex-col gap-1 leading-relaxed">
            <span className="font-semibold">
              {pick([`موقوف منذ ${dayMonth(t.suspendedAt, true)}`, `Suspended since ${dayMonth(t.suspendedAt, false)}`])}
            </span>
            <span className="text-ink-2">
              {pick([
                'مخفي عن المرضى ولا يستقبل حجوزات جديدة. يمكنه الدخول وإكمال حجوزاته القائمة وتسوية مستحقاته.',
                "Hidden from patients and can't take new bookings. They can still sign in, finish open bookings and settle what they owe.",
              ])}
            </span>
            {t.suspendReason ? (
              <span>
                {pick(['السبب: ', 'Reason: '])}
                {t.suspendReason}
              </span>
            ) : null}
          </span>
        </div>
      ) : null}

      <KpiStrip>
        <Kpi
          label={pick(['مستحق لخطوة الآن', 'Owed to Khutwa now'])}
          value={t ? <span className={t.balance.owed ? 'text-warning' : ''}>{amount(t.balance.owed)}</span> : <Skeleton className="mt-2 h-7 w-24" />}
          unit={t ? cur : undefined}
          foot={
            t ? (
              <span className={`text-[13px] ${t.balance.overdue ? 'text-error' : 'text-ink-3'}`}>
                {t.balance.overdue
                  ? pick([`منها ${amount(t.balance.overdue)} ${cur} متأخرة`, `${amount(t.balance.overdue)} ${cur} of it overdue`])
                  : t.balance.nextDueAt
                    ? pick([
                        `${t.balance.owedCount} جلسة · تستحق ${dayMonth(t.balance.nextDueAt, true)}`,
                        `${t.balance.owedCount} sessions · due ${dayMonth(t.balance.nextDueAt, false)}`,
                      ])
                    : pick(['لا مستحقات', 'Nothing owed'])}
              </span>
            ) : null
          }
        />
        <Kpi
          label={pick(['مستلم منه', 'Received from them'])}
          value={t ? amount(t.balance.received) : <Skeleton className="mt-2 h-7 w-24" />}
          unit={t ? cur : undefined}
          foot={<span className="text-[13px] text-ink-3">{pick(['منذ انضمامه', 'All time'])}</span>}
        />
        <Kpi
          label={pick(['معفى منه', 'Waived'])}
          value={t ? amount(t.balance.waived) : <Skeleton className="mt-2 h-7 w-24" />}
          unit={t ? cur : undefined}
          foot={<span className="text-[13px] text-ink-3">{pick(['عمولات أُعفي منها', 'Commission let off'])}</span>}
        />
        <div className="flex flex-col gap-1.5 bg-surface px-5 py-[18px]">
          <span className="text-[13px] text-ink-2">{pick(['نسبة العمولة', 'Commission rate'])}</span>
          {t ? (
            t.commissionPctOverride != null ? (
              <span className="text-[28px] font-semibold">{t.commissionPctOverride}%</span>
            ) : (
              <span className="flex gap-[18px]">
                <span className="flex flex-col">
                  <span className="text-[22px] font-semibold">{t.rates.home}%</span>
                  <span className="text-xs text-ink-3">{pick(['منزلية', 'Home'])}</span>
                </span>
                <span className="flex flex-col">
                  <span className="text-[22px] font-semibold">{t.rates.online}%</span>
                  <span className="text-xs text-ink-3">{pick(['عن بُعد', 'Online'])}</span>
                </span>
              </span>
            )
          ) : (
            <Skeleton className="mt-2 h-7 w-24" />
          )}
          {t ? (
            <button type="button" onClick={() => setDialog({ kind: 'rate' })} className="flex w-fit items-center gap-1 text-[13px] font-medium text-accent hover:text-accent-strong">
              <IconPencil size={14} stroke={2} />
              {t.commissionPctOverride != null ? pick(['نسبة خاصة · تعديل', 'Custom rate · change']) : pick(['نسبة المنصة · تخصيص', 'Platform rate · customise'])}
            </button>
          ) : null}
        </div>
      </KpiStrip>

      <Card className="overflow-hidden">
        <div className="flex flex-wrap items-center justify-between gap-3 px-[18px] py-3.5">
          <span className="text-base font-semibold">{pick(['سجل العمولات', 'Commission ledger'])}</span>
          <div className="flex flex-wrap items-center gap-2.5">
            <Segmented<LedgerFilter>
              value={filter}
              onChange={(v) => {
                setFilter(v);
                setShown(LEDGER_STEP);
              }}
              options={[
                { value: 'ALL', label: pick(['الكل', 'All']) },
                { value: 'PENDING', label: pick(statusLabel.PENDING) },
                { value: 'SETTLED', label: pick(statusLabel.SETTLED) },
                { value: 'WAIVED', label: pick(statusLabel.WAIVED) },
              ]}
            />
            {t && t.balance.owed > 0 ? (
              <Button variant="primary" size={36} onClick={() => setDialog({ kind: 'settleAll' })}>
                {pick([`استلام الكل (${amount(t.balance.owed)} ${cur})`, `Receive all (${amount(t.balance.owed)} ${cur})`])}
              </Button>
            ) : null}
          </div>
        </div>
        <div className={`grid ${cols} gap-2.5 border-y border-line bg-surface-alt px-[18px] py-[9px] text-xs font-medium text-ink-2`}>
          <span>{pick(['التاريخ', 'Date'])}</span>
          <span>{pick(['المريض', 'Patient'])}</span>
          <span className="hidden wide:block">{pick(['الرسوم', 'Fee'])}</span>
          <span className="hidden wide:block">{pick(['النسبة', 'Rate'])}</span>
          <span>{pick(['العمولة', 'Commission'])}</span>
          <span>{pick(['الحالة', 'Status'])}</span>
          <span className="hidden wide:block">{pick(['ملاحظة', 'Note'])}</span>
          <span />
        </div>
        {loading && !t ? Array.from({ length: 6 }, (_, i) => <Skeleton key={i} className="mx-[18px] my-3.5 h-3" />) : null}
        {t && ledger.length === 0 ? (
          <EmptyState icon={IconReceipt} title={filter === 'ALL' ? pick(['لا جلسات مكتملة بعد', 'No completed sessions yet']) : pick(['لا شيء هنا', 'Nothing here'])} />
        ) : null}
        {ledger.slice(0, shown).map((e) => {
          const overdue = e.status === 'PENDING' && t && dayOffset(e.createdAt) <= -t.balance.dueDays;
          return (
            <div key={e.id} className={`grid ${cols} items-center gap-2.5 border-b border-surface-sunken px-[18px] py-[9px] text-sm`}>
              <span className="text-ink-2">{dayMonth(e.appointment.scheduledAt, isAr)}</span>
              <span className="truncate">{e.appointment.patient.name}</span>
              <span className="hidden wide:block">{amount(e.baseAmount)}</span>
              <span className="hidden text-ink-2 wide:block">{e.pct}%</span>
              <span className="font-semibold" title={e.lateFees ? pick([`تشمل ${amount(e.lateFees)} رسوم إلغاء متأخر`, `Includes ${amount(e.lateFees)} late fees`]) : undefined}>
                {amount(e.amount)}
              </span>
              <span>
                <Pill tone={e.status === 'SETTLED' ? 'accent' : e.status === 'WAIVED' ? 'neutral' : overdue ? 'error' : 'warning'}>
                  {overdue ? pick(['متأخرة', 'Overdue']) : pick(statusLabel[e.status])}
                </Pill>
              </span>
              <span className="hidden truncate text-xs text-ink-2 wide:block" title={e.note ?? undefined}>
                {e.note ?? (e.settledAt ? pick([`استُلمت ${dayMonth(e.settledAt, true)}`, `Received ${dayMonth(e.settledAt, false)}`]) : '')}
              </span>
              <span className="flex justify-end gap-1.5">
                {e.status === 'PENDING' ? (
                  <>
                    <Button
                      size={32}
                      disabled={busy === e.id}
                      onClick={() => void run(e.id, () => settleCommission(e.id), pick([`سُجّل استلام ${amount(e.amount)} ${cur}`, `Recorded ${amount(e.amount)} ${cur} received`]))}
                    >
                      {pick(['استلام', 'Received'])}
                    </Button>
                    <Button size={32} disabled={busy === e.id} onClick={() => setDialog({ kind: 'waive', entry: e })}>
                      {pick(['إعفاء', 'Waive'])}
                    </Button>
                  </>
                ) : (
                  <Button
                    size={32}
                    disabled={busy === e.id}
                    onClick={() => void run(e.id, () => reopenCommission(e.id), pick(['أُعيدت إلى مستحقة', 'Moved back to owed']))}
                  >
                    {pick(['تراجع', 'Undo'])}
                  </Button>
                )}
              </span>
            </div>
          );
        })}
        {ledger.length > shown ? (
          <div className="px-[18px] py-2.5">
            <button type="button" onClick={() => setShown(shown + LEDGER_STEP)} className="text-[13px] font-medium text-accent hover:text-accent-strong">
              {pick([`عرض المزيد (${ledger.length - shown})`, `Show more (${ledger.length - shown})`])}
            </button>
          </div>
        ) : null}
      </Card>

      {t ? (
        <>
          <SuspendDialog
            key={dialog?.kind === 'suspend' ? 'suspend-open' : 'suspend'}
            open={dialog?.kind === 'suspend'}
            name={name}
            onClose={() => setDialog(null)}
            onConfirm={(reason) => {
              setDialog(null);
              void run('suspend', () => suspendTherapist(id, reason), pick(['تم إيقاف المعالج', 'Therapist suspended']));
            }}
          />
          <RateDialog
            key={dialog?.kind === 'rate' ? 'rate-open' : 'rate'}
            open={dialog?.kind === 'rate'}
            current={t.commissionPctOverride}
            rates={t.rates}
            onClose={() => setDialog(null)}
            onConfirm={(pct) => {
              setDialog(null);
              void run('rate', () => setTherapistCommission(id, pct), pick(['تم حفظ نسبة العمولة', 'Commission rate saved']));
            }}
          />
          <WaiveDialog
            key={dialog?.kind === 'waive' ? dialog.entry.id : 'waive'}
            entry={dialog?.kind === 'waive' ? dialog.entry : null}
            onClose={() => setDialog(null)}
            onConfirm={(entry, note) => {
              setDialog(null);
              void run(entry.id, () => waiveCommission(entry.id, note), pick(['تم الإعفاء من العمولة', 'Commission waived']));
            }}
          />
          <Dialog
            open={dialog?.kind === 'settleAll'}
            onClose={() => setDialog(null)}
            title={pick(['تسجيل استلام كل المستحقات؟', 'Record everything as received?'])}
            actions={
              <>
                <Button onClick={() => setDialog(null)}>{pick(['إلغاء', 'Cancel'])}</Button>
                <Button
                  variant="primary"
                  onClick={() => {
                    setDialog(null);
                    void run('settleAll', () => settleCommissions(id), pick([`سُجّل استلام ${amount(t.balance.owed)} ${cur}`, `Recorded ${amount(t.balance.owed)} ${cur} received`]));
                  }}
                >
                  {pick(['تأكيد الاستلام', 'Confirm'])}
                </Button>
              </>
            }
          >
            <span className="text-sm leading-relaxed text-ink-2">
              {pick([
                `ستُسجَّل ${t.balance.owedCount} عمولة بمجموع ${amount(t.balance.owed)} ${cur} كمستلمة من ${name}، ويصله إشعار بذلك.`,
                `${t.balance.owedCount} commissions totalling ${amount(t.balance.owed)} ${cur} will be recorded as received from ${name}, and they'll be notified.`,
              ])}
            </span>
          </Dialog>
        </>
      ) : null}
    </Page>
  );
}

function SuspendDialog({ open, name, onClose, onConfirm }: { open: boolean; name: string; onClose: () => void; onConfirm: (reason: string) => void }) {
  const { pick } = useLang();
  const [reason, setReason] = useState('');
  return (
    <Dialog
      open={open}
      onClose={onClose}
      title={pick([`إيقاف ${name}`, `Suspend ${name}`])}
      actions={
        <>
          <Button onClick={onClose}>{pick(['إلغاء', 'Cancel'])}</Button>
          <Button variant="danger" onClick={() => onConfirm(reason.trim())}>
            {pick(['إيقاف', 'Suspend'])}
          </Button>
        </>
      }
    >
      <span className="text-sm leading-relaxed text-ink-2">
        {pick([
          'سيُخفى ملفه عن المرضى فوراً ولن يستقبل حجوزات جديدة. لا يُمنع من الدخول: يمكنه إكمال حجوزاته القائمة وتسوية مستحقاته. سيصله إشعار بالإيقاف والسبب. (لقطع دخوله نهائياً استخدم الحظر من صفحة المستخدمين.)',
          "Their profile is hidden from patients right away and they can't take new bookings. They keep access: they can finish open bookings and settle what they owe, and they're notified with the reason. (To cut off access entirely, ban them from Users.)",
        ])}
      </span>
      <label className="flex flex-col gap-1.5 text-sm">
        <span className="font-medium">{pick(['السبب (يظهر للمعالج)', 'Reason (shown to the therapist)'])}</span>
        <textarea
          value={reason}
          onChange={(e) => setReason(e.target.value)}
          maxLength={300}
          rows={3}
          dir="auto"
          placeholder={pick(['مثلاً: مستحقات متأخرة، شكوى قيد المراجعة…', 'e.g. overdue commission, a complaint under review…'])}
          className="rounded-control border border-line-strong bg-surface px-2.5 py-2 text-sm outline-none placeholder:text-ink-3 focus:border-accent"
        />
      </label>
    </Dialog>
  );
}

function RateDialog({
  open,
  current,
  rates,
  onClose,
  onConfirm,
}: {
  open: boolean;
  current: number | null;
  rates: { home: number; online: number };
  onClose: () => void;
  onConfirm: (pct: number | null) => void;
}) {
  const { pick } = useLang();
  const [value, setValue] = useState(current != null ? String(current) : '');
  const pct = Number(value);
  const valid = value.trim() !== '' && Number.isInteger(pct) && pct >= 0 && pct <= 100;
  return (
    <Dialog
      open={open}
      onClose={onClose}
      title={pick(['نسبة عمولة خاصة', 'Custom commission rate'])}
      actions={
        <>
          {current != null ? (
            <Button onClick={() => onConfirm(null)} className="me-auto">
              {pick(['العودة لنسبة المنصة', 'Use platform rate'])}
            </Button>
          ) : null}
          <Button onClick={onClose}>{pick(['إلغاء', 'Cancel'])}</Button>
          <Button variant="primary" disabled={!valid} onClick={() => onConfirm(pct)}>
            {pick(['حفظ', 'Save'])}
          </Button>
        </>
      }
    >
      <span className="text-sm leading-relaxed text-ink-2">
        {pick([
          `تحل محل نسبة المنصة (${rates.home}% منزلية، ${rates.online}% عن بُعد) لحجوزات هذا المعالج الجديدة فقط؛ الحجوزات القائمة تحتفظ بنسبتها.`,
          `Replaces the platform rate (${rates.home}% home, ${rates.online}% online) for this therapist's new bookings only; existing bookings keep their rate.`,
        ])}
      </span>
      <label className="flex flex-col gap-1.5 text-sm">
        <span className="font-medium">{pick(['النسبة (%)', 'Rate (%)'])}</span>
        <input
          value={value}
          onChange={(e) => setValue(e.target.value.replace(/[^0-9]/g, '').slice(0, 3))}
          inputMode="numeric"
          dir="ltr"
          className="h-10 w-32 rounded-control border border-line-strong bg-surface px-2.5 text-sm outline-none focus:border-accent"
        />
      </label>
    </Dialog>
  );
}

function WaiveDialog({ entry, onClose, onConfirm }: { entry: Entry | null; onClose: () => void; onConfirm: (entry: Entry, note: string) => void }) {
  const { pick, isAr } = useLang();
  const [note, setNote] = useState('');
  const cur = currency(isAr);
  return (
    <Dialog
      open={entry != null}
      onClose={onClose}
      title={entry ? pick([`إعفاء من ${amount(entry.amount)} ${cur}؟`, `Waive ${amount(entry.amount)} ${cur}?`]) : ''}
      actions={
        <>
          <Button onClick={onClose}>{pick(['إلغاء', 'Cancel'])}</Button>
          <Button variant="primary" disabled={note.trim().length < 2} onClick={() => entry && onConfirm(entry, note.trim())}>
            {pick(['إعفاء', 'Waive'])}
          </Button>
        </>
      }
    >
      <span className="text-sm leading-relaxed text-ink-2">
        {entry
          ? pick([
              `عمولة جلسة ${entry.appointment.patient.name} (${dayMonth(entry.appointment.scheduledAt, true)}) لن تُحسب على المعالج. يمكنك التراجع لاحقاً.`,
              `The commission for ${entry.appointment.patient.name}'s session (${dayMonth(entry.appointment.scheduledAt, false)}) won't be owed. You can undo this later.`,
            ])
          : null}
      </span>
      <label className="flex flex-col gap-1.5 text-sm">
        <span className="font-medium">{pick(['السبب', 'Reason'])}</span>
        <input
          value={note}
          onChange={(e) => setNote(e.target.value)}
          maxLength={300}
          dir="auto"
          placeholder={pick(['مثلاً: جلسة تعويضية، خطأ في التسعير…', 'e.g. make-up session, pricing error…'])}
          className="h-10 rounded-control border border-line-strong bg-surface px-2.5 text-sm outline-none placeholder:text-ink-3 focus:border-accent"
        />
      </label>
    </Dialog>
  );
}
