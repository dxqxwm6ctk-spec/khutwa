import { useEffect, useRef, type ButtonHTMLAttributes, type ReactNode } from 'react';
import {
  IconAlertTriangle,
  IconArrowDownRight,
  IconArrowUpRight,
  IconCar,
  IconCheck,
  IconCircleCheck,
  IconClock,
  IconHourglassOff,
  IconMapPin,
  IconMinus,
  IconPlayerPlay,
  IconX,
  type Icon,
} from '@tabler/icons-react';
import { useLang } from '../i18n/LangContext';

// Shared building blocks for the dashboard pages, following
// docs/design_handoff_khutwa (admin: 8px controls, 12px cards).

/** The Khutwa mark: two steps and a clay dot. */
export function Logo({ size = 28 }: { size?: number }) {
  return (
    <div className="relative shrink-0" style={{ width: size, height: size }} aria-hidden>
      <div className="absolute rounded-l-[2px] bg-accent" style={{ left: '10%', top: '56%', width: '38%', height: '34%' }} />
      <div className="absolute rounded-r-[2px] bg-accent" style={{ left: '48%', top: '24%', width: '42%', height: '66%' }} />
      <div className="absolute rounded-full bg-clay" style={{ left: '16%', top: '18%', width: '22%', height: '22%' }} />
    </div>
  );
}

export function Card({ children, className = '' }: { children: ReactNode; className?: string }) {
  return <div className={`rounded-card border border-line bg-surface ${className}`}>{children}</div>;
}

export function CardTitle({ children, aside }: { children: ReactNode; aside?: ReactNode }) {
  return (
    <div className="flex items-center justify-between gap-3">
      <span className="text-base font-semibold">{children}</span>
      {aside ? <span className="text-[13px] text-ink-2">{aside}</span> : null}
    </div>
  );
}

/** Page title row: 26/600 title, optional subtitle, trailing actions. */
export function PageHeader({ title, subtitle, children }: { title: string; subtitle?: ReactNode; children?: ReactNode }) {
  return (
    <div className="flex flex-wrap items-center justify-between gap-3">
      <div className="flex min-w-0 flex-col gap-0.5">
        <h1 className="m-0 text-[26px] font-semibold">{title}</h1>
        {subtitle ? <span className="text-sm text-ink-2">{subtitle}</span> : null}
      </div>
      {children ? <div className="flex flex-wrap items-center gap-2.5">{children}</div> : null}
    </div>
  );
}

/** Main-area wrapper with the page padding (28/32 on desktop). */
export function Page({ children, gap = 'gap-6' }: { children: ReactNode; gap?: string }) {
  return <div className={`animate-fadeIn flex min-w-0 flex-col px-5 py-6 wide:px-8 wide:py-7 ${gap}`}>{children}</div>;
}

type ButtonVariant = 'primary' | 'secondary' | 'dark' | 'danger';

const buttonStyles: Record<ButtonVariant, string> = {
  primary: 'bg-accent text-on-accent font-semibold hover:bg-accent-strong',
  secondary: 'border border-line-strong bg-surface text-ink font-medium hover:bg-surface-alt',
  dark: 'bg-ink text-on-accent font-medium hover:opacity-90',
  danger: 'border border-error-line bg-surface text-error font-medium hover:bg-error-tint',
};

export function Button({
  variant = 'secondary',
  size = 40,
  icon: Ico,
  children,
  className = '',
  ...rest
}: ButtonHTMLAttributes<HTMLButtonElement> & { variant?: ButtonVariant; size?: 32 | 36 | 40 | 44 | 48; icon?: Icon }) {
  const h = { 32: 'h-8 px-2.5 text-[13px] rounded-[7px]', 36: 'h-9 px-3 text-[13px] rounded-control', 40: 'h-10 px-3.5 text-sm rounded-control', 44: 'h-11 px-4 text-[15px] rounded-[10px]', 48: 'h-12 px-4 text-[15px] rounded-[10px]' }[size];
  return (
    <button
      type="button"
      {...rest}
      className={`inline-flex shrink-0 items-center justify-center gap-1.5 whitespace-nowrap transition-colors disabled:cursor-not-allowed disabled:border-transparent disabled:bg-surface-sunken disabled:text-ink-disabled ${h} ${buttonStyles[variant]} ${className}`}
    >
      {Ico ? <Ico size={size >= 44 ? 18 : 17} stroke={1.8} /> : null}
      {children}
    </button>
  );
}

