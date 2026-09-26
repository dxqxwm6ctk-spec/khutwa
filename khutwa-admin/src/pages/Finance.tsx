import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useLang } from '../i18n/LangContext';
import { useToast } from '../components/ToastContext';
import { PageHeader } from '../components/PageHeader';
import { useRange } from '../lib/useRange';
import { useApi } from '../lib/useApi';
import { fetchFinance, fetchInsights, settleCommissions } from '../lib/adminApi';

/**
 * Patients pay therapists in cash, so money flows therapist -> Khutwa:
 * each completed session leaves the therapist owing the commission (at the
 * rate in effect when it was booked) until an admin records it received.
 */
export function Finance() {
  const { t, pick, money, pct, num, lang } = useLang();
  const { showToast } = useToast();
  const navigate = useNavigate();
  const { range, setRange } = useRange();
  const [settling, setSettling] = useState<string | null>(null);
  const { data: finance, loading, error, reload } = useApi(fetchFinance);
  const { data: insights } = useApi(() => fetchInsights(range), [range]);
  const takeRate = insights?.takeRate;
  const totals = finance?.totals;
  const therapists = finance?.therapists ?? [];
  const recent = finance?.recent ?? [];
  const gmv = insights?.kpis.find((k) => k.key === 'gmv')?.value ?? 0;
  const date = (iso: string) => new Date(iso).toLocaleDateString(lang === 'ar' ? 'ar-JO' : 'en-GB');

  const cards = [
    {
      label: t('finGmv'),
      value: money(gmv),
      meta: pick(['دفعها المرضى نقداً للأخصائيين في هذه الفترة', 'Paid by patients to therapists in cash, this period']),
      dark: false,
      tint: false,
    },
    {
      label: t('finOwed'),
      value: money(totals?.owedAmount ?? 0),
      meta: pick([`عن ${num(totals?.owedCount ?? 0)} جلسة لم تُستلم عمولتها بعد`, `from ${totals?.owedCount ?? 0} sessions not yet paid`]),
      dark: false,
      tint: true,
    },
    {
      label: t('finNet'),
      value: money(totals?.receivedAmount ?? 0),
      meta: pick([`عن ${num(totals?.receivedCount ?? 0)} جلسة`, `from ${totals?.receivedCount ?? 0} sessions`]),
      dark: true,
      tint: false,
    },
  ];

  const settle = async (therapistId: string, name: string, owed: number) => {
    const question = pick([
      `تأكيد استلام ${money(owed)} من ${name}؟`,
      `Confirm you received ${money(owed)} from ${name}?`,
    ]);
    if (!window.confirm(question)) return;
    setSettling(therapistId);
    try {
      const res = await settleCommissions(therapistId);
      showToast(pick([`تم تسجيل استلام ${money(res.settledAmount)}`, `Recorded ${money(res.settledAmount)} received`]));
      reload();
    } catch (e) {
      showToast(e instanceof Error ? e.message : 'Something went wrong');
    } finally {
      setSettling(null);
    }
  };

  return (
    <div className="animate-scIn flex flex-1 min-h-0 flex-col">
      <PageHeader title={t('titleFinance')} subtitle={t('subFinance')} range={range} onRangeChange={setRange} />
      <div className="flex-1 min-h-0 overflow-y-auto px-[30px] pt-[26px] pb-10">
        <div className="flex flex-col gap-[18px]">
          {loading ? <div className="text-sm text-[#6B807C]">Loading…</div> : null}
          {error ? <div className="rounded-xl bg-[#FBEEEC] px-3 py-2 text-[12.5px] text-[#B3392F]">{error}</div> : null}
          <div className="grid grid-cols-3 gap-4">
            {cards.map((f) => (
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
              <div className="flex flex-col gap-[3px] border-b border-[#E8E0D5] px-5 py-[18px]">
                <div className="text-base font-semibold">{t('payoutQueue')}</div>
                <div className="text-[12.5px] font-light text-[#6B807C]">{t('payoutQueueSub')}</div>
              </div>
              {therapists.length === 0 ? (
                <div className="px-5 py-8 text-center text-[12.5px] font-light text-[#93A29F]">
                  {pick(['لا توجد جلسات مكتملة بعد', 'No completed sessions yet'])}
                </div>
              ) : null}
              {therapists.map((th) => (
                <div key={th.therapistId} className="flex items-center gap-[13px] border-b border-[#F0EAE0] px-5 py-[15px] last:border-0">
                  <div className="flex h-[38px] w-[38px] shrink-0 items-center justify-center rounded-xl bg-[#E3EDE9] text-xs font-semibold text-[#0E5F55]">
                    {th.name.replace(/^(د\.|Dr\.)\s*/, '').slice(0, 1)}
                  </div>
                  <div className="flex min-w-0 flex-1 flex-col gap-[3px]">
                    <div className="text-[13.5px] font-semibold">{th.name}</div>
                    <div className="text-[11.5px] font-light text-[#93A29F]" dir="ltr">
                      {th.phone}
                    </div>
                  </div>
                  <div className="flex shrink-0 flex-col items-end gap-[3px] text-end">
                    <div className="text-sm font-semibold" style={{ color: th.owed ? '#C7622F' : '#2F7D5D' }}>
                      {money(th.owed)}
                    </div>
                    <div className="text-[11px] font-light text-[#93A29F]">
                      {th.owed
                        ? pick([`${num(th.owedCount)} جلسة`, `${th.owedCount} sessions`])
                        : pick([`مُستلم ${money(th.received)}`, `${money(th.received)} received`])}
                    </div>
                  </div>
                  <button
                    onClick={() => settle(th.therapistId, th.name, th.owed)}
                    disabled={!th.owed || settling === th.therapistId}
                    className="shrink-0 rounded-[11px] bg-[#0E5F55] px-[13px] py-2 text-xs font-semibold text-[#F6F2EC] active:scale-[.97] disabled:opacity-40"
                  >
                    {pick(['تم الاستلام', 'Mark received'])}
                  </button>
                </div>
              ))}
            </div>

            <div className="flex flex-col gap-[14px] rounded-[22px] bg-[#14312C] p-[21px] text-[#F6F2EC]">
              <div className="text-[15.5px] font-semibold">{t('takeRate')}</div>
              <div className="flex gap-6">
                <div className="flex flex-col gap-1">
                  <div className="text-[30px] font-semibold leading-none">{pct(takeRate?.homePct ?? 0)}</div>
                  <div className="text-xs font-light text-white/60">{pick(['الزيارة المنزلية', 'Home visits'])}</div>
                </div>
                <div className="flex flex-col gap-1">
                  <div className="text-[30px] font-semibold leading-none">{pct(takeRate?.onlinePct ?? 0)}</div>
                  <div className="text-xs font-light text-white/60">{pick(['الأونلاين', 'Online'])}</div>
                </div>
              </div>
              <div className="text-xs font-light leading-[1.7] text-white/66">
                {pick([
                  `من رسوم الجلسة (بدون المواصلات). عمولة هذه الفترة ${money(takeRate?.revenue ?? 0)}. التغيير ينطبق على الحجوزات الجديدة فقط.`,
                  `Of the session fee (transport excluded). This period: ${money(takeRate?.revenue ?? 0)}. Changes apply to new bookings only.`,
                ])}
              </div>
              <button
                onClick={() => navigate('/settings')}
                className="self-start rounded-[11px] bg-white/[.12] px-[13px] py-2 text-xs font-semibold text-[#F6F2EC] hover:bg-white/[.18]"
              >
                {pick(['تعديل النسب من الإعدادات', 'Change rates in Settings'])}
              </button>
            </div>
          </div>

          <div className="overflow-hidden rounded-[22px] border border-[#E8E0D5] bg-white">
            <div className="border-b border-[#E8E0D5] px-5 py-[18px] text-base font-semibold">
              {pick(['آخر الجلسات المكتملة', 'Latest completed sessions'])}
            </div>
            <table className="w-full text-[12.5px]">
              <thead className="text-[#93A29F]">
                <tr className="border-b border-[#F0EAE0]">
                  <th className="px-5 py-2 text-start font-normal">{pick(['التاريخ', 'Date'])}</th>
                  <th className="px-2 py-2 text-start font-normal">{pick(['الأخصائي', 'Therapist'])}</th>
                  <th className="px-2 py-2 text-start font-normal">{pick(['المريض', 'Patient'])}</th>
                  <th className="px-2 py-2 text-end font-normal">{pick(['رسوم الجلسة', 'Session fee'])}</th>
                  <th className="px-2 py-2 text-end font-normal">{pick(['العمولة', 'Commission'])}</th>
                  <th className="px-5 py-2 text-end font-normal">{pick(['الحالة', 'Status'])}</th>
                </tr>
              </thead>
              <tbody>
                {recent.map((c) => (
                  <tr key={c.id} className="border-b border-[#F0EAE0] last:border-0">
                    <td className="px-5 py-[10px]">{date(c.appointment.scheduledAt)}</td>
                    <td className="px-2 py-[10px] font-medium">{c.therapist.user.name}</td>
                    <td className="px-2 py-[10px]">{c.appointment.patient.name}</td>
                    <td className="px-2 py-[10px] text-end">{money(c.baseAmount)}</td>
                    <td className="px-2 py-[10px] text-end">
                      {money(c.amount)} <span className="text-[#93A29F]">({pct(c.pct)})</span>
                      {c.lateFees ? (
                        <div className="text-[11px] text-[#93A29F]">
                          {pick([`يشمل رسم إلغاء متأخر ${money(c.lateFees)}`, `incl. ${money(c.lateFees)} late-cancel fee`])}
                        </div>
                      ) : null}
                    </td>
                    <td className="px-5 py-[10px] text-end font-medium" style={{ color: c.status === 'SETTLED' ? '#2F7D5D' : '#C7622F' }}>
                      {c.status === 'SETTLED' ? pick(['مُستلمة', 'Received']) : pick(['مستحقة', 'Due'])}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  );
}
