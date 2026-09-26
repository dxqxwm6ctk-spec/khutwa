import { Link } from 'react-router-dom';
import {
  IconCertificate,
  IconChartBar,
  IconChevronRight,
  IconClockDollar,
  IconDownload,
  IconIdBadge2,
  IconMoodCheck,
  IconStar,
  IconStarFilled,
  IconUserPlus,
  IconUserQuestion,
  type Icon,
} from '@tabler/icons-react';
import { useLang } from '../i18n/LangContext';
import { useRange, type Range } from '../lib/useRange';
import { useApi } from '../lib/useApi';
import { fetchInsights } from '../lib/adminApi';
import { amount, currency, dayMonth, int, initialsOf } from '../lib/format';
import { Avatar, Button, Card, CardTitle, Delta, EmptyState, ErrorBanner, Kpi, KpiStrip, Page, PageHeader, Segmented, Skeleton } from '../components/ui';
import type { ApiInsights } from '../types';

/** Districts under this fill rate are flagged as needing more therapists. */
const LOW_FILL_PCT = 60;

const rangeDays: Record<Range, number> = { week: 7, month: 30, quarter: 90 };

/** 1, 2 or 5 × 10^n, so the axis reads 0/20/40/60 rather than 0/17/34/51. */
function niceStep(raw: number): number {
  if (raw <= 1) return 1;
  const pow = 10 ** Math.floor(Math.log10(raw));
  const f = raw / pow;
  return (f <= 1 ? 1 : f <= 2 ? 2 : f <= 5 ? 5 : 10) * pow;
}

function downloadCsv(insights: ApiInsights, range: Range) {
  const kpi = (key: string) => insights.kpis.find((k) => k.key === key)?.value ?? 0;
  const lines = [
    ['metric', 'value'],
    ['bookings', kpi('bookings')],
    ['completed_sessions', kpi('done')],
    ['session_value_jod', kpi('gmv')],
    ['commission_jod', kpi('commission')],
    [],
    ['period_start', 'completed', 'cancelled_or_declined'],
    ...insights.chart.map((c) => [c.start.slice(0, 10), c.done, c.lost]),
    [],
    ['district', 'requests', 'fill_pct'],
    ...insights.areas.map((a) => [a.name[1], a.requests, a.fillPct]),
  ];
  const csv = lines.map((l) => l.map((v) => `"${String(v).replace(/"/g, '""')}"`).join(',')).join('\n');
  const url = URL.createObjectURL(new Blob(['﻿' + csv], { type: 'text/csv;charset=utf-8' }));
  const a = document.createElement('a');
  a.href = url;
  a.download = `khutwa-overview-${range}-${new Date().toISOString().slice(0, 10)}.csv`;
  a.click();
  URL.revokeObjectURL(url);
}

