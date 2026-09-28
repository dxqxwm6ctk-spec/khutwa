import { useEffect, useState } from 'react';
import { IconSearch, IconSearchOff, IconStar, IconUsers } from '@tabler/icons-react';
import { useLang } from '../i18n/LangContext';
import { useApi } from '../lib/useApi';
import { fetchUsers } from '../lib/adminApi';
import { ago, int, localPhone } from '../lib/format';
import { Avatar, EmptyState, ErrorBanner, Page, PageHeader, Pill, Skeleton } from '../components/ui';
import { initialsOf } from '../lib/format';
import type { ApiUser, ApiUserRole } from '../types';

const PAGE_SIZE = 20;
type RoleFilter = ApiUserRole | '';

const roleLabel: Record<ApiUserRole, [string, string]> = {
  PATIENT: ['مريض', 'Patient'],
  THERAPIST: ['معالج', 'Therapist'],
  ADMIN: ['فريق الإدارة', 'Admin'],
};

const stageLabel: Record<NonNullable<ApiUser['therapistProfile']>['verificationStage'], [string, string]> = {
  NEW: ['جديد', 'New'],
  REVIEW: ['قيد المراجعة', 'In review'],
  DOCS_MISSING: ['مستندات ناقصة', 'Docs missing'],
  APPROVED: ['موثّق', 'Approved'],
  REJECTED: ['مرفوض', 'Rejected'],
};

/** F · Directory of every account on the platform: patients, therapists and
 * the admin team, searchable by name/phone and filterable by role. */
export function Users() {
  const { pick } = useLang();
  const [role, setRole] = useState<RoleFilter>('');
  const [query, setQuery] = useState('');
  const [search, setSearch] = useState('');
  const [page, setPage] = useState(0);

  // Debounce free-text search so we don't hit the API on every keystroke.
  useEffect(() => {
    const t = setTimeout(() => {
      setSearch(query.trim());
      setPage(0);
    }, 300);
    return () => clearTimeout(t);
  }, [query]);

  const { data, loading, error, reload } = useApi(
    () => fetchUsers({ role: role || undefined, search: search || undefined, page, pageSize: PAGE_SIZE }),
    [role, search, page],
  );

  const total = data?.total ?? 0;
  const pages = Math.max(1, Math.ceil(total / PAGE_SIZE));

  const tabs: { key: RoleFilter; label: [string, string] }[] = [
    { key: '', label: ['الكل', 'All'] },
    { key: 'PATIENT', label: ['المرضى', 'Patients'] },
    { key: 'THERAPIST', label: ['المعالجون', 'Therapists'] },
    { key: 'ADMIN', label: ['فريق الإدارة', 'Admin team'] },
  ];

  return (
    <Page gap="gap-[18px]">
      <PageHeader title={pick(['المستخدمون', 'Users'])} subtitle={data ? pick([`${int(total)} مستخدم`, `${int(total)} users`]) : undefined} />

      <div className="flex gap-1 overflow-x-auto border-b border-line">
        {tabs.map((t) => (
          <button
            key={t.key}
            type="button"
            onClick={() => {
              setRole(t.key);
              setPage(0);
            }}
            className={`-mb-px flex h-[42px] items-center gap-1.5 whitespace-nowrap border-b-2 px-3.5 text-sm ${
              role === t.key ? 'border-ink font-semibold text-ink' : 'border-transparent text-ink-2 hover:text-ink'
            }`}
          >
            {pick(t.label)}
          </button>
        ))}
      </div>

      <label className="flex h-10 w-full items-center gap-2 rounded-control border border-line-strong bg-surface px-3 text-sm wide:w-[380px]">
        <IconSearch size={18} stroke={1.8} className="shrink-0 text-ink-3" />
        <input
          value={query}
          onChange={(e) => setQuery(e.target.value)}
          placeholder={pick(['ابحث بالاسم أو رقم الهاتف', 'Search by name or phone'])}
          className="min-w-0 flex-1 bg-transparent outline-none placeholder:text-ink-3"
        />
      </label>

      {error ? <ErrorBanner message={error} onRetry={reload} /> : null}

      <div className="overflow-hidden rounded-card border border-line bg-surface">
        <div className="hidden grid-cols-[1.6fr_1fr_1fr_1.2fr_120px] gap-3 border-b border-line bg-surface-alt px-4 py-2.5 text-xs font-medium text-ink-2 wide:grid">
          <span>{pick(['المستخدم', 'User'])}</span>
          <span>{pick(['الهاتف', 'Phone'])}</span>
          <span>{pick(['الدور', 'Role'])}</span>
          <span>{pick(['تفاصيل إضافية', 'Extra details'])}</span>
          <span>{pick(['تاريخ التسجيل', 'Joined'])}</span>
        </div>
        <div className="grid grid-cols-[1fr_90px_90px] gap-3 border-b border-line bg-surface-alt px-4 py-2.5 text-xs font-medium text-ink-2 wide:hidden">
          <span>{pick(['المستخدم', 'User'])}</span>
          <span>{pick(['الدور', 'Role'])}</span>
          <span>{pick(['التسجيل', 'Joined'])}</span>
        </div>

        {loading && !data
          ? Array.from({ length: 8 }, (_, i) => (
              <div key={i} className="grid grid-cols-[1fr_90px_90px] items-center gap-3 border-b border-surface-sunken px-4 py-3.5 wide:grid-cols-[1.6fr_1fr_1fr_1.2fr_120px]">
                <Skeleton className="h-3 w-[70%]" />
                <Skeleton className="hidden h-3 w-[60%] wide:block" />
                <Skeleton className="h-[22px] w-[80px] rounded-pill" />
                <Skeleton className="hidden h-3 w-[70%] wide:block" />
                <Skeleton className="h-3 w-[60%]" />
              </div>
            ))
          : null}

        {(data?.users ?? []).map((u) => (
          <UserRow key={u.id} u={u} />
        ))}

        {data && data.users.length === 0 ? (
          <EmptyState
            icon={IconSearchOff}
            title={query.trim() ? pick([`لا نتائج لـ “${query.trim()}”`, `No results for “${query.trim()}”`]) : pick(['لا يوجد مستخدمون', 'No users'])}
            body={pick(['جرّب فلتراً آخر أو امسح البحث.', 'Try another filter or clear the search.'])}
          />
        ) : null}

        {data && data.users.length > 0 ? (
          <div className="flex items-center justify-between px-4 py-2.5 text-[13px] text-ink-2">
            <span>
              {page * PAGE_SIZE + 1}–{Math.min(total, (page + 1) * PAGE_SIZE)} {pick(['من', 'of'])} {int(total)}
            </span>
            <div className="flex gap-1.5">
              <button
                type="button"
                disabled={page === 0}
                onClick={() => setPage(page - 1)}
                className="flex h-8 items-center rounded-[6px] border border-line-strong px-3 text-[13px] disabled:opacity-40"
              >
                {pick(['السابق', 'Previous'])}
              </button>
              <button
                type="button"
                disabled={page >= pages - 1}
                onClick={() => setPage(page + 1)}
                className="flex h-8 items-center rounded-[6px] border border-line-strong px-3 text-[13px] disabled:opacity-40"
              >
                {pick(['التالي', 'Next'])}
              </button>
            </div>
          </div>
        ) : null}
      </div>
    </Page>
  );
}