/** Segmented control: 1px lineStrong frame, selected segment filled `ink`. */
export function Segmented<T extends string>({
  options,
  value,
  onChange,
  className = '',
}: {
  options: { value: T; label: string }[];
  value: T;
  onChange: (v: T) => void;
  className?: string;
}) {
  return (
    <div className={`flex gap-0.5 rounded-control border border-line-strong bg-surface p-0.5 text-sm ${className}`}>
      {options.map((o) => (
        <button
          key={o.value}
          type="button"
          onClick={() => onChange(o.value)}
          aria-pressed={o.value === value}
          className={`flex h-[34px] flex-1 items-center justify-center whitespace-nowrap rounded-[6px] px-3.5 ${
            o.value === value ? 'bg-ink text-on-accent' : 'text-ink hover:bg-surface-alt'
          }`}
        >
          {o.label}
        </button>
      ))}
    </div>
  );
}

/** 44×26 switch. The "on" knob sits at the inline end (left in RTL). */
export function Switch({ on, onChange, label, disabled }: { on: boolean; onChange: (v: boolean) => void; label: string; disabled?: boolean }) {
  return (
    <button
      type="button"
      role="switch"
      aria-checked={on}
      aria-label={label}
      disabled={disabled}
      onClick={() => onChange(!on)}
      className={`flex h-[26px] w-11 shrink-0 rounded-pill p-0.5 transition-colors disabled:opacity-50 ${on ? 'justify-end bg-accent' : 'justify-start bg-line-strong'}`}
    >
      <span className="h-[22px] w-[22px] rounded-full bg-white shadow-[0_1px_2px_rgba(0,0,0,.2)]" />
    </button>
  );
}

export function Avatar({ initials, size = 28, className = '' }: { initials: string; size?: number; className?: string }) {
  return (
    <span
      className={`flex shrink-0 items-center justify-center rounded-full bg-surface-sunken font-semibold ${className}`}
      style={{ width: size, height: size, fontSize: Math.round(size * 0.38) }}
    >
      {initials}
    </span>
  );
}

// ---------------------------------------------------------------------------
// KPI strip: cells separated by 1px dividers that also work when the strip
// wraps to 2×2 on a tablet.

export function KpiStrip({ children, cols = 4 }: { children: ReactNode; cols?: 3 | 4 }) {
  return (
    <div
      className={`grid grid-cols-2 gap-px overflow-hidden rounded-card border border-line bg-surface-sunken ${
        cols === 4 ? 'wide:grid-cols-4' : 'wide:grid-cols-3'
      }`}
    >
      {children}
    </div>
  );
}

export function Kpi({ label, value, unit, foot, className = '' }: { label: string; value: ReactNode; unit?: string; foot?: ReactNode; className?: string }) {
  return (
    <div className={`flex min-w-0 flex-col gap-1.5 bg-surface px-5 py-[18px] ${className}`}>
      <span className="text-[13px] text-ink-2">{label}</span>
      <span className="text-[28px] font-semibold tracking-[-0.01em]">
        {value}
        {unit ? <span className="text-sm font-normal text-ink-2"> {unit}</span> : null}
      </span>
      {foot}
    </div>
  );
}

/** "↗ +12% vs the previous period". [good] decides the colour, so a rise in
 * cancellations can read as bad. */
export function Delta({ text, dir, good, suffix }: { text: string; dir: 'up' | 'down' | 'flat'; good?: boolean; suffix?: string }) {
  const Ico = dir === 'up' ? IconArrowUpRight : dir === 'down' ? IconArrowDownRight : IconMinus;
  const color = dir === 'flat' || good === undefined ? 'text-ink-2' : good ? 'text-accent-strong' : 'text-error';
  return (
    <span className={`flex flex-wrap items-center gap-1 text-[13px] font-medium ${color}`}>
      <Ico size={15} stroke={2} />
      <span dir="ltr">{text}</span>
      {suffix ? <span className="font-normal text-ink-3">{suffix}</span> : null}
    </span>
  );
}

// ---------------------------------------------------------------------------
// Booking status chips (README "Status chips", admin sizing).

export type ChipKind = 'pending' | 'confirmed' | 'way' | 'arrived' | 'session' | 'done' | 'cancelled' | 'unfilled' | 'declined';

