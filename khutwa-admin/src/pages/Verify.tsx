import { useEffect, useState } from 'react';
import { useLang } from '../i18n/LangContext';
import { useToast } from '../components/ToastContext';
import { PageHeader } from '../components/PageHeader';
import { checklistDefs, checklistMetaDefs } from '../data/mockData';
import { stageTagColor } from '../lib/statusColors';
import { useRange } from '../lib/useRange';
import { useApi } from '../lib/useApi';
import { fetchVerificationQueue, updateVerificationStage } from '../lib/adminApi';
import { mapVerificationItem } from '../lib/mappers';
import type { VerifyStage } from '../types';

const stageLabelKey: Record<VerifyStage, 'stageNew' | 'stageReview' | 'stageDocs'> = {
  new: 'stageNew',
  review: 'stageReview',
  docsMissing: 'stageDocs',
};

const checkGlyphsAr = ['ش', 'ه', 'خ', 'ع'];
const checkGlyphsEn = ['C', 'I', 'E', 'R'];

export function Verify() {
  const { t, pick, isAr, money } = useLang();
  const { showToast } = useToast();
  const { range, setRange } = useRange();
  const [selApp, setSelApp] = useState(0);
  const [checks, setChecks] = useState<number[]>([]);
  const [acting, setActing] = useState(false);

  const { data: rawQueue, loading, error, reload } = useApi(fetchVerificationQueue);
  const verificationQueue = (rawQueue ?? []).map(mapVerificationItem);

  // Reset selection/checklist whenever the queue reloads (e.g. after an
  // approve/reject removes the currently-selected applicant from the list).
  useEffect(() => {
    setSelApp(0);
    setChecks(rawQueue && rawQueue.length ? [0, 1, 2, 3].slice(0, mapVerificationItem(rawQueue[0]).docsComplete) : []);
  }, [rawQueue]);

  const selectApp = (i: number) => {
    setSelApp(i);
    setChecks([0, 1, 2, 3].slice(0, verificationQueue[i].docsComplete));
  };

  const toggleCheck = (i: number) => {
    setChecks((prev) => (prev.includes(i) ? prev.filter((x) => x !== i) : [...prev, i]));
  };

  const app = verificationQueue[selApp];
  const allChecked = checks.length === 4;

  const act = async (stage: 'APPROVED' | 'REJECTED') => {
    if (!rawQueue || !rawQueue[selApp]) return;
    setActing(true);
    try {
      await updateVerificationStage(rawQueue[selApp].userId, stage);
      showToast(stage === 'APPROVED' ? t('tApprove') : t('tReject'));
      reload();
    } catch {
      showToast(isAr ? 'حدث خطأ أثناء تنفيذ الإجراء' : 'Something went wrong performing this action');
    } finally {
      setActing(false);
    }
  };

  const selRows: { label: string; value: string; fw: string; color: string }[] = app
    ? [
        { label: t('rowApplicant'), value: pick(app.name), fw: 'font-semibold', color: '#14312C' },
        { label: t('rowLicence'), value: pick(app.licence), fw: 'font-medium', color: '#4F6663' },
        { label: t('rowExp'), value: pick(app.experience), fw: 'font-normal', color: '#4F6663' },
        { label: t('rowZone'), value: pick(app.area), fw: 'font-normal', color: '#4F6663' },
        { label: t('rowRate'), value: money(app.requestedRate), fw: 'font-semibold', color: '#0E5F55' },
      ]
    : [];

  return (
    <div className="animate-scIn flex flex-1 min-h-0 flex-col">
      <PageHeader title={t('titleVerify')} subtitle={t('subVerify')} range={range} onRangeChange={setRange} />
      <div className="flex-1 min-h-0 overflow-y-auto px-[30px] pt-[26px] pb-10">
        {loading ? <div className="mb-4 text-sm text-[#6B807C]">Loading…</div> : null}
        {error ? <div className="mb-4 rounded-xl bg-[#FBEEEC] px-3 py-2 text-[12.5px] text-[#B3392F]">{error}</div> : null}
        {!loading && verificationQueue.length === 0 ? (
          <div className="flex flex-col items-center gap-2 rounded-[22px] border border-[#E8E0D5] bg-white px-5 py-16 text-center text-[#6B807C]">
            {isAr ? 'لا يوجد طلبات توثيق بانتظار المراجعة' : 'No verification requests are pending review'}
          </div>
        ) : (
        <div className="grid items-start gap-[18px] [grid-template-columns:1fr_400px]">
          <div className="flex flex-col gap-[13px]">
            {verificationQueue.map((q, i) => {
              const selected = selApp === i;
              const tag = stageTagColor(q.stage);
              return (
                <button
                  key={pick(q.name)}
                  onClick={() => selectApp(i)}
                  className="flex items-center gap-[15px] rounded-[22px] border-[1.5px] bg-white p-[19px] text-start hover:border-[#0E5F55]"
                  style={{ borderColor: selected ? '#0E5F55' : '#E8E0D5' }}
                >
                  <div
                    className="flex h-[52px] w-[52px] shrink-0 items-center justify-center rounded-[17px] text-[15px] font-semibold"
                    style={{ background: selected ? '#E3EDE9' : '#F1EBE1', color: selected ? '#0E5F55' : '#93A29F' }}
                  >
                    {pick(q.initials)}
                  </div>
                  <div className="flex min-w-0 flex-1 flex-col gap-[5px]">
                    <div className="flex items-center gap-[9px]">
                      <span className="text-[15.5px] font-semibold">{pick(q.name)}</span>
                      <div className="rounded-full px-[9px] py-1 text-[11px] font-semibold" style={{ background: tag.bg, color: tag.fg }}>
                        {t(stageLabelKey[q.stage])}
                      </div>
                    </div>
                    <div className="text-[13px] font-light text-[#6B807C]">{pick(q.spec)}</div>
                    <div className="flex items-center gap-[14px] pt-[1px] text-[11.5px] text-[#93A29F]">
                      <span>{pick(q.applied)}</span>
                      <span>{pick(q.docs)}</span>
                      <span>{pick(q.area)}</span>
                    </div>
                  </div>
                  <div className="flex shrink-0 flex-col gap-[7px]">
                    <div className="text-end text-[11.5px] text-[#93A29F]">{t('checkLabel')}</div>
                    <div className="flex gap-[5px]">
                      {[0, 1, 2, 3].map((ci) => {
                        const done = ci < q.docsComplete;
                        return (
                          <div
                            key={ci}
                            title={pick(checklistDefs[ci] as [string, string])}
                            className="flex h-[26px] w-[26px] items-center justify-center rounded-[9px] text-[10.5px] font-semibold"
                            style={{ background: done ? '#E3EDE9' : '#F1EBE1', color: done ? '#0E5F55' : '#C4B9A8' }}
                          >
                            {isAr ? checkGlyphsAr[ci] : checkGlyphsEn[ci]}
                          </div>
                        );
                      })}
                    </div>
                  </div>
                </button>
              );
            })}
          </div>

          <div className="animate-scIn flex flex-col gap-[18px] rounded-[22px] border border-[#E8E0D5] bg-white p-[21px]">
            <div className="flex items-center gap-[13px]">
              <div className="flex h-14 w-14 shrink-0 items-center justify-center rounded-[18px] bg-[#E3EDE9] text-[16px] font-semibold text-[#0E5F55]">
                {app ? pick(app.initials) : ''}
              </div>
              <div className="flex min-w-0 flex-1 flex-col gap-1">
                <div className="text-[17px] font-semibold">{app ? pick(app.name) : ''}</div>
                <div className="text-[12.5px] font-light leading-[1.5] text-[#6B807C]">{app ? pick(app.spec) : ''}</div>
              </div>
            </div>

            <div className="flex flex-col gap-[11px]">
              {selRows.map((row) => (
                <div key={row.label} className="flex items-start gap-[10px]">
                  <div className="w-[104px] shrink-0 text-xs font-light text-[#93A29F]">{row.label}</div>
                  <div className={`flex-1 text-[13px] leading-[1.6] ${row.fw}`} style={{ color: row.color }}>
                    {row.value}
                  </div>
                </div>
              ))}
            </div>

            <div className="h-px bg-[#F0EAE0]" />

            <div className="flex flex-col gap-[11px]">
              <div className="text-sm font-semibold">{t('checklist')}</div>
              {checklistDefs.map((c, i) => {
                const done = checks.includes(i);
                return (
                  <button
                    key={c[0]}
                    onClick={() => toggleCheck(i)}
                    className="flex items-center gap-[11px] rounded-2xl border-[1.5px] p-[12px_13px] text-start"
                    style={{ background: done ? '#E3EDE9' : '#fff', borderColor: done ? '#CFE1DB' : '#E8E0D5' }}
                  >
                    <div
                      className="flex h-[21px] w-[21px] shrink-0 items-center justify-center rounded-[7px] border-2 text-white"
                      style={{ background: done ? '#0E5F55' : 'transparent', borderColor: done ? '#0E5F55' : '#C4B9A8' }}
                    >
                      <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="3.2" strokeLinecap="round" strokeLinejoin="round" style={{ opacity: done ? 1 : 0 }}>
                        <path d="M20 6L9 17l-5-5" />
                      </svg>
                    </div>
                    <div className="flex min-w-0 flex-1 flex-col gap-[2px]">
                      <div className="text-[13px] font-medium">{pick(c as [string, string])}</div>
                      <div className="text-[11px] font-light text-[#93A29F]">{pick(checklistMetaDefs[i] as [string, string])}</div>
                    </div>
                  </button>
                );
              })}
            </div>

            <div
              className="rounded-2xl border p-[13px] text-xs font-light leading-[1.65]"
              style={{
                background: allChecked ? '#E3EDE9' : '#F8E7DB',
                borderColor: allChecked ? '#CFE1DB' : '#EFD3C0',
                color: allChecked ? '#3D5B56' : '#7A3A17',
              }}
            >
              {allChecked ? t('readyOk') : t('readyNo')}
            </div>

            <div className="flex gap-[10px]">
              <button
                onClick={() => void act('APPROVED')}
                disabled={acting || !app}
                className="h-12 flex-[2] rounded-[15px] text-[14.5px] font-semibold text-[#F6F2EC] active:scale-[.985] disabled:opacity-60"
                style={{ background: allChecked ? '#0E5F55' : '#7FA39C' }}
              >
                {t('approve')}
              </button>
              <button
                onClick={() => void act('REJECTED')}
                disabled={acting || !app}
                className="h-12 flex-1 rounded-[15px] border border-[#E8D3CF] bg-white text-sm font-medium text-[#B3392F] hover:bg-[#FDF4F3] disabled:opacity-60"
              >
                {t('reject')}
              </button>
            </div>
          </div>
        </div>
        )}
      </div>
    </div>
  );
}
