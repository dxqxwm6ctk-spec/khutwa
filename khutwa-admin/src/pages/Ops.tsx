import { useEffect, useMemo, useRef, useState } from 'react';
import { IconChevronDown, IconChevronRight, IconCopy, IconDots, IconPhone, IconSearch, IconSearchOff } from '@tabler/icons-react';
import { useLang } from '../i18n/LangContext';
import { useToast } from '../components/ToastContext';
import { useApi } from '../lib/useApi';
import { fetchAppointments } from '../lib/adminApi';
import { amount, bookingRef, dayTime, int, localPhone } from '../lib/format';
import { Button, EmptyState, ErrorBanner, Page, Skeleton, StatusChip, type ChipKind } from '../components/ui';
import type { ApiAppointment } from '../types';

/** A request nobody has accepted after this long is shown as unfilled
 * (the Overview "needs action" alert uses the same 30 minutes). */
const UNFILLED_MS = 30 * 60 * 1000;
const PAGE_SIZE = 10;
const REFRESH_MS = 30_000;

type Tab = 'all' | 'live' | 'upcoming' | 'done' | 'issues';

function chipFor(a: ApiAppointment, now: number): ChipKind {
  switch (a.status) {
    case 'PENDING':
      return now - new Date(a.createdAt).getTime() > UNFILLED_MS ? 'unfilled' : 'pending';
    case 'CONFIRMED':
      return 'confirmed';
    case 'EN_ROUTE':
      return 'way';
    case 'ARRIVED':
      return 'arrived';
    case 'IN_SESSION':
      return 'session';
    case 'DONE':
      return 'done';
    case 'CANCELLED':
      return 'cancelled';
    case 'DECLINED':
      return 'declined';
  }
}

const tabOf = (chip: ChipKind): Tab | null =>
  chip === 'way' || chip === 'arrived' || chip === 'session'
    ? 'live'
    : chip === 'pending' || chip === 'confirmed'
      ? 'upcoming'
      : chip === 'done'
        ? 'done'
        : chip === 'unfilled' || chip === 'declined'
          ? 'issues'
          : null;

const total = (a: ApiAppointment) => a.fee + a.transportFee - a.promoDiscount;