function UserRow({ u }: { u: ApiUser }) {
  const { pick, isAr, lang } = useLang();
  const displayName = (lang === 'en' && u.nameEn) || u.name;
  const joined = ago(u.createdAt, isAr);

  return (
    <div className="grid grid-cols-[1fr_90px_90px] items-center gap-3 border-b border-surface-sunken px-4 py-3 text-sm wide:grid-cols-[1.6fr_1fr_1fr_1.2fr_120px] wide:py-[11px]">
      <span className="flex min-w-0 items-center gap-2.5">
        <Avatar initials={initialsOf(displayName)} />
        <span className="flex min-w-0 flex-col">
          <span className="truncate font-medium">{displayName}</span>
          <span className="truncate text-xs text-ink-3 wide:hidden" dir="ltr">
            {localPhone(u.phone)}
          </span>
        </span>
      </span>

      <span className="hidden text-ink-2 wide:block" dir="ltr">
        {localPhone(u.phone)}
      </span>

      <span>
        <Pill tone={u.role === 'ADMIN' ? 'accent' : 'neutral'}>{pick(roleLabel[u.role])}</Pill>
      </span>

      <span className="hidden truncate text-ink-2 wide:block">
        {u.role === 'THERAPIST' && u.therapistProfile ? (
          <span className="flex items-center gap-3">
            <span>{pick(stageLabel[u.therapistProfile.verificationStage])}</span>
            {u.therapistProfile.verificationStage === 'APPROVED' ? (
              <span className="flex items-center gap-1 text-ink-3">
                <IconStar size={13} stroke={1.8} className="text-warning" />
                {u.therapistProfile.rating.toFixed(1)} · {int(u.therapistProfile.sessionsCount)}
              </span>
            ) : null}
          </span>
        ) : u.role === 'PATIENT' ? (
          <span className="flex items-center gap-1 text-ink-3">
            <IconUsers size={14} stroke={1.8} />
            {pick([`${int(u._count.patientAppointments)} حجز`, `${int(u._count.patientAppointments)} bookings`])}
          </span>
        ) : (
          '—'
        )}
      </span>

      <span className="hidden text-ink-3 wide:block">{joined}</span>
      <span className="text-xs text-ink-3 wide:hidden">{joined}</span>
    </div>
  );
}
