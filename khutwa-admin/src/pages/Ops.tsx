import { useMemo, useState } from 'react';
import { useLang } from '../i18n/LangContext';
import { PageHeader } from '../components/PageHeader';
import { opsStatusTagColor } from '../lib/statusColors';
import { useRange } from '../lib/useRange';
import { useApi } from '../lib/useApi';
import { fetchAppointments } from '../lib/adminApi';
import { mapAppointmentToBooking } from '../lib/mappers';
import type { OpsStatus, OpsTab } from '../types';

const statusLabelKey: Record<OpsStatus, 'stLive' | 'stEnRoute' | 'stConfirmed' | 'stDone' | 'stCancel' | 'stUnfilled' | 'stDispute'> = {
  live: 'stLive',
  enRoute: 'stEnRoute',
  confirmed: 'stConfirmed',
  done: 'stDone',
  cancelled: 'stCancel',
  unfilled: 'stUnfilled',
  disputed: 'stDispute',
};

const payLabelKey = { cash: 'payCash', card: 'payCard', cliq: 'payCliq' } as const;

const tabs: { key: OpsTab; labelKey: 'opsAll' | 'opsLive' | 'opsUpcoming' | 'opsDone' | 'opsIssue' }[] = [
  { key: 'all', labelKey: 'opsAll' },
  { key: 'live', labelKey: 'opsLive' },
  { key: 'upcoming', labelKey: 'opsUpcoming' },
  { key: 'done', labelKey: 'opsDone' },
  { key: 'issue', labelKey: 'opsIssue' },
];