/** B · Overview: KPIs, daily bookings, district coverage, what needs action, top therapists. */
export function Overview() {
  const { pick, isAr } = useLang();
  const { range, setRange } = useRange();
  const { data: insights, loading, error, reload } = useApi(() => fetchInsights(range), [range]);
  const days = rangeDays[range];

  const kpis: { key: string; label: [string, string]; money?: boolean }[] = [
    { key: 'bookings', label: ['الحجوزات', 'Bookings'] },
    { key: 'done', label: ['جلسات مكتملة', 'Completed sessions'] },
    { key: 'gmv', label: ['قيمة الجلسات', 'Session value'], money: true },
    { key: 'commission', label: ['العمولة', 'Commission'], money: true },
  ];

  return (
    <Page>
      <PageHeader
        title={pick(['نظرة عامة', 'Overview'])}
        subtitle={pick([`آخر ${days} يوماً · مقارنة بالـ${days} يوماً السابقة`, `Last ${days} days · vs the ${days} days before`])}
      >
        <Segmented
          value={range}
          onChange={setRange}
          options={[
            { value: 'week', label: pick(['7 أيام', '7 days']) },
            { value: 'month', label: pick(['30 يوماً', '30 days']) },
            { value: 'quarter', label: pick(['90 يوماً', '90 days']) },
          ]}
        />
        <Button icon={IconDownload} disabled={!insights} onClick={() => insights && downloadCsv(insights, range)}>
          {pick(['تصدير CSV', 'Export CSV'])}
        </Button>
      </PageHeader>

      {error ? <ErrorBanner message={error} onRetry={reload} /> : null}

      <KpiStrip>
        {kpis.map((k) => {
          const v = insights?.kpis.find((x) => x.key === k.key);
          return (
            <Kpi
              key={k.key}
              label={pick(k.label)}
              value={v ? int(v.value) : <Skeleton className="mt-2 h-7 w-24" />}
              unit={v && k.money ? currency(isAr) : undefined}
              foot={
                v ? (
                  <Delta
                    dir={v.trendPct > 0 ? 'up' : v.trendPct < 0 ? 'down' : 'flat'}
                    good={v.trendPct >= 0}
                    text={`${v.trendPct > 0 ? '+' : ''}${v.trendPct}%`}
                    suffix={pick(['عن الفترة السابقة', 'vs previous period'])}
                  />
                ) : (
                  <Skeleton className="h-3.5 w-32" />
                )
              }
            />
          );
        })}
      </KpiStrip>

      <div className="grid gap-5 wide:grid-cols-[minmax(0,1.7fr)_minmax(0,1fr)]">
        <DailyChart chart={insights?.chart} loading={loading && !insights} range={range} />
        <Coverage areas={insights?.areas} loading={loading && !insights} />
      </div>

      <div className="grid gap-5 wide:grid-cols-2">
        <NeedsAction alerts={insights?.alerts} loading={loading && !insights} />
        <TopPerformers leaders={insights?.leaders} loading={loading && !insights} />
      </div>
    </Page>
  );
}

function DailyChart({ chart, loading, range }: { chart?: ApiInsights['chart']; loading: boolean; range: Range }) {
  const { pick, isAr } = useLang();
  const max = Math.max(0, ...(chart ?? []).map((c) => c.done + c.lost));
  const step = niceStep(max / 3);
  const top = step * 3;
  const ticks = [3, 2, 1, 0].map((i) => i * step);
  const labelAt = chart && chart.length > 1 ? [0, Math.round((chart.length - 1) / 3), Math.round(((chart.length - 1) * 2) / 3), chart.length - 1] : [];

  return (
    <Card className="flex flex-col gap-3.5 px-5 py-[18px]">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <span className="text-base font-semibold">{range === 'quarter' ? pick(['الحجوزات (كل 3 أيام)', 'Bookings (3-day bars)']) : pick(['الحجوزات اليومية', 'Daily bookings'])}</span>
        <div className="flex gap-3.5 text-[13px] text-ink-2">
          <span className="flex items-center gap-1.5">
            <span className="h-2.5 w-2.5 rounded-[2px] bg-accent" />
            {pick(['مكتملة', 'Completed'])}
          </span>
          <span className="flex items-center gap-1.5">
            <span className="h-2.5 w-2.5 rounded-[2px] bg-chart-cancelled" />
            {pick(['ملغاة', 'Cancelled'])}
          </span>
        </div>
      </div>
      {loading ? (
        <Skeleton className="h-[220px] w-full" />
      ) : !chart || max === 0 ? (
        <EmptyState icon={IconChartBar} title={pick(['لا حجوزات في هذه الفترة', 'No bookings in this period'])} />
      ) : (
        <div className="flex h-[220px] gap-2.5">
          <div className="flex flex-col justify-between pb-5 text-[11px] text-ink-3">
            {ticks.map((t) => (
              <span key={t}>{t}</span>
            ))}
          </div>
          <div className="flex min-w-0 flex-1 flex-col gap-1.5">
            <div
              className="flex flex-1 items-end gap-[3px] border-b border-line-strong wide:gap-[5px]"
              style={{ backgroundImage: 'linear-gradient(to top, var(--color-surface-sunken) 1px, transparent 1px)', backgroundSize: '100% 33.333%' }}
            >
              {chart.map((c) => (
                <div
                  key={c.start}
                  className="flex h-full flex-1 flex-col justify-end gap-px"
                  title={`${dayMonth(c.start, isAr)} · ${pick(['مكتملة', 'Completed'])} ${c.done} · ${pick(['ملغاة', 'Cancelled'])} ${c.lost}`}
                >
                  {c.lost ? <span className="rounded-t-[2px] bg-chart-cancelled" style={{ height: `${(c.lost / top) * 100}%` }} /> : null}
                  {c.done ? <span className={`bg-accent ${c.lost ? '' : 'rounded-t-[2px]'}`} style={{ height: `${(c.done / top) * 100}%` }} /> : null}
                </div>
              ))}
            </div>
            <div className="flex justify-between text-[11px] text-ink-3">
              {labelAt.map((i) => (
                <span key={i}>{dayMonth(chart[i].start, isAr)}</span>
              ))}
            </div>
          </div>
        </div>
      )}
    </Card>
  );
}