/** C · Bookings & operations: tabs with counts, search, filters, paged table. */
export function Ops() {
  const { pick, isAr } = useLang();
  const { data, loading, error, reload } = useApi(fetchAppointments);
  const [tab, setTab] = useState<Tab>('all');
  const [query, setQuery] = useState('');
  const [area, setArea] = useState('');
  const [mode, setMode] = useState<'' | 'HOME' | 'ONLINE'>('');
  const [page, setPage] = useState(0);
  const [loadedAt, setLoadedAt] = useState(() => Date.now());
  const [now, setNow] = useState(() => Date.now());

  // Live board: refetch every 30 s and keep the "updated … ago" line ticking.
  useEffect(() => {
    const refresh = setInterval(reload, REFRESH_MS);
    const tick = setInterval(() => setNow(Date.now()), 5000);
    return () => {
      clearInterval(refresh);
      clearInterval(tick);
    };
  }, [reload]);
  useEffect(() => {
    if (data) {
      setLoadedAt(Date.now());
      setNow(Date.now());
    }
  }, [data]);

  const rows = useMemo(() => (data ?? []).map((a) => ({ a, chip: chipFor(a, now) })), [data, now]);
  const areas = useMemo(
    () => [...new Map((data ?? []).map((a) => [a.therapist.areaAr, [a.therapist.areaAr, a.therapist.areaEn] as [string, string]])).values()],
    [data],
  );

  const q = query.trim().toLowerCase();
  const filtered = rows.filter(({ a }) => {
    if (area && a.therapist.areaAr !== area) return false;
    if (mode && a.mode !== mode) return false;
    if (!q) return true;
    return [bookingRef(a.id), a.patient.name, a.therapist.user.name, localPhone(a.patient.phone)].some((s) => s.toLowerCase().includes(q));
  });
  const inTab = filtered.filter((r) => tab === 'all' || tabOf(r.chip) === tab);
  const pages = Math.max(1, Math.ceil(inTab.length / PAGE_SIZE));
  // Filters narrow the list; stay on the last page that still exists.
  const current = Math.min(page, pages - 1);
  const shown = inTab.slice(current * PAGE_SIZE, (current + 1) * PAGE_SIZE);

  const tabs: { key: Tab; label: [string, string] }[] = [
    { key: 'all', label: ['الكل', 'All'] },
    { key: 'live', label: ['مباشر الآن', 'Live now'] },
    { key: 'upcoming', label: ['القادمة', 'Upcoming'] },
    { key: 'done', label: ['المكتملة', 'Completed'] },
    { key: 'issues', label: ['مشاكل', 'Issues'] },
  ];
  const secs = Math.max(0, Math.round((now - loadedAt) / 1000));

  return (
    <Page gap="gap-[18px]">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <h1 className="m-0 text-[26px] font-semibold">{pick(['الحجوزات والعمليات', 'Bookings & operations'])}</h1>
        {data ? (
          <span className="text-[13px] text-ink-3">
            {secs < 10 ? pick(['محدّث الآن', 'Updated just now']) : pick([`محدّث قبل ${secs} ثانية`, `Updated ${secs}s ago`])}
          </span>
        ) : null}
      </div>

      <div className="flex gap-1 overflow-x-auto border-b border-line">
        {tabs.map((t) => {
          const on = tab === t.key;
          const n = t.key === 'all' ? filtered.length : filtered.filter((r) => tabOf(r.chip) === t.key).length;
          const issues = t.key === 'issues';
          return (
            <button
              key={t.key}
              type="button"
              onClick={() => {
                setTab(t.key);
                setPage(0);
              }}
              className={`-mb-px flex h-[42px] items-center gap-1.5 whitespace-nowrap border-b-2 px-3.5 text-sm ${
                on ? 'border-ink font-semibold text-ink' : 'border-transparent text-ink-2 hover:text-ink'
              }`}
            >
              {pick(t.label)}
              <span className={`rounded-pill px-[7px] py-px text-xs ${issues && n ? 'bg-error-soft text-error' : 'bg-surface-sunken text-ink-2'}`}>{int(n)}</span>
            </button>
          );
        })}
      </div>

      <div className="flex flex-wrap gap-2.5">
        <label className="flex h-10 w-full items-center gap-2 rounded-control border border-line-strong bg-surface px-3 text-sm wide:w-[380px]">
          <IconSearch size={18} stroke={1.8} className="shrink-0 text-ink-3" />
          <input
            value={query}
            onChange={(e) => {
              setQuery(e.target.value);
              setPage(0);
            }}
            placeholder={pick(['ابحث برقم المرجع أو المريض أو المعالج', 'Search by reference, patient or therapist'])}
            className="min-w-0 flex-1 bg-transparent outline-none placeholder:text-ink-3"
          />
        </label>
        <FilterSelect
          label={pick(['المنطقة', 'Area'])}
          value={area}
          onChange={(v) => {
            setArea(v);
            setPage(0);
          }}
          options={[{ value: '', label: pick(['الكل', 'All']) }, ...areas.map(([ar, en]) => ({ value: ar, label: isAr ? ar : en }))]}
        />
        <FilterSelect
          label={pick(['النوع', 'Type'])}
          value={mode}
          onChange={(v) => {
            setMode(v as typeof mode);
            setPage(0);
          }}
          options={[
            { value: '', label: pick(['الكل', 'All']) },
            { value: 'HOME', label: pick(['منزلية', 'Home']) },
            { value: 'ONLINE', label: pick(['أونلاين', 'Online']) },
          ]}
        />
      </div>

      {error ? <ErrorBanner message={error} onRetry={reload} /> : null}

      <div className="overflow-hidden rounded-card border border-line bg-surface">
        <div className="hidden grid-cols-[110px_1.2fr_1.2fr_1.3fr_90px_170px_40px] gap-3 border-b border-line bg-surface-alt px-4 py-2.5 text-xs font-medium text-ink-2 wide:grid">
          <span>{pick(['المرجع', 'Reference'])}</span>
          <span>{pick(['المريض', 'Patient'])}</span>
          <span>{pick(['المعالج', 'Therapist'])}</span>
          <span>{pick(['الوقت والدفع', 'Time & payment'])}</span>
          <span>{pick(['المبلغ', 'Amount'])}</span>
          <span>{pick(['الحالة', 'Status'])}</span>
          <span />
        </div>
        <div className="grid grid-cols-[1fr_80px_150px_28px] gap-3 border-b border-line bg-surface-alt px-4 py-2.5 text-xs font-medium text-ink-2 wide:hidden">
          <span>{pick(['المرجع', 'Reference'])}</span>
          <span>{pick(['المبلغ', 'Amount'])}</span>
          <span>{pick(['الحالة', 'Status'])}</span>
          <span />
        </div>

        {loading && !data
          ? Array.from({ length: 6 }, (_, i) => (
              <div key={i} className="grid grid-cols-[110px_1fr_1fr_90px] items-center gap-3 border-b border-surface-sunken px-4 py-3.5 wide:grid-cols-[110px_1.2fr_1.2fr_1.3fr_90px_150px]">
                <Skeleton className="h-3" />
                <Skeleton className="h-3 w-[70%]" />
                <Skeleton className="hidden h-3 w-[60%] wide:block" />
                <Skeleton className="hidden h-3 w-[80%] wide:block" />
                <Skeleton className="h-3" />
                <Skeleton className="h-[22px] w-[90px] rounded-pill" />
              </div>
            ))
          : null}

        {shown.map(({ a, chip }) => (
          <BookingRow key={a.id} a={a} chip={chip} />
        ))}

        {data && inTab.length === 0 ? (
          q ? (
            <EmptyState
              icon={IconSearchOff}
              title={pick([`لا نتائج لـ “${query.trim()}”`, `No results for “${query.trim()}”`])}
              body={pick(['تحقّق من رقم المرجع، أو ابحث في كل التبويبات.', 'Check the reference, or search across all tabs.'])}
              action={
                <Button
                  onClick={() => {
                    setQuery('');
                    setTab('all');
                  }}
                >
                  {pick(['مسح البحث', 'Clear search'])}
                </Button>
              }
            />
          ) : (
            <EmptyState icon={IconSearchOff} title={pick(['لا حجوزات هنا', 'No bookings here'])} body={pick(['جرّب تبويباً أو فلتراً آخر.', 'Try another tab or filter.'])} />
          )
        ) : null}

        {inTab.length > 0 ? (
          <div className="flex items-center justify-between px-4 py-2.5 text-[13px] text-ink-2">
            <span>
              {current * PAGE_SIZE + 1}–{Math.min(inTab.length, (current + 1) * PAGE_SIZE)} {pick(['من', 'of'])} {int(inTab.length)}
            </span>
            <div className="flex gap-1.5">
              <PageButton label={pick(['السابق', 'Previous'])} disabled={current === 0} onClick={() => setPage(current - 1)} flip />
              <PageButton label={pick(['التالي', 'Next'])} disabled={current >= pages - 1} onClick={() => setPage(current + 1)} />
            </div>
          </div>
        ) : null}
      </div>
    </Page>
  );
}