export function Ops() {
  const { t, pick, num, money } = useLang();
  const { range, setRange } = useRange();
  const [query, setQuery] = useState('');
  const [tab, setTab] = useState<OpsTab>('all');

  // The backend's ?status filter takes one AppointmentStatus enum value, not
  // a UI "tab" grouping (live/upcoming/done/issue map to several statuses
  // each — see mapAppointmentToBooking) — so appointments are fetched
  // unfiltered and tab/search filtering stays client-side, same as before.
  const { data: appointments, loading, error } = useApi(fetchAppointments);
  const bookings = useMemo(() => (appointments ?? []).map(mapAppointmentToBooking), [appointments]);

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    return bookings.filter((r) => {
      if (tab !== 'all' && r.tab !== tab) return false;
      if (!q) return true;
      const haystack = `${r.ref} ${pick(r.patient)} ${pick(r.therapist)}`.toLowerCase();
      return haystack.includes(q);
    });
  }, [bookings, query, tab, pick]);

  return (
    <div className="animate-scIn flex flex-1 min-h-0 flex-col">
      <PageHeader title={t('titleOps')} subtitle={t('subOps')} range={range} onRangeChange={setRange} />
      <div className="flex-1 min-h-0 overflow-y-auto px-[30px] pt-[26px] pb-10">
        <div className="flex flex-col gap-[18px]">
          {loading ? <div className="text-sm text-[#6B807C]">Loading…</div> : null}
          {error ? <div className="rounded-xl bg-[#FBEEEC] px-3 py-2 text-[12.5px] text-[#B3392F]">{error}</div> : null}
          <div className="flex items-center gap-3">
            <div className="flex h-11 flex-1 items-center gap-[10px] rounded-2xl border border-[#E8E0D5] bg-white px-[15px]">
              <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="#93A29F" strokeWidth="2" strokeLinecap="round">
                <circle cx="11" cy="11" r="7" />
                <path d="M20 20l-3.6-3.6" />
              </svg>
              <input
                value={query}
                onChange={(e) => setQuery(e.target.value)}
                placeholder={t('opsSearchPh')}
                className="flex-1 border-0 bg-transparent text-sm text-[#14312C] outline-none placeholder:text-[#93A29F]"
              />
            </div>
            <div className="flex gap-[3px] rounded-[13px] border border-[#E8E0D5] bg-white p-1">
              {tabs.map((o) => {
                const on = tab === o.key;
                const count = o.key === 'all' ? bookings.length : bookings.filter((r) => r.tab === o.key).length;
                return (
                  <button
                    key={o.key}
                    onClick={() => setTab(o.key)}
                    className={`flex items-center gap-[7px] rounded-[10px] px-[14px] py-2 text-[12.5px] ${
                      on ? 'bg-[#14312C] font-semibold text-[#F6F2EC]' : 'font-normal text-[#6B807C]'
                    }`}
                  >
                    <span>{t(o.labelKey)}</span>
                    <span
                      className="rounded-full px-[7px] py-[2px] text-[10.5px] font-semibold"
                      style={{ background: on ? 'rgba(246,242,236,.18)' : '#F1EBE1', color: on ? '#F6F2EC' : '#93A29F' }}
                    >
                      {num(count)}
                    </span>
                  </button>
                );
              })}
            </div>
          </div>

          <div className="overflow-hidden rounded-[22px] border border-[#E8E0D5] bg-white">
            <div className="grid grid-cols-[104px_1.45fr_1.25fr_1fr_108px_118px] border-b border-[#E8E0D5] bg-[#FBF8F3]">
              {[
                { key: 'colRef', align: 'start' },
                { key: 'colPatient', align: 'start' },
                { key: 'colTherapist', align: 'start' },
                { key: 'colWhen', align: 'start' },
                { key: 'colAmount', align: 'end' },
                { key: 'colStatus', align: 'end' },
              ].map((c) => (
                <div
                  key={c.key}
                  className="px-4 py-[13px] text-[11.5px] font-semibold tracking-[.4px] text-[#93A29F]"
                  style={{ textAlign: c.align as 'start' | 'end' }}
                >
                  {t(c.key as 'colRef')}
                </div>
              ))}
            </div>

            {filtered.map((r) => {
              const tag = opsStatusTagColor(r.status);
              return (
                <div
                  key={r.ref}
                  className="grid grid-cols-[104px_1.45fr_1.25fr_1fr_108px_118px] items-center border-b border-[#F0EAE0] last:border-0 hover:bg-[#FBF8F3]"
                >
                  <div className="px-4 py-[14px] text-[12.5px] font-semibold text-[#6B807C]">KH-{num(r.ref)}</div>
                  <div className="flex min-w-0 items-center gap-[11px] px-4 py-[14px]">
                    <div className="flex h-[34px] w-[34px] shrink-0 items-center justify-center rounded-[11px] bg-[#F8E7DB] text-[11.5px] font-semibold text-[#C7622F]">
                      {pick(r.patientInitials)}
                    </div>
                    <div className="flex min-w-0 flex-col gap-[2px]">
                      <div className="truncate text-[13.5px] font-semibold">{pick(r.patient)}</div>
                      <div className="text-[11.5px] font-light text-[#93A29F]">{pick(r.area)}</div>
                    </div>
                  </div>
                  <div className="flex min-w-0 flex-col gap-[2px] px-4 py-[14px]">
                    <div className="truncate text-[13.5px] font-medium">{pick(r.therapist)}</div>
                    <div className="text-[11.5px] font-light text-[#93A29F]">{pick(r.spec)}</div>
                  </div>
                  <div className="flex flex-col gap-[2px] px-4 py-[14px]">
                    <div className="text-[13px] font-medium">{pick(r.when)}</div>
                    <div className="text-[11.5px] font-light text-[#93A29F]">{t(payLabelKey[r.pay])}</div>
                  </div>
                  <div className="px-4 py-[14px] text-end text-[13.5px] font-semibold">{money(r.amount)}</div>
                  <div className="flex justify-end px-4 py-[14px]">
                    <div
                      className="whitespace-nowrap rounded-full px-[11px] py-[6px] text-[11.5px] font-semibold"
                      style={{ background: tag.bg, color: tag.fg }}
                    >
                      {t(statusLabelKey[r.status])}
                    </div>
                  </div>
                </div>
              );
            })}

            {filtered.length === 0 ? (
              <div className="animate-fadeIn flex flex-col items-center gap-[11px] px-5 py-16 text-center">
                <div className="flex h-14 w-14 items-center justify-center rounded-[18px] bg-[#EFE9DE] text-[#93A29F]">
                  <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round">
                    <circle cx="11" cy="11" r="7" />
                    <path d="M20 20l-3.6-3.6" />
                  </svg>
                </div>
                <div className="text-[15.5px] font-semibold">{t('opsEmptyTitle')}</div>
                <div className="max-w-[300px] text-[13px] font-light leading-[1.6] text-[#6B807C]">{t('opsEmptyBody')}</div>
              </div>
            ) : null}
          </div>
        </div>
      </div>
    </div>
  );
}
