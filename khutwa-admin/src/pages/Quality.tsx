import { useState } from 'react';
import { useLang } from '../i18n/LangContext';
import { useToast } from '../components/ToastContext';
import { PageHeader } from '../components/PageHeader';
import { complaints, qualityKpis, ratingDist } from '../data/mockData';
import { severityCardColor, severityTagColor } from '../lib/statusColors';
import { useRange } from '../lib/useRange';

const severityLabelKey = { high: 'sevHigh', med: 'sevMed', low: 'sevLow' } as const;

// TODO(backend): no endpoint yet. AdminController/AdminService expose only
// overview, appointments, verification-queue, finance, and settings — there
// is no quality/complaints aggregation (no Complaint model in schema.prisma,
// no rating-distribution or on-time/repeat/cancellation-rate query anywhere
// in AdminService). This page intentionally stays on mock data from
// src/data/mockData.ts until that endpoint exists on the backend.
export function Quality() {
  const { t, pick, num } = useLang();
  const { showToast } = useToast();
  const { range, setRange } = useRange();
  const [openIdx, setOpenIdx] = useState<number[]>([0, 1, 2]);

  const resolveComplaint = (i: number) => {
    setOpenIdx((prev) => prev.filter((x) => x !== i));
    showToast(t('tResolve'));
  };
  const escalateComplaint = (i: number) => {
    setOpenIdx((prev) => prev.filter((x) => x !== i));
    showToast(t('tEscalate'));
  };

  const openComplaints = complaints
    .map((c, i) => ({ ...c, idx: i }))
    .filter((c) => openIdx.includes(c.idx));

  return (
    <div className="animate-scIn flex flex-1 min-h-0 flex-col">
      <PageHeader title={t('titleQuality')} subtitle={t('subQuality')} range={range} onRangeChange={setRange} />
      <div className="flex-1 min-h-0 overflow-y-auto px-[30px] pt-[26px] pb-10">
        <div className="flex flex-col gap-[18px]">
          <div className="grid grid-cols-4 gap-4">
            {qualityKpis.map((q) => (
              <div key={pick(q.label)} className="flex flex-col gap-[9px] rounded-[20px] border border-[#E8E0D5] bg-white p-[19px]">
                <div className="text-[12.5px] text-[#6B807C]">{pick(q.label)}</div>
                <div
                  className="text-[27px] font-semibold leading-none tracking-[-.7px]"
                  style={{ color: q.colorful ? '#0E5F55' : '#14312C' }}
                >
                  {pick(q.value)}
                </div>
                <div className="text-[11.5px] font-light leading-[1.55] text-[#93A29F]">{pick(q.meta)}</div>
              </div>
            ))}
          </div>

          <div className="grid items-start gap-[18px] grid-cols-2">
            <div className="flex flex-col gap-[17px] rounded-[22px] border border-[#E8E0D5] bg-white p-[21px]">
              <div className="text-[16.5px] font-semibold">{t('ratingDist')}</div>
              <div className="flex flex-col gap-[11px]">
                {ratingDist.map((rd) => {
                  const color = rd.stars >= 4 ? '#0E5F55' : rd.stars === 3 ? '#9A7B1F' : '#C7622F';
                  return (
                    <div key={rd.stars} className="flex items-center gap-3">
                      <div className="flex w-[38px] shrink-0 items-center gap-1 text-[#C9A227]">
                        <span className="text-[12.5px] font-semibold">{num(rd.stars)}</span>
                        <svg width="11" height="11" viewBox="0 0 24 24" fill="currentColor">
                          <path d="M12 3l2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1L3.2 9.5l6.1-.9z" />
                        </svg>
                      </div>
                      <div className="h-[9px] flex-1 overflow-hidden rounded-full bg-[#F1EBE1]">
                        <div className="h-full rounded-full" style={{ width: `${rd.pct}%`, background: color }} />
                      </div>
                      <div className="w-[46px] shrink-0 text-end text-xs font-medium text-[#6B807C]">{num(rd.count)}</div>
                    </div>
                  );
                })}
              </div>
            </div>

            <div className="flex flex-col gap-4 rounded-[22px] border border-[#E8E0D5] bg-white p-[21px]">
              <div className="flex items-center justify-between gap-3">
                <div className="text-[16.5px] font-semibold">{t('complaints')}</div>
                <div className="rounded-full bg-[#F8E7DB] px-[10px] py-1 text-[11.5px] font-semibold text-[#C7622F]">
                  {num(openComplaints.length)}
                </div>
              </div>
              <div className="flex flex-col gap-[10px]">
                {openComplaints.map((c) => {
                  const card = severityCardColor(c.severity);
                  const tag = severityTagColor(c.severity);
                  return (
                    <div key={pick(c.title)} className="flex flex-col gap-[9px] rounded-[18px] border p-[15px]" style={{ background: card.bg, borderColor: card.bd }}>
                      <div className="flex items-start gap-[11px]">
                        <div className="flex min-w-0 flex-1 flex-col gap-[3px]">
                          <div className="text-[13.5px] font-semibold">{pick(c.title)}</div>
                          <div className="text-[11.5px] font-light text-[#93A29F]">{pick(c.meta)}</div>
                        </div>
                        <div className="shrink-0 rounded-full px-[10px] py-[5px] text-[11px] font-semibold" style={{ background: tag.bg, color: tag.fg }}>
                          {t(severityLabelKey[c.severity])}
                        </div>
                      </div>
                      <div className="text-[12.5px] font-light leading-[1.7] text-[#4F6663]">{pick(c.body)}</div>
                      <div className="flex gap-2 border-t border-[#F0EAE0] pt-[9px]">
                        <button
                          onClick={() => resolveComplaint(c.idx)}
                          className="h-[38px] flex-1 rounded-xl bg-[#0E5F55] text-[12.5px] font-semibold text-[#F6F2EC] active:scale-[.98]"
                        >
                          {t('resolve')}
                        </button>
                        <button
                          onClick={() => escalateComplaint(c.idx)}
                          className="h-[38px] flex-1 rounded-xl border border-[#E8E0D5] bg-white text-[12.5px] font-medium text-[#4F6663] hover:bg-[#F1EBE1]"
                        >
                          {t('escalate')}
                        </button>
                      </div>
                    </div>
                  );
                })}
                {openComplaints.length === 0 ? (
                  <div className="animate-fadeIn flex flex-col items-center gap-[10px] px-5 py-12 text-center">
                    <div className="flex h-[52px] w-[52px] items-center justify-center rounded-[17px] bg-[#E3EDE9] text-[#0E5F55]">
                      <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round">
                        <path d="M20 6L9 17l-5-5" />
                      </svg>
                    </div>
                    <div className="text-[14.5px] font-semibold">{t('noComplaints')}</div>
                    <div className="max-w-[250px] text-[12.5px] font-light leading-[1.6] text-[#6B807C]">{t('noComplaintsBody')}</div>
                  </div>
                ) : null}
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