function BookingRow({ a, chip }: { a: ApiAppointment; chip: ChipKind }) {
  const { pick, isAr } = useLang();
  const [open, setOpen] = useState(false);
  const unfilled = chip === 'unfilled';
  const type = a.mode === 'ONLINE' ? pick(['أونلاين', 'Online']) : pick(['منزلية', 'Home']);
  const pay = { CASH: pick(['نقداً', 'Cash']), CARD: pick(['بطاقة', 'Card']), CLIQ: 'CliQ', WALLET: pick(['محفظة', 'Wallet']) }[a.paymentMethod];
  const therapistTone = chip === 'unfilled' || chip === 'declined' ? 'text-ink-3' : '';
  const area = isAr ? a.therapist.areaAr : a.therapist.areaEn;

  return (
    <div className={`border-b border-surface-sunken text-sm ${unfilled ? 'bg-error-tint' : 'bg-surface'}`}>
      <div className="hidden grid-cols-[110px_1.2fr_1.2fr_1.3fr_90px_170px_40px] items-center gap-3 px-4 py-[11px] wide:grid">
        <span dir="ltr" className="font-mono text-[13px] font-medium rtl:text-right">
          {bookingRef(a.id)}
        </span>
        <span className="flex min-w-0 flex-col">
          <span className="truncate">{a.patient.name}</span>
          <span className="text-xs text-ink-3">{area}</span>
        </span>
        <span className={`truncate ${therapistTone}`}>{a.therapist.user.name}</span>
        <span className="flex flex-col">
          <span>{dayTime(a.scheduledAt, isAr)}</span>
          <span className="text-xs text-ink-3">
            {type} · {pay}
          </span>
        </span>
        <span className="font-semibold">{amount(total(a))}</span>
        <span>
          <StatusChip kind={chip} />
        </span>
        <RowMenu a={a} />
      </div>

      <button type="button" onClick={() => setOpen(!open)} aria-expanded={open} className="grid w-full grid-cols-[1fr_80px_150px_28px] items-center gap-3 px-4 py-3 text-start wide:hidden">
        <span dir="ltr" className="font-mono text-[13px] font-medium rtl:text-right">
          {bookingRef(a.id)}
        </span>
        <span className="font-semibold">{amount(total(a))}</span>
        <span>
          <StatusChip kind={chip} />
        </span>
        <IconChevronDown size={18} stroke={1.8} className={`text-ink-3 transition-transform ${open ? 'rotate-180' : ''}`} />
      </button>
      {open ? (
        <div className="grid grid-cols-3 gap-3 px-4 pb-3.5 text-[13px] wide:hidden">
          <Detail k={pick(['المريض', 'Patient'])} v={a.patient.name} sub={area} />
          <Detail k={pick(['المعالج', 'Therapist'])} v={a.therapist.user.name} />
          <Detail k={pick(['الوقت والدفع', 'Time & payment'])} v={dayTime(a.scheduledAt, isAr)} sub={`${type} · ${pay}`} />
          <div className="col-span-3 flex gap-2">
            <a href={`tel:${a.patient.phone}`} className="flex h-8 items-center gap-1.5 rounded-[7px] border border-line-strong px-2.5 text-[13px]">
              <IconPhone size={15} stroke={1.8} />
              {pick(['اتصال بالمريض', 'Call patient'])}
            </a>
            <a href={`tel:${a.therapist.user.phone}`} className="flex h-8 items-center gap-1.5 rounded-[7px] border border-line-strong px-2.5 text-[13px]">
              <IconPhone size={15} stroke={1.8} />
              {pick(['اتصال بالمعالج', 'Call therapist'])}
            </a>
          </div>
        </div>
      ) : null}
    </div>
  );
}

