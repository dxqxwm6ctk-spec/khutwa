import { useState } from 'react';
import { useLang } from '../i18n/LangContext';
import { useToast } from '../components/ToastContext';
import { PageHeader } from '../components/PageHeader';
import { paySplit } from '../data/mockData';
import { useRange } from '../lib/useRange';
import { useApi } from '../lib/useApi';
import { fetchFinance } from '../lib/adminApi';
import { mapPayoutToTransaction } from '../lib/mappers';

// paySplit (cash/card/CliQ percentage breakdown) and the platform take-rate
// card have no backing aggregation on the backend (payment-method mix isn't
// computed anywhere in AdminService.finance()) — they stay on mock data.
// TODO(backend): no endpoint yet for payment-method split / take rate.
export function Finance() {
  const { t, pick, money, kmoney, pct } = useLang();
  const { showToast } = useToast();
  const { range, setRange } = useRange();
  const [payoutsRun, setPayoutsRun] = useState(false);
  const { data: finance, loading, error } = useApi(fetchFinance);

  const payouts = (finance?.payouts ?? []).map(mapPayoutToTransaction);
  const totals = finance?.totals;
  const gmvJod = totals ? (totals.pendingAmount + totals.settledAmount) / 1000 : 0;

  const finCards = [
    { label: t('finGmv'), value: kmoney(gmvJod), meta: t('finGmvMeta'), dark: false, tint: false },
    { label: t('finOwed'), value: money(totals?.pendingAmount ?? 0), meta: t('finOwedMeta'), dark: false, tint: true },
    { label: t('finNet'), value: money(totals?.settledAmount ?? 0), meta: t('finNetMeta'), dark: true, tint: false },
  ];

  // No backend endpoint actually triggers payouts (AdminController only
  // exposes GET /admin/finance) — this stays a local-only toast, same as the
  // original mock behaviour. TODO(backend): no endpoint yet to run payouts.
  const runPayouts = () => {
    setPayoutsRun(true);
    showToast(t('tRun'));
  };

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
                  className="shrink-0 rounded-[13px] bg-[#0E5F55] px-4 py-[11px] text-[13px] font-semibold text-[#F6F2EC] active:scale-[.98]"
                >
                  {payoutsRun ? t('payoutsDone') : t('runPayouts')}
                </button>
              </div>
              {payouts.map((p) => {
                const status = p.onHold ? t('pStatusHold') : payoutsRun ? t('pStatusSent') : t('pStatusReady');
                const statusFg = p.onHold ? '#B3392F' : payoutsRun ? '#2F7D5D' : '#0E5F55';
                return (
                  <div key={pick(p.name)} className="flex items-center gap-[13px] border-b border-[#F0EAE0] px-5 py-[15px] last:border-0">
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
                  {paySplit.map((ps, i) => {
                    const color = i === 0 ? '#0E5F55' : i === 1 ? '#9A7B1F' : '#C7622F';
                    return (
                      <div key={pick(ps.label)} className="flex flex-col gap-[7px]">
                        <div className="flex items-baseline justify-between gap-[10px]">
                          <span className="text-[13.5px] font-medium">{pick(ps.label)}</span>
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
                  <div className="text-[36px] font-semibold leading-none tracking-[-1px]">{t('takeRateValue')}</div>
                  <div className="text-[13px] font-light text-white/60">{t('takeRateOf')}</div>
                </div>
                <div className="text-xs font-light leading-[1.7] text-white/66">{t('takeRateNote')}</div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
