import { useState } from 'react';
import { Link } from 'react-router-dom';
import { IconArrowLeft, IconArrowRight, IconChevronDown, IconReceipt } from '@tabler/icons-react';
import { useLang } from '../i18n/LangContext';
import { useToast } from '../components/ToastContext';
import { useApi } from '../lib/useApi';
import { fetchFinance, fetchSettings, settleCommission } from '../lib/adminApi';
import { amount, currency, dayMonth, dayOffset, int, monthYear, recentMonths, relativeDay } from '../lib/format';
import { Button, Card, EmptyState, ErrorBanner, Kpi, KpiStrip, Page, PageHeader, Pill, Skeleton } from '../components/ui';

const LEDGER_STEP = 12;

/**
 * E · Finance & commissions. Patients pay therapists in cash, so money flows
 * therapist → Khutwa: each completed session leaves the therapist owing the
 * commission until an admin marks it received.
 */
export function Finance() {
  const { pick, isAr } = useLang();
  const { showToast } = useToast();
  const months = recentMonths(12);
  const [month, setMonth] = useState(months[0]);
  const { data: finance, loading, error, reload } = useApi(() => fetchFinance(month), [month]);
  const { data: settings } = useApi(fetchSettings);
  // Same defaults as backend src/config/settings.service.ts.
  const rates = settings && { home: settings.commission_home_pct ?? '22', online: settings.commission_online_pct ?? '15' };
  const [settling, setSettling] = useState<string | null>(null);
  const [shown, setShown] = useState(LEDGER_STEP);

  const cur = currency(isAr);
  const therapists = finance?.therapists ?? [];
  const owing = therapists.filter((t) => t.owed > 0);
  const late = owing.filter((t) => t.overdue > 0);
  const lastSettled = (finance?.recent ?? [])
    .map((c) => c.settledAt)
    .filter((d): d is string => !!d)
    .sort()
    .pop();
  const period = finance?.period;
  const ledger = finance?.recent ?? [];

  const settle = async (id: string, value: number) => {
    setSettling(id);
    try {
      await settleCommission(id);
      showToast(pick([`سُجّل استلام ${amount(value)} ${cur}`, `Recorded ${amount(value)} ${cur} received`]));
      reload();
    } catch (e) {
      showToast(e instanceof Error ? e.message : pick(['تعذّر الحفظ', 'Could not save']), { tone: 'error' });
    } finally {
      setSettling(null);
    }
  };

  const Arrow = isAr ? IconArrowLeft : IconArrowRight;
  const cols = 'grid-cols-[64px_minmax(0,1.2fr)_64px_104px_120px] wide:grid-cols-[68px_minmax(0,1.2fr)_minmax(0,1fr)_60px_64px_56px_84px_124px]';

  return (
    <Page gap="gap-5">
      <PageHeader title={pick(['المالية والعمولات', 'Finance & commissions'])} subtitle={pick(['العمولات المستحقة والمستلمة من المعالجين', 'Commission owed and received from therapists'])}>
        <label className="relative flex h-10 cursor-pointer items-center gap-1.5 whitespace-nowrap rounded-control border border-line-strong bg-surface px-3.5 text-sm">
          {monthYear(month, isAr)}
          <IconChevronDown size={16} stroke={1.8} />
          <select value={month} onChange={(e) => setMonth(e.target.value)} aria-label={pick(['الشهر', 'Month'])} className="absolute inset-0 cursor-pointer opacity-0">
            {months.map((m) => (
              <option key={m} value={m}>
                {monthYear(m, isAr)}
              </option>
            ))}
          </select>
        </label>
      </PageHeader>
      {error ? <ErrorBanner message={error} onRetry={reload} /> : null}

      <KpiStrip>
        <Kpi
          label={pick(['قيمة الجلسات المحصّلة نقداً', 'Session value collected in cash'])}
          value={period ? int(period.collected) : <Skeleton className="mt-2 h-7 w-24" />}
          unit={period ? cur : undefined}
          foot={<span className="text-[13px] text-ink-3">{pick([`${period?.sessions ?? 0} جلسة مكتملة · عمولتها ${amount(period?.commission ?? 0)} ${cur}`, `${period?.sessions ?? 0} completed sessions · ${amount(period?.commission ?? 0)} ${cur} commission`])}</span>}
        />
        <Kpi
          label={pick(['عمولة مستحقة الآن', 'Commission owed now'])}
          value={finance ? <span className="text-warning">{amount(finance.totals.owedAmount)}</span> : <Skeleton className="mt-2 h-7 w-24" />}
          unit={finance ? cur : undefined}
          foot={
            <span className="text-[13px] text-ink-3">
              {pick([
                `${owing.length} معالجين · ${late.length} متأخرين · المهلة ${finance?.dueDays ?? '—'} يوماً`,
                `${owing.length} therapists · ${late.length} overdue · due after ${finance?.dueDays ?? '—'} days`,
              ])}
            </span>
          }
        />
        <Kpi
          label={pick(['عمولة مستلمة هذا الشهر', 'Commission received this month'])}
          value={period ? amount(period.received) : <Skeleton className="mt-2 h-7 w-24" />}
          unit={finance ? cur : undefined}
          foot={
            <span className="text-[13px] text-ink-3">
              {lastSettled ? pick([`آخر استلام: ${relativeDay(lastSettled, true)}`, `Last received: ${relativeDay(lastSettled, false)}`]) : pick(['لا استلامات بعد', 'Nothing received yet'])}
            </span>
          }
        />
        <div className="flex flex-col gap-2 bg-surface-alt px-5 py-[18px]">
          <span className="text-[13px] text-ink-2">{pick(['نسب العمولة الحالية', 'Current commission rates'])}</span>
          <div className="flex gap-[18px]">
            <span className="flex flex-col">
              <span className="text-[22px] font-semibold">{rates ? `${rates.home}%` : '—'}</span>
              <span className="text-xs text-ink-3">{pick(['زيارة منزلية', 'Home visit'])}</span>
            </span>
            <span className="flex flex-col">
              <span className="text-[22px] font-semibold">{rates ? `${rates.online}%` : '—'}</span>
              <span className="text-xs text-ink-3">{pick(['عبر الإنترنت', 'Online'])}</span>
            </span>
          </div>
          <Link to="/settings" className="flex items-center gap-1 text-[13px] font-medium text-accent hover:text-accent-strong">
            {pick(['تغيير من الإعدادات', 'Change in Settings'])}
            <Arrow size={14} stroke={2} />
          </Link>
        </div>
      </KpiStrip>

      <div className="grid items-start gap-5 wide:grid-cols-[minmax(0,1fr)_minmax(0,2.2fr)]">
        <Card className="flex flex-col px-[18px] py-4">
          <span className="pb-2 text-base font-semibold">{pick(['الرصيد حسب المعالج', 'Balance by therapist'])}</span>
          {loading && !finance ? Array.from({ length: 5 }, (_, i) => <Skeleton key={i} className="my-2.5 h-3.5 w-full" />) : null}
          {finance && therapists.length === 0 ? <span className="py-6 text-center text-sm text-ink-2">{pick(['لا جلسات مكتملة بعد', 'No completed sessions yet'])}</span> : null}
          {therapists.map((t) => {
            const overdue = t.overdue > 0;
            const daysLate = t.nextDueAt ? -dayOffset(t.nextDueAt) : 0;
            return (
              <Link
                key={t.therapistId}
                to={`/therapists/${t.therapistId}`}
                className="-mx-2 flex items-center gap-2.5 rounded-control border-b border-surface-sunken px-2 py-[9px] text-sm last:border-0 hover:bg-surface-alt"
              >
                <span className="min-w-0 flex-1 truncate">{t.name}</span>
                <span className={`whitespace-nowrap text-xs ${overdue ? 'text-error' : 'text-ink-3'}`}>
                  {t.owed === 0
                    ? pick(['لا مستحقات', 'Nothing owed'])
                    : overdue
                      ? pick([`متأخرة ${daysLate} يوماً`, `${daysLate} days overdue`])
                      : t.nextDueAt
                        ? pick([`تستحق ${dayMonth(t.nextDueAt, true)}`, `Due ${dayMonth(t.nextDueAt, false)}`])
                        : pick([`${t.owedCount} جلسة`, `${t.owedCount} sessions`])}
                </span>
                <span className="w-16 text-end font-semibold">{amount(t.owed)}</span>
              </Link>
            );
          })}
        </Card>

        <Card className="overflow-hidden">
          <div className="flex items-center justify-between px-[18px] py-3.5">
            <span className="text-base font-semibold">{pick(['سجل الجلسات المكتملة', 'Completed sessions ledger'])}</span>
            {ledger.length ? <span className="text-[13px] text-ink-2">{pick([`${ledger.length} جلسة`, `${ledger.length} sessions`])}</span> : null}
          </div>
          <div className={`grid ${cols} gap-2.5 border-y border-line bg-surface-alt px-[18px] py-[9px] text-xs font-medium text-ink-2`}>
            <span>{pick(['التاريخ', 'Date'])}</span>
            <span>{pick(['المعالج', 'Therapist'])}</span>
            <span className="hidden wide:block">{pick(['المريض', 'Patient'])}</span>
            <span className="hidden wide:block">{pick(['الرسوم', 'Fee'])}</span>
            <span>{pick(['العمولة', 'Commission'])}</span>
            <span className="hidden wide:block">{pick(['متأخر', 'Late fee'])}</span>
            <span>{pick(['الحالة', 'Status'])}</span>
            <span />
          </div>
          {loading && !finance ? Array.from({ length: 6 }, (_, i) => <Skeleton key={i} className="mx-[18px] my-3.5 h-3" />) : null}
          {finance && ledger.length === 0 ? <EmptyState icon={IconReceipt} title={pick(['لا جلسات مكتملة في هذا الشهر', 'No completed sessions this month'])} /> : null}
          {ledger.slice(0, shown).map((c) => {
            const received = c.status === 'SETTLED';
            const waived = c.status === 'WAIVED';
            return (
              <div key={c.id} className={`grid ${cols} items-center gap-2.5 border-b border-surface-sunken px-[18px] py-[9px] text-sm`}>
                <span className="text-ink-2">{dayMonth(c.appointment.scheduledAt, isAr)}</span>
                <Link to={`/therapists/${c.therapist.userId}`} className="truncate hover:text-accent">
                  {c.therapist.user.name}
                </Link>
                <span className="hidden truncate wide:block">{c.appointment.patient.name}</span>
                <span className="hidden wide:block">{amount(c.baseAmount)}</span>
                <span className="font-semibold" title={`${c.pct}%`}>
                  {amount(c.amount)}
                </span>
                <span className="hidden text-xs text-ink-2 wide:block">{c.lateFees ? amount(c.lateFees) : '—'}</span>
                <span>
                  <Pill tone={received ? 'accent' : waived ? 'neutral' : 'warning'}>
                    {received ? pick(['مستلمة', 'Received']) : waived ? pick(['معفاة', 'Waived']) : pick(['مستحقة', 'Owed'])}
                  </Pill>
                </span>
                {received || waived ? (
                  <span />
                ) : (
                  <Button size={32} disabled={settling === c.id} onClick={() => void settle(c.id, c.amount)}>
                    {pick(['تحديد كمستلم', 'Mark received'])}
                  </Button>
                )}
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
      </div>
    </Page>
  );
}