function Detail({ k, v, sub }: { k: string; v: string; sub?: string }) {
  return (
    <div className="flex min-w-0 flex-col gap-0.5">
      <span className="text-xs text-ink-3">{k}</span>
      <span className="truncate">{v}</span>
      {sub ? <span className="text-xs text-ink-3">{sub}</span> : null}
    </div>
  );
}

/** Row "…" menu: copy the reference, call either side. */
function RowMenu({ a }: { a: ApiAppointment }) {
  const { pick } = useLang();
  const { showToast } = useToast();
  const [open, setOpen] = useState(false);
  const ref = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (!open) return;
    const close = (e: MouseEvent) => {
      if (!ref.current?.contains(e.target as Node)) setOpen(false);
    };
    document.addEventListener('mousedown', close);
    return () => document.removeEventListener('mousedown', close);
  }, [open]);

  const item = 'flex h-9 w-full items-center gap-2 whitespace-nowrap px-3 text-sm text-ink hover:bg-surface-alt';
  return (
    <div ref={ref} className="relative">
      <button
        type="button"
        onClick={() => setOpen(!open)}
        aria-label={pick(['خيارات', 'Options'])}
        className="flex h-8 w-8 items-center justify-center rounded-[7px] text-ink-3 hover:bg-surface-sunken"
      >
        <IconDots size={18} />
      </button>
      {open ? (
        <div className="absolute end-0 top-9 z-20 min-w-[180px] overflow-hidden rounded-control border border-line bg-surface py-1 shadow-e1">
          <button
            type="button"
            className={item}
            onClick={() => {
              void navigator.clipboard?.writeText(bookingRef(a.id));
              showToast(pick(['نُسخ رقم المرجع', 'Reference copied']));
              setOpen(false);
            }}
          >
            <IconCopy size={16} stroke={1.8} />
            {pick(['نسخ رقم المرجع', 'Copy reference'])}
          </button>
          <a className={item} href={`tel:${a.patient.phone}`}>
            <IconPhone size={16} stroke={1.8} />
            {pick(['اتصال بالمريض', 'Call patient'])}
          </a>
          <a className={item} href={`tel:${a.therapist.user.phone}`}>
            <IconPhone size={16} stroke={1.8} />
            {pick(['اتصال بالمعالج', 'Call therapist'])}
          </a>
        </div>
      ) : null}
    </div>
  );
}

function FilterSelect({ label, value, onChange, options }: { label: string; value: string; onChange: (v: string) => void; options: { value: string; label: string }[] }) {
  const current = options.find((o) => o.value === value)?.label ?? '';
  return (
    <label className="relative flex h-10 shrink-0 cursor-pointer items-center gap-1.5 whitespace-nowrap rounded-control border border-line-strong bg-surface px-3 text-sm">
      {label}: {current}
      <IconChevronDown size={16} stroke={1.8} />
      <select value={value} onChange={(e) => onChange(e.target.value)} aria-label={label} className="absolute inset-0 cursor-pointer opacity-0">
        {options.map((o) => (
          <option key={o.value} value={o.value}>
            {o.label}
          </option>
        ))}
      </select>
    </label>
  );
}

function PageButton({ label, disabled, onClick, flip }: { label: string; disabled: boolean; onClick: () => void; flip?: boolean }) {
  return (
    <button
      type="button"
      aria-label={label}
      disabled={disabled}
      onClick={onClick}
      className="flex h-8 w-8 items-center justify-center rounded-[6px] border border-line-strong disabled:opacity-40"
    >
      <IconChevronRight size={16} stroke={1.8} className={flip ? 'ltr:-scale-x-100' : 'rtl:-scale-x-100'} />
    </button>
  );
}
