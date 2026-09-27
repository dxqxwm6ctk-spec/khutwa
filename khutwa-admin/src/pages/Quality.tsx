import { useState } from 'react';
import { IconMoodCheck, IconStarFilled } from '@tabler/icons-react';
import { useLang } from '../i18n/LangContext';
import { useToast } from '../components/ToastContext';
import { useRange, type Range } from '../lib/useRange';
import { useApi } from '../lib/useApi';
import { fetchInsights, fetchSettings, updateSettings } from '../lib/adminApi';
import { bookingRef, dayMonth, int } from '../lib/format';
import { followUpKey, followUpState, openFollowUps, type FollowUpState } from '../lib/followUps';
import { Button, Card, Delta, ErrorBanner, Kpi, KpiStrip, Page, PageHeader, Pill, Segmented, Skeleton } from '../components/ui';
import type { ApiSettings } from '../types';

const rangeDays: Record<Range, number> = { week: 7, month: 30, quarter: 90 };

/** "+0.4" / "−1.2", with a proper minus sign. */
const signed = (n: number, digits = 1) => `${n > 0 ? '+' : n < 0 ? '−' : ''}${Math.abs(n).toFixed(digits)}`;

/**
 * F · Quality: rating, punctuality, returning patients and cancellations;
 * the rating distribution; and ratings of 3 stars or fewer to follow up
 * ("Escalate" / "Handled", shared via the settings store).
 */
