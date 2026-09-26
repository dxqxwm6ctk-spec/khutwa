import { useNavigate } from 'react-router-dom';
import { useLang } from '../i18n/LangContext';
import { PageHeader } from '../components/PageHeader';
import { useRange } from '../lib/useRange';
import { useApi } from '../lib/useApi';
import { fetchInsights } from '../lib/adminApi';
import { mapInsightsToAlerts, mapInsightsToKpis } from '../lib/mappers';

/** Areas under this fill rate are called out below the coverage bars. */
const LOW_FILL_PCT = 60;

export function Overview() {
  const { t, pick, num, money, kmoney, pct, lang } = useLang();
  const { range, setRange } = useRange();
  const navigate = useNavigate();
  const { data: insights, loading, error } = useApi(() => fetchInsights(range), [range]);
  const kpis = insights ? mapInsightsToKpis(insights) : [];
  const alerts = insights ? mapInsightsToAlerts(insights) : [];
  const chart = insights?.chart ?? [];
  const areas = insights?.areas ?? [];
  const leaders = insights?.leaders ?? [];
  const lowAreas = areas.filter((a) => a.fillPct < LOW_FILL_PCT);
  const dayLabel = (iso: string) =>
    new Date(iso).toLocaleDateString(lang === 'ar' ? 'ar-JO' : 'en-GB', { day: 'numeric', month: range === 'week' ? undefined : 'numeric' });

  return (
    <div className="animate-scIn flex flex-1 min-h-0 flex-col">
      <PageHeader title={t('titleOverview')} subtitle={t('subOverview')} range={range} onRangeChange={setRange} />
      <div className="flex-1 min-h-0 overflow-y-auto px-[30px] pt-[26px] pb-10">
        <div className="flex flex-col gap-[22px]">
          {loading ? <div className="text-sm text-[#6B807C]">Loading…</div> : null}
          {error ? <div className="rounded-xl bg-[#FBEEEC] px-3 py-2 text-[12.5px] text-[#B3392F]">{error}</div> : null}
          <div className="grid grid-cols-4 gap-4">
            {kpis.map((k) => {
              const up = k.trendPct >= 0;
              const value =
                k.kind === 'kmoney' ? kmoney(k.value) : k.kind === 'money' ? money(k.value) : k.kind === 'pct' ? pct(k.value) : num(k.value);
              const trendLabel = `${up ? '+' : '−'}${num(Math.abs(k.trendPct))}${pct(0).slice(-1)}`;
              return (
                <div key={pick(k.label)} className="flex flex-col gap-[13px] rounded-[20px] border border-[#E8E0D5] bg-white p-[19px]">
                  <div className="flex items-center justify-between gap-2">
                    <div className="text-[12.5px] text-[#6B807C]">{pick(k.label)}</div>
                    <div
                      className="rounded-full px-[9px] py-1 text-[11px] font-semibold"
                      style={{ background: up ? '#EDF3EF' : '#F8E7DB', color: up ? '#2F7D5D' : '#C7622F' }}
                    >
                      {trendLabel}
                    </div>
                  </div>
                  <div className="text-[29px] font-semibold leading-none tracking-[-.8px]">{value}</div>
                  <div className="flex h-[34px] items-end gap-[3px]">
                    {k.spark.map((h, i) => (
                      <div
                        key={i}
                        className="flex-1 rounded-[3px]"
                        style={{
                          height: `${h}%`,
                          background: i === k.spark.length - 1 ? (up ? '#0E5F55' : '#C7622F') : '#EFE9DE',
                        }}
                      />
                    ))}
                  </div>
                  <div className="text-[11.5px] font-light text-[#93A29F]">{pick(k.foot)}</div>
                </div>
              );
            })}
          </div>

          <div className="grid grid-cols-[1.55fr_1fr] gap-[18px]">
            <div className="flex flex-col gap-[19px] rounded-[22px] border border-[#E8E0D5] bg-white p-[21px]">
              <div className="flex items-start justify-between gap-[14px]">
                <div className="flex flex-col gap-1">
                  <div className="text-[16.5px] font-semibold">{t('bookingsChart')}</div>
                  <div className="text-[12.5px] font-light text-[#6B807C]">
                    {pick(range === 'week' ? ['آخر ٧ أيام', 'Last 7 days'] : range === 'month' ? ['آخر ٣٠ يوماً', 'Last 30 days'] : ['آخر ٩٠ يوماً', 'Last 90 days'])}
                  </div>
                </div>
                <div className="flex gap-[14px]">
                  <div className="flex items-center gap-[7px]">
                    <div className="h-[9px] w-[9px] rounded-[3px]" style={{ background: '#0E5F55' }} />
                    <span className="text-[11.5px] text-[#6B807C]">{t('legendDone')}</span>
                  </div>
                  <div className="flex items-center gap-[7px]">
                    <div className="h-[9px] w-[9px] rounded-[3px]" style={{ background: '#EFD3C0' }} />
                    <span className="text-[11.5px] text-[#6B807C]">{t('legendCancel')}</span>
                  </div>
                </div>
              </div>
              <div className="flex h-[190px] items-end gap-[10px] pt-1">
                {chart.map((c, i) => (
                  <div key={i} className="flex h-full flex-1 flex-col items-center gap-2">
                    <div className="flex w-full flex-1 flex-col justify-end gap-[3px]">
                      <div
                        className="w-full rounded-t-[5px]"
                        style={{ height: `${c.doneH}%`, background: '#0E5F55' }}
                        title={`${t('legendDone')} ${num(c.done)}`}
                      />
                      <div
                        className="w-full rounded-b-[5px]"
                        style={{ height: `${c.lostH}%`, background: '#EFD3C0' }}
                        title={`${t('legendCancel')} ${num(c.lost)}`}
                      />
                    </div>
                    <div className="text-[10.5px] text-[#93A29F]">{dayLabel(c.start)}</div>
                  </div>
                ))}
              </div>
            </div>

            <div className="flex flex-col gap-4 rounded-[22px] border border-[#E8E0D5] bg-white p-[21px]">
              <div className="flex flex-col gap-1">
                <div className="text-[16.5px] font-semibold">{t('districts')}</div>
                <div className="text-[12.5px] font-light text-[#6B807C]">{t('districtsSub')}</div>
              </div>
              <div className="flex flex-col gap-[13px]">
                {areas.length === 0 ? (
                  <div className="text-[12.5px] font-light text-[#93A29F]">{pick(['لا توجد طلبات في هذه الفترة', 'No requests in this period'])}</div>
                ) : null}
                {areas.map((d) => {
                  const color = d.fillPct >= 80 ? '#0E5F55' : d.fillPct >= LOW_FILL_PCT ? '#9A7B1F' : '#C7622F';
                  return (
                    <div key={pick(d.name)} className="flex flex-col gap-[7px]">
                      <div className="flex items-baseline justify-between gap-[10px]">
                        <span className="text-[13.5px] font-medium">{pick(d.name)}</span>
                        <span className="text-xs text-[#93A29F]">
                          {pct(d.fillPct)} · {num(d.requests)} {pick(['طلب', 'requests'])}
                        </span>
                      </div>
                      <div className="h-[7px] overflow-hidden rounded-full bg-[#F1EBE1]">
                        <div className="h-full rounded-full" style={{ width: `${d.fillPct}%`, background: color }} />
                      </div>
                    </div>
                  );
                })}
              </div>
              {lowAreas.length ? (
              <div className="flex gap-[10px] rounded-2xl border border-[#EFD3C0] bg-[#F8E7DB] p-[13px]">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#C7622F" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className="mt-[1px] shrink-0">
                  <path d="M12 3l9 16H3l9-16z" />
                  <path d="M12 9v5M12 17v.01" />
                </svg>
                <div className="text-xs font-light leading-[1.65] text-[#7A3A17]">
                  {lowAreas.map((a) => pick(a.name)).join(pick(['، ', ', ']))}{' '}
                  {pick([`أقل من ${num(LOW_FILL_PCT)}٪ تلبية — تحتاج أخصائيين إضافيين.`, `under ${LOW_FILL_PCT}% fill — more therapists needed there.`])}
                </div>
              </div>
              ) : null}
            </div>
          </div>

          <div className="grid grid-cols-2 gap-[18px]">
            <div className="flex flex-col gap-4 rounded-[22px] border border-[#E8E0D5] bg-white p-[21px]">
              <div className="flex items-center justify-between gap-3">
                <div className="text-[16.5px] font-semibold">{t('needsAction')}</div>
                <button onClick={() => navigate('/ops')} className="text-[12.5px] font-semibold text-[#0E5F55]">
                  {t('viewAll')}
                </button>
              </div>
              <div className="flex flex-col gap-[10px]">
                {alerts.length === 0 ? (
                  <div className="text-[12.5px] font-light text-[#93A29F]">{pick(['لا شيء يحتاج تدخّلاً الآن', 'Nothing needs attention right now'])}</div>
                ) : null}
                {alerts.map((a) => (
                  <div
                    key={pick(a.title)}
                    className="flex items-center gap-3 rounded-[17px] border p-[14px]"
                    style={{ background: a.hot ? '#fff' : '#FBF8F3', borderColor: a.hot ? '#EFD3C0' : '#E8E0D5' }}
                  >
                    <div
                      className="flex h-[34px] w-[34px] shrink-0 items-center justify-center rounded-[11px] text-[13px] font-semibold"
                      style={{ background: a.hot ? '#F8E7DB' : '#EFE9DE', color: a.hot ? '#C7622F' : '#93A29F' }}
                    >
                      {pick(a.glyph)}
                    </div>
                    <div className="flex min-w-0 flex-1 flex-col gap-[3px]">
                      <div className="text-[13.5px] font-semibold">{pick(a.title)}</div>
                      <div className="text-xs font-light leading-[1.5] text-[#6B807C]">{pick(a.body)}</div>
                    </div>
                    <button
                      onClick={() => navigate(a.to)}
                      className="shrink-0 rounded-[11px] px-[13px] py-2 text-xs font-semibold active:scale-[.97]"
                      style={{ background: a.hot ? '#C7622F' : '#F6F2EC', color: a.hot ? '#F8E7DB' : '#4F6663' }}
                    >
                      {pick(a.action)}
                    </button>
                  </div>
                ))}
              </div>
            </div>

            <div className="flex flex-col gap-4 rounded-[22px] border border-[#E8E0D5] bg-white p-[21px]">
              <div className="text-[16.5px] font-semibold">{t('topTherapists')}</div>
              <div className="flex flex-col gap-[2px]">
                {leaders.length === 0 ? (
                  <div className="text-[12.5px] font-light text-[#93A29F]">{pick(['لا جلسات مكتملة في هذه الفترة', 'No completed sessions in this period'])}</div>
                ) : null}
                {leaders.map((p, i) => (
                  <div key={p.name} className="flex items-center gap-3 border-b border-[#F0EAE0] py-[11px] last:border-0">
                    <div className="w-[22px] shrink-0 text-[12.5px] font-semibold text-[#C4B9A8]">{num(i + 1)}</div>
                    <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-xl bg-[#E3EDE9] text-xs font-semibold text-[#0E5F55]">
                      {p.initials || p.name.replace(/^(د\.|Dr\.)\s*/, '').slice(0, 1)}
                    </div>
                    <div className="flex min-w-0 flex-1 flex-col gap-[2px]">
                      <div className="truncate text-[13.5px] font-semibold">{p.name}</div>
                      <div className="text-[11.5px] font-light text-[#93A29F]">
                        {num(p.sessions)} {pick(['جلسة', 'sessions'])}
                      </div>
                    </div>
                    <div className="flex shrink-0 items-center gap-1 text-[12.5px] font-semibold text-[#C9A227]">
                      <svg width="12" height="12" viewBox="0 0 24 24" fill="currentColor">
                        <path d="M12 3l2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1L3.2 9.5l6.1-.9z" />
                      </svg>
                      <span>{num(p.rating.toFixed(1))}</span>
                    </div>
                    <div className="w-[74px] shrink-0 text-end text-[13.5px] font-semibold">{money(p.gmv)}</div>
                  </div>
                ))}
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