const chipStyle: Record<ChipKind, { cls: string; icon?: Icon; ar: string; en: string }> = {
  pending: { cls: 'bg-warning-soft text-warning border-warning-soft', icon: IconClock, ar: 'بانتظار القبول', en: 'Awaiting therapist' },
  confirmed: { cls: 'bg-accent-soft text-accent-strong border-accent-soft', icon: IconCheck, ar: 'مؤكد', en: 'Confirmed' },
  way: { cls: 'bg-info-soft text-info border-info-soft', icon: IconCar, ar: 'في الطريق', en: 'On the way' },
  arrived: { cls: 'bg-info-soft text-info border-info-soft', icon: IconMapPin, ar: 'وصل', en: 'Arrived' },
  session: { cls: 'bg-accent text-on-accent border-accent', icon: IconPlayerPlay, ar: 'الجلسة جارية', en: 'In session' },
  done: { cls: 'bg-surface-sunken text-ink border-surface-sunken', icon: IconCircleCheck, ar: 'مكتملة', en: 'Completed' },
  cancelled: { cls: 'bg-error-soft text-error border-error-soft', icon: IconX, ar: 'ملغاة', en: 'Cancelled' },
  unfilled: { cls: 'bg-surface text-error border-error-line', icon: IconAlertTriangle, ar: 'لم يُلبَّ', en: 'Unfilled' },
  declined: { cls: 'bg-surface text-ink-2 border-line-strong', icon: IconHourglassOff, ar: 'مرفوض', en: 'Declined' },
};

export function StatusChip({ kind }: { kind: ChipKind }) {
  const { isAr } = useLang();
  const s = chipStyle[kind];
  const Ico = s.icon;
  return (
    <span className={`inline-flex h-[26px] items-center gap-[5px] whitespace-nowrap rounded-pill border px-[9px] text-xs font-medium ${s.cls}`}>
      {Ico ? <Ico size={14} stroke={2} /> : null}
      {isAr ? s.ar : s.en}
    </span>
  );
}

/** A small pill for owed / received and similar two-state labels. */
export function Pill({ tone, children }: { tone: 'warning' | 'accent' | 'error' | 'neutral'; children: ReactNode }) {
  const cls = {
    warning: 'bg-warning-soft text-warning',
    accent: 'bg-accent-soft text-accent-strong',
    error: 'bg-error-soft text-error',
    neutral: 'bg-surface-sunken text-ink-2',
  }[tone];
  return <span className={`inline-flex h-6 items-center whitespace-nowrap rounded-pill px-2 text-xs font-medium ${cls}`}>{children}</span>;
}

// ---------------------------------------------------------------------------
// States

export function Skeleton({ className = '' }: { className?: string }) {
  return <span className={`animate-shimmer block rounded-[4px] bg-surface-sunken ${className}`} />;
}

export function EmptyState({ icon: Ico, title, body, action }: { icon: Icon; title: string; body?: string; action?: ReactNode }) {
  return (
    <div className="flex flex-col items-center gap-2.5 px-6 py-10 text-center">
      <span className="flex h-12 w-12 items-center justify-center rounded-full bg-surface-sunken text-ink-2">
        <Ico size={24} stroke={1.8} />
      </span>
      <span className="text-[17px] font-semibold">{title}</span>
      {body ? <span className="max-w-[420px] text-sm leading-relaxed text-ink-2">{body}</span> : null}
      {action ? <div className="mt-1">{action}</div> : null}
    </div>
  );
}

export function ErrorBanner({ message, onRetry }: { message: string; onRetry?: () => void }) {
  const { isAr } = useLang();
  return (
    <div className="flex items-center gap-3 rounded-control border border-error-line bg-error-soft px-3.5 py-2.5 text-sm text-error-ink">
      <IconAlertTriangle size={18} stroke={1.8} className="shrink-0 text-error" />
      <span className="flex-1">{message}</span>
      {onRetry ? (
        <button type="button" onClick={onRetry} className="font-medium text-error underline-offset-2 hover:underline">
          {isAr ? 'إعادة المحاولة' : 'Retry'}
        </button>
      ) : null}
    </div>
  );
}

// ---------------------------------------------------------------------------
// Dialog

/**
 * A modal on the native <dialog> element: focus is trapped, Esc and a click
 * on the backdrop close it, and the page behind is inert.
 */
export function Dialog({
  open,
  onClose,
  title,
  children,
  actions,
}: {
  open: boolean;
  onClose: () => void;
  title: string;
  children: ReactNode;
  actions: ReactNode;
}) {
  const ref = useRef<HTMLDialogElement>(null);
  useEffect(() => {
    const d = ref.current;
    if (!d) return;
    if (open && !d.open) d.showModal();
    if (!open && d.open) d.close();
  }, [open]);
  return (
    <dialog
      ref={ref}
      onClose={onClose}
      onClick={(e) => {
        if (e.target === ref.current) onClose();
      }}
      className="m-auto w-[min(520px,calc(100vw-32px))] rounded-[14px] border border-line bg-surface p-0 text-ink backdrop:bg-scrim"
    >
      {open ? (
        <div className="flex flex-col gap-4 p-5">
          <span className="text-lg font-semibold">{title}</span>
          {children}
          <div className="flex flex-wrap justify-end gap-2.5 pt-1">{actions}</div>
        </div>
      ) : null}
    </dialog>
  );
}