export function Quality() {
  const { pick, isAr } = useLang();
  const { showToast } = useToast();
  const { range, setRange } = useRange();
  const { data: insights, loading, error, reload } = useApi(() => fetchInsights(range), [range]);
  const { data: saved } = useApi(fetchSettings);
  // Changes made here, shown at once on top of what the server returned.
  const [edits, setEdits] = useState<ApiSettings>({});
  const settings: ApiSettings = { ...saved, ...edits };

  const q = insights?.quality;
  const done = insights?.kpis.find((k) => k.key === 'done')?.value ?? 0;
  const open = q ? openFollowUps(q.lowReviews, settings) : [];
  const maxCount = Math.max(1, ...(q?.ratingDist ?? []).map((d) => d.count));

  const mark = async (appointmentId: string, state: FollowUpState | '') => {
    const key = followUpKey(appointmentId);
    const prev = settings[key] ?? '';
    setEdits((s) => ({ ...s, [key]: state }));
    try {
      await updateSettings({ [key]: state });
      if (state === 'resolved') {
        showToast(pick(['أُغلقت المتابعة', 'Follow-up closed']), { action: { label: pick(['تراجع', 'Undo']), onClick: () => void mark(appointmentId, prev as FollowUpState | '') } });
      } else if (state === 'escalated') {
        showToast(pick(['صُعّد التقييم للمراجعة', 'Rating escalated for review']));
      }
    } catch {
      setEdits((s) => ({ ...s, [key]: prev }));
      showToast(pick(['تعذّر الحفظ — تحقّق من الاتصال', 'Could not save — check your connection']), { tone: 'error' });
    }
  };

  const pts = (cur: number, prev: number | null) => (prev === null ? null : Math.round((cur - prev) * 10) / 10);
  const onTimeDelta = q ? pts(q.onTimePct, q.onTimePctPrev) : null;
  const cancelDelta = q ? pts(q.cancelPct, q.cancelPctPrev) : null;
  const ratingDelta = q && q.avgRatingPrev ? Math.round((q.avgRating - q.avgRatingPrev) * 100) / 100 : null;
  const dir = (n: number | null) => (!n ? 'flat' : n > 0 ? 'up' : 'down') as 'up' | 'down' | 'flat';
  const sk = <Skeleton className="mt-2 h-7 w-20" />;

  return (
    <Page gap="gap-5">
      <PageHeader title={pick(['الجودة', 'Quality'])} subtitle={pick([`آخر ${rangeDays[range]} يوماً`, `Last ${rangeDays[range]} days`])}>
        <Segmented
          value={range}
          onChange={setRange}
          options={[
            { value: 'week', label: pick(['7 أيام', '7 days']) },
            { value: 'month', label: pick(['30 يوماً', '30 days']) },
            { value: 'quarter', label: pick(['90 يوماً', '90 days']) },
          ]}
        />
      </PageHeader>
      {error ? <ErrorBanner message={error} onRetry={reload} /> : null}

      <KpiStrip>
        <Kpi
          label={pick(['متوسط التقييم', 'Average rating'])}
          value={q ? (q.reviewCount ? q.avgRating.toFixed(1) : '—') : sk}
          foot={
            q ? (
              <Delta dir={dir(ratingDelta)} good={(ratingDelta ?? 0) >= 0} text={ratingDelta === null ? pick(['لا مقارنة', 'No comparison']) : signed(ratingDelta, 2)} suffix={ratingDelta === null ? undefined : pick(['عن الفترة السابقة', 'vs previous period'])} />
            ) : null
          }
        />
        <Kpi
          label={pick(['الوصول في الوقت', 'On-time arrival'])}
          value={q ? (q.arrivedCount ? `${Math.round(q.onTimePct)}%` : '—') : sk}
          foot={
            q ? (
              <Delta
                dir={dir(onTimeDelta)}
                good={(onTimeDelta ?? 0) >= 0}
                text={pick(['خلال 10 دقائق', 'Within 10 min'])}
                suffix={onTimeDelta === null ? undefined : pick([`· ${signed(onTimeDelta)} نقطة`, `· ${signed(onTimeDelta)} pts`])}
              />
            ) : null
          }
        />
        <Kpi
          label={pick(['مرضى عائدون', 'Returning patients'])}
          value={q ? `${Math.round(q.repeatPct)}%` : sk}
          foot={q ? <Delta dir="flat" text={pick(['حجزوا أكثر من جلسة', 'Booked more than one session'])} /> : null}
        />
        <Kpi
          label={pick(['نسبة الإلغاء', 'Cancellation rate'])}
          value={q ? `${q.cancelPct}%` : sk}
          foot={
            q ? (
              <Delta
                dir={dir(cancelDelta)}
                good={(cancelDelta ?? 0) <= 0}
                text={cancelDelta === null ? pick(['لا مقارنة', 'No comparison']) : pick([`${signed(cancelDelta)} نقطة`, `${signed(cancelDelta)} pts`])}
              />
            ) : null
          }
        />
      </KpiStrip>

      <div className="grid items-start gap-5 wide:grid-cols-[minmax(0,1fr)_minmax(0,2fr)]">
        <Card className="flex flex-col gap-3 px-5 py-[18px]">
          <span className="text-base font-semibold">{pick(['توزيع التقييمات', 'Rating distribution'])}</span>
          {loading && !q ? Array.from({ length: 5 }, (_, i) => <Skeleton key={i} className="h-3 w-full" />) : null}
          {(q?.ratingDist ?? []).map((d) => (
            <div key={d.stars} className="grid grid-cols-[36px_1fr_52px] items-center gap-2.5 text-[13px]">
              <span className="flex items-center gap-[3px]">
                {d.stars}
                <IconStarFilled size={12} className="text-clay" />
              </span>
              <span className="flex h-2.5 overflow-hidden rounded-[3px] bg-surface-sunken">
                <span className={d.stars <= 3 ? 'bg-warning-bar' : 'bg-accent'} style={{ width: `${(d.count / maxCount) * 100}%` }} />
              </span>
              <span className="text-ink-2">{int(d.count)}</span>
            </div>
          ))}
          {q ? (
            <span className="border-t border-surface-sunken pt-2.5 text-[13px] text-ink-2">
              {pick([
                `${int(q.reviewCount)} تقييماً${done ? ` · ${Math.round((q.reviewCount / done) * 100)}% من الجلسات المكتملة` : ''}`,
                `${int(q.reviewCount)} ratings${done ? ` · ${Math.round((q.reviewCount / done) * 100)}% of completed sessions` : ''}`,
              ])}
            </span>
          ) : null}
        </Card>

        <Card className="flex flex-col px-5 py-[18px]">
          <div className="flex items-center justify-between gap-3 pb-1.5">
            <span className="text-base font-semibold">
              {pick(['تقييمات للمتابعة', 'Ratings to follow up'])} <span className="text-sm font-normal text-ink-2">{pick(['(3 نجوم أو أقل)', '(3 stars or fewer)'])}</span>
            </span>
            {q ? <span className="text-[13px] text-ink-2">{pick([`${open.length} مفتوحة`, `${open.length} open`])}</span> : null}
          </div>
          {loading && !q ? Array.from({ length: 3 }, (_, i) => <Skeleton key={i} className="my-4 h-10 w-full" />) : null}
          {open.map((r) => {
            const escalated = followUpState(settings, r.appointmentId) === 'escalated';
            return (
              <div key={r.appointmentId} className="flex flex-col gap-3 border-b border-surface-sunken py-3.5 last:border-0 wide:flex-row wide:items-start wide:gap-3.5">
                <div className="flex min-w-0 flex-1 flex-col gap-1">
                  <div className="flex flex-wrap items-center gap-x-2.5 gap-y-1 text-[13px]">
                    <span className="tracking-[1px] text-clay" dir="ltr" aria-label={pick([`${r.stars} من 5`, `${r.stars} of 5`])}>
                      {'★'.repeat(r.stars) + '☆'.repeat(5 - r.stars)}
                    </span>
                    <span className="text-sm font-semibold">{r.patient}</span>
                    <span className="text-ink-3">
                      {pick(['عن', 'about'])} {r.therapist} · {dayMonth(r.createdAt, isAr)}
                    </span>
                    <span dir="ltr" className="font-mono text-xs text-ink-3">
                      {bookingRef(r.appointmentId)}
                    </span>
                    {escalated ? <Pill tone="error">{pick(['مُصعّد', 'Escalated'])}</Pill> : null}
                  </div>
                  <span className="text-sm leading-relaxed">{(isAr ? r.textAr : r.textEn) || r.textAr || r.textEn || pick(['بدون تعليق', 'No comment'])}</span>
                </div>
                <div className="flex shrink-0 gap-2">
                  <Button size={36} disabled={escalated} onClick={() => void mark(r.appointmentId, 'escalated')}>
                    {pick(['تصعيد', 'Escalate'])}
                  </Button>
                  <Button size={36} variant="primary" onClick={() => void mark(r.appointmentId, 'resolved')}>
                    {pick(['تمت المعالجة', 'Handled'])}
                  </Button>
                </div>
              </div>
            );
          })}
          {q && open.length === 0 ? (
            <div className="mt-1 flex items-center gap-2.5 rounded-[10px] border border-dashed border-line-strong p-3.5 text-sm text-ink-2">
              <IconMoodCheck size={20} stroke={1.8} className="shrink-0" />
              {pick(['لا تقييمات منخفضة تحتاج متابعة. نعلمك عند وصول أي تقييم 3 نجوم أو أقل.', 'No low ratings to follow up. Any rating of 3 stars or fewer will show up here.'])}
            </div>
          ) : null}
        </Card>
      </div>
    </Page>
  );
}