function Coverage({ areas, loading }: { areas?: ApiInsights['areas']; loading: boolean }) {
  const { pick } = useLang();
  const low = (areas ?? []).filter((a) => a.fillPct < LOW_FILL_PCT);
  return (
    <Card className="flex flex-col gap-3 px-5 py-[18px]">
      <CardTitle aside={<span className="text-xs text-ink-3">{pick(['نسبة الطلبات المُلبّاة', 'Share of requests filled'])}</span>}>
        {pick(['تغطية المناطق', 'District coverage'])}
      </CardTitle>
      {loading
        ? Array.from({ length: 6 }, (_, i) => <Skeleton key={i} className="h-3.5 w-full" />)
        : null}
      {!loading && areas?.length === 0 ? (
        <span className="py-6 text-center text-sm text-ink-2">{pick(['لا طلبات في هذه الفترة', 'No requests in this period'])}</span>
      ) : null}
      {(areas ?? []).map((a) => {
        const isLow = a.fillPct < LOW_FILL_PCT;
        return (
          <div key={a.name[1]} className="grid grid-cols-[80px_1fr_42px] items-center gap-2.5 text-[13px]" title={pick([`${a.requests} طلب`, `${a.requests} requests`])}>
            <span className={`truncate ${isLow ? 'font-semibold' : ''}`}>{pick(a.name)}</span>
            <span className="flex h-2 overflow-hidden rounded-[4px] bg-surface-sunken">
              <span className={isLow ? 'bg-warning-bar' : 'bg-accent'} style={{ width: `${a.fillPct}%` }} />
            </span>
            <span className={`font-semibold ${isLow ? 'text-warning' : ''}`}>{Math.round(a.fillPct)}%</span>
          </div>
        );
      })}
      {low.length ? (
        <div className="flex gap-2 rounded-control bg-warning-soft px-3 py-2.5 text-[13px] leading-normal text-warning-ink">
          <IconUserPlus size={18} stroke={1.8} className="shrink-0" />
          <span>
            {pick([
              `${low.map((a) => a.name[0]).join(' و')} ${low.length > 1 ? 'تحتاج' : 'تحتاج'} معالجين إضافيين (أقل من ${LOW_FILL_PCT}%).`,
              `${low.map((a) => a.name[1]).join(', ')} need${low.length > 1 ? '' : 's'} more therapists (under ${LOW_FILL_PCT}%).`,
            ])}
          </span>
        </div>
      ) : null}
    </Card>
  );
}

