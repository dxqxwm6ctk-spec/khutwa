import { useState } from 'react';
import { useLang } from '../i18n/LangContext';
import { useToast } from '../components/ToastContext';
import { PageHeader } from '../components/PageHeader';
import { useRange } from '../lib/useRange';
import { useApi } from '../lib/useApi';
import { fetchFinance, fetchInsights, runPayouts as runPayoutsApi } from '../lib/adminApi';
import { mapPayoutToTransaction } from '../lib/mappers';

const methodLabels: Record<'cash' | 'card' | 'cliq' | 'wallet', [string, string]> = {
  cash: ['نقداً', 'Cash'],
  card: ['بطاقة', 'Card'],
  cliq: ['كليك', 'CliQ'],
  wallet: ['محفظة', 'Wallet'],
};

export function Finance() {
  const { t, pick, money, pct, num } = useLang();
  const { showToast } = useToast();
  const { range, setRange } = useRange();
  const [running, setRunning] = useState(false);
  const { data: finance, loading, error, reload } = useApi(fetchFinance);
  const { data: insights } = useApi(() => fetchInsights(range), [range]);
  const paySplit = insights?.paySplit ?? [];
  const takeRate = insights?.takeRate;

  const payouts = (finance?.payouts ?? []).map(mapPayoutToTransaction);
  const totals = finance?.totals;
  const gmv = insights?.kpis.find((k) => k.key === 'gmv')?.value ?? 0;

  const cashPct = paySplit.find((p) => p.method === 'cash')?.pct ?? 0;
  const finCards = [
    {
      label: t('finGmv'),
      value: money(gmv),
      meta: paySplit.length ? pick([`${num(cashPct)}٪ نقداً عند الوصول`, `${cashPct}% cash on arrival`]) : '',
      dark: false,
      tint: false,
    },
    {
      label: t('finOwed'),
      value: money(totals?.pendingAmount ?? 0),
      meta: pick([`${num(totals?.pendingCount ?? 0)} تحويلات معلّقة`, `${totals?.pendingCount ?? 0} payouts pending`]),
      dark: false,
      tint: true,
    },
    {
      label: t('finNet'),
      value: money(totals?.settledAmount ?? 0),
      meta: pick([`${num(totals?.settledCount ?? 0)} تحويلات منفّذة`, `${totals?.settledCount ?? 0} payouts sent`]),
      dark: true,
      tint: false,
    },
  ];

  const runPayouts = async () => {
    setRunning(true);
    try {
      const res = await runPayoutsApi();
      showToast(
        res.settledCount === 0
          ? pick(['لا توجد تحويلات معلّقة', 'No payouts pending'])
          : pick([`تم تسجيل ${num(res.settledCount)} تحويلات بقيمة ${money(res.settledAmount)}`, `Marked ${res.settledCount} payouts worth ${money(res.settledAmount)} as sent`]),
      );
      reload();
    } catch (e) {
      showToast(e instanceof Error ? e.message : 'Something went wrong');
    } finally {
      setRunning(false);
    }
  };
  const pendingCount = totals?.pendingCount ?? 0;

  return (
    <div className="animate-scIn flex flex-1 min-h-0 flex-col">
      <PageHeader title={t('titleFinance')} subtitle={t('subFinance')} range={range} onRangeChange={setRange} />
      <div className="flex-1 min-h-0 overflow-y-auto px-[30px] pt-[26px] pb-10">
        <div className="flex flex-col gap-[18px]">
          {loading ? <div className="text-sm text-[#6B807C]">Loading…</div> : null}
          {error ? <div className="rounded-xl bg-[#FBEEEC] px-3 py-2 text-[12.5px] text-[#B3392F]">{error}</div> : null}
          <div className="grid grid-cols-3 gap-4">
            {finCards.map((f) => (
              <div
                key={f.label}
                className="flex flex-col gap-[11px] rounded-[20px] border p-5"
                style={{
                  background: f.dark ? '#14312C' : f.tint ? '#F8E7DB' : '#fff',
                  borderColor: f.dark ? '#14312C' : f.tint ? '#EFD3C0' : '#E8E0D5',
                  color: f.dark ? '#F6F2EC' : f.tint ? '#7A3A17' : '#14312C',
                }}
              >
                <div className="text-[12.5px]" style={{ color: f.dark ? 'rgba(246,242,236,.62)' : f.tint ? '#9A5A33' : '#6B807C' }}>
                  {f.label}
                </div>
                <div className="text-[28px] font-semibold leading-none tracking-[-.7px]">{f.value}</div>
                <div className="text-[11.5px] font-light leading-[1.55]" style={{ color: f.dark ? 'rgba(246,242,236,.55)' : f.tint ? '#9A5A33' : '#93A29F' }}>
                  {f.meta}
                </div>
              </div>
            ))}
          </div>

          <div className="grid items-start gap-[18px] [grid-template-columns:1.4fr_1fr]">
            <div className="overflow-hidden rounded-[22px] border border-[#E8E0D5] bg-white">
              <div className="flex items-center justify-between gap-3 border-b border-[#E8E0D5] px-5 py-[18px]">
                <div className="flex flex-col gap-[3px]">
                  <div className="text-base font-semibold">{t('payoutQueue')}</div>
                  <div className="text-[12.5px] font-light text-[#6B807C]">{t('payoutQueueSub')}</div>
                </div>
                <button
                  onClick={runPayouts}
                  disabled={running || pendingCount === 0}
                  className="shrink-0 rounded-[13px] bg-[#0E5F55] px-4 py-[11px] text-[13px] font-semibold text-[#F6F2EC] active:scale-[.98] disabled:opacity-50"
                >
                  {pendingCount === 0 ? pick(['لا توجد تحويلات معلّقة', 'Nothing pending']) : t('runPayouts')}
                </button>
              </div>
              {payouts.map((p, i) => {
                const status = p.onHold ? t('pStatusHold') : p.settled ? t('pStatusSent') : t('pStatusReady');
                const statusFg = p.onHold ? '#B3392F' : p.settled ? '#2F7D5D' : '#0E5F55';
                return (
                  <div key={i} className="flex items-center gap-[13px] border-b border-[#F0EAE0] px-5 py-[15px] last:border-0">
                    <div className="flex h-[38px] w-[38px] shrink-0 items-center justify-center rounded-xl bg-[#E3EDE9] text-xs font-semibold text-[#0E5F55]">
                      {pick(p.initials)}
                    </div>
                    <div className="flex min-w-0 flex-1 flex-col gap-[3px]">
                      <div className="text-[13.5px] font-semibold">{pick(p.name)}</div>
                      <div className="text-[11.5px] font-light text-[#93A29F]">{pick(p.meta)}</div>
                    </div>
                    <div className="flex shrink-0 flex-col items-end gap-[3px] text-end">
                      <div className="text-sm font-semibold">{money(p.amount)}</div>
                      <div className="text-[11px] font-medium" style={{ color: statusFg }}>
                        {status}
                      </div>
                    </div>
                  </div>
                );
              })}
            </div>

            <div className="flex flex-col gap-[18px]">
              <div className="flex flex-col gap-4 rounded-[22px] border border-[#E8E0D5] bg-white p-[21px]">
                <div className="text-base font-semibold">{t('paySplit')}</div>
                <div className="flex flex-col gap-[13px]">
                  {paySplit.length === 0 ? (
                    <div className="text-[12.5px] font-light text-[#93A29F]">{pick(['لا جلسات مكتملة في هذه الفترة', 'No completed sessions in this period'])}</div>
                  ) : null}
                  {paySplit.map((ps, i) => {
                    const color = i === 0 ? '#0E5F55' : i === 1 ? '#9A7B1F' : '#C7622F';
                    return (
                      <div key={ps.method} className="flex flex-col gap-[7px]">
                        <div className="flex items-baseline justify-between gap-[10px]">
                          <span className="text-[13.5px] font-medium">
                            {pick(methodLabels[ps.method])} · {num(ps.count)}
                          </span>
                          <span className="text-[13px] font-semibold text-[#14312C]">{pct(ps.pct)}</span>
                        </div>
                        <div className="h-[7px] overflow-hidden rounded-full bg-[#F1EBE1]">
                          <div className="h-full rounded-full" style={{ width: `${ps.pct}%`, background: color }} />
                        </div>
                      </div>
                    );
                  })}
                </div>
              </div>

              <div className="flex flex-col gap-[14px] rounded-[22px] bg-[#14312C] p-[21px] text-[#F6F2EC]">
                <div className="text-[15.5px] font-semibold">{t('takeRate')}</div>
                <div className="flex items-baseline gap-[9px]">
                  <div className="text-[36px] font-semibold leading-none tracking-[-1px]">{money(takeRate?.revenue ?? 0)}</div>
                  <div className="text-[13px] font-light text-white/60">
                    {pick(['عمولة المنصة في هذه الفترة', 'platform commission this period'])}
                  </div>
                </div>
                <div className="text-xs font-light leading-[1.7] text-white/66">
                  {takeRate
                    ? pick([
                        `${num(takeRate.homePct)}٪ على الزيارات المنزلية و${num(takeRate.onlinePct)}٪ على الأونلاين (من الإعدادات)، أي ${num(takeRate.effectivePct)}٪ فعلياً من قيمة الجلسات المكتملة.`,
                        `${takeRate.homePct}% on home visits and ${takeRate.onlinePct}% online (from Settings) — ${takeRate.effectivePct}% of completed session value.`,
                      ])
                    : ''}
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