function NeedsAction({ alerts, loading }: { alerts?: ApiInsights['alerts']; loading: boolean }) {
  const { pick, isAr } = useLang();
  const rows = (alerts ?? []).map((a) => {
    const tone = a.hot ? 'error' : 'warning';
    const base = { tone, n: a.count };
    switch (a.kind) {
      case 'unfilled':
        return { ...base, icon: IconUserQuestion, to: '/ops', title: pick(['طلبات لم تُلبَّ', 'Unfilled requests']), sub: pick([`أقدمها منذ ${a.oldestMinutes} دقيقة دون معالج`, `Oldest waiting ${a.oldestMinutes} min for a therapist`]) };
      case 'verification':
        return { ...base, icon: IconIdBadge2, to: '/verify', title: pick(['تحقق بانتظار المراجعة', 'Verifications waiting']), sub: pick(['طلبات انضمام معالجين', 'Therapist applications']) };
      case 'commissions':
        return { ...base, icon: IconClockDollar, to: '/finance', title: pick(['عمولات مستحقة', 'Commission owed']), sub: pick([`${a.count} جلسة · ${amount(a.amount)} ${currency(true)}`, `${a.count} sessions · ${amount(a.amount)} ${currency(false)}`]) };
      case 'licence':
        return { ...base, icon: IconCertificate, to: '/verify', title: pick(['تراخيص منتهية', 'Expired licences']), sub: a.names.join(isAr ? '، ' : ', ') };
      case 'lowReviews':
        return { ...base, icon: IconStar, to: '/quality', title: pick(['تقييمات منخفضة', 'Low ratings']), sub: pick(['نجمتان أو أقل في هذه الفترة', 'Two stars or fewer this period']) };
    }
  }) as { tone: 'error' | 'warning'; n: number; icon: Icon; to: string; title: string; sub: string }[];

  return (
    <Card className="flex flex-col px-5 py-[18px]">
      <span className="pb-1.5 text-base font-semibold">{pick(['يحتاج إجراء', 'Needs action'])}</span>
      {loading ? Array.from({ length: 3 }, (_, i) => <Skeleton key={i} className="my-3 h-9 w-full" />) : null}
      {!loading && rows.length === 0 ? <EmptyState icon={IconMoodCheck} title={pick(['لا شيء يحتاج إجراء الآن', 'Nothing needs action right now'])} /> : null}
      {rows.map((r) => (
        <Link key={r.title} to={r.to} className="flex items-center gap-3 border-b border-surface-sunken py-3 text-ink last:border-0 hover:bg-surface-alt">
          <span className={`flex h-9 w-9 shrink-0 items-center justify-center rounded-control ${r.tone === 'error' ? 'bg-error-soft text-error' : 'bg-warning-soft text-warning'}`}>
            <r.icon size={19} stroke={1.8} />
          </span>
          <span className="flex min-w-0 flex-1 flex-col gap-px">
            <span className="text-sm font-semibold">{r.title}</span>
            <span className="truncate text-[13px] text-ink-2">{r.sub}</span>
          </span>
          <span className="text-xl font-semibold">{r.n}</span>
          <IconChevronRight size={18} stroke={1.8} className="text-ink-3 rtl:-scale-x-100" />
        </Link>
      ))}
    </Card>
  );
}

function TopPerformers({ leaders, loading }: { leaders?: ApiInsights['leaders']; loading: boolean }) {
  const { pick } = useLang();
  const cols = 'grid grid-cols-[minmax(0,1fr)_60px_60px_64px] gap-2.5';
  return (
    <Card className="flex flex-col px-5 py-[18px]">
      <span className="pb-1.5 text-base font-semibold">{pick(['الأفضل أداءً', 'Top performers'])}</span>
      <div className={`${cols} border-b border-line py-1.5 text-xs text-ink-3`}>
        <span>{pick(['المعالج', 'Therapist'])}</span>
        <span>{pick(['جلسات', 'Sessions'])}</span>
        <span>{pick(['التقييم', 'Rating'])}</span>
        <span>{pick(['في الوقت', 'On time'])}</span>
      </div>
      {loading ? Array.from({ length: 4 }, (_, i) => <Skeleton key={i} className="my-3 h-4 w-full" />) : null}
      {!loading && leaders?.length === 0 ? (
        <span className="py-8 text-center text-sm text-ink-2">{pick(['لا جلسات مكتملة في هذه الفترة', 'No completed sessions in this period'])}</span>
      ) : null}
      {(leaders ?? []).map((l) => (
        <div key={l.name} className={`${cols} items-center border-b border-surface-sunken py-[9px] text-sm last:border-0`}>
          <span className="flex min-w-0 items-center gap-2">
            <Avatar initials={initialsOf(l.name)} />
            <span className="truncate">{l.name}</span>
          </span>
          <span>{l.sessions}</span>
          <span className="flex items-center gap-1">
            <IconStarFilled size={12} className="text-clay" />
            {l.rating.toFixed(1)}
          </span>
          <span>{l.onTimePct === null ? '—' : `${Math.round(l.onTimePct)}%`}</span>
        </div>
      ))}
    </Card>
  );
}
