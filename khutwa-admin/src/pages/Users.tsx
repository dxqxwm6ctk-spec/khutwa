import { useEffect, useRef, useState } from 'react';
import { IconBan, IconDots, IconEdit, IconReportMoney, IconSearch, IconSearchOff, IconStar, IconTrash, IconUsers } from '@tabler/icons-react';
import { Link } from 'react-router-dom';
import { useLang } from '../i18n/LangContext';
import { useToast } from '../components/ToastContext';
import { useApi } from '../lib/useApi';
import { banUser, deleteUser, fetchUsers, unbanUser, updateUser } from '../lib/adminApi';
import { ago, int, localPhone } from '../lib/format';
import { Avatar, Button, Dialog, EmptyState, ErrorBanner, Page, PageHeader, Pill, Skeleton } from '../components/ui';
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

type DialogState = { kind: 'edit' | 'ban' | 'delete'; user: ApiUser } | null;

/** F · Directory of every account on the platform: patients, therapists and
 * the admin team, searchable by name/phone and filterable by role. Non-admin
 * rows can be edited, banned/unbanned, or soft-deleted from here. */
export function Users() {
  const { pick } = useLang();
  const { showToast } = useToast();
  const [role, setRole] = useState<RoleFilter>('');
  const [query, setQuery] = useState('');
  const [search, setSearch] = useState('');
  const [page, setPage] = useState(0);
  const [dialog, setDialog] = useState<DialogState>(null);
  const [menuFor, setMenuFor] = useState<string | null>(null);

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
        <div className="hidden grid-cols-[1.4fr_1fr_1fr_1.1fr_100px_44px] gap-3 border-b border-line bg-surface-alt px-4 py-2.5 text-xs font-medium text-ink-2 wide:grid">
          <span>{pick(['المستخدم', 'User'])}</span>
          <span>{pick(['الهاتف', 'Phone'])}</span>
          <span>{pick(['الدور', 'Role'])}</span>
          <span>{pick(['تفاصيل إضافية', 'Extra details'])}</span>
          <span>{pick(['تاريخ التسجيل', 'Joined'])}</span>
          <span />
        </div>
        <div className="grid grid-cols-[1fr_80px_80px_36px] gap-3 border-b border-line bg-surface-alt px-4 py-2.5 text-xs font-medium text-ink-2 wide:hidden">
          <span>{pick(['المستخدم', 'User'])}</span>
          <span>{pick(['الدور', 'Role'])}</span>
          <span>{pick(['التسجيل', 'Joined'])}</span>
          <span />
        </div>

        {loading && !data
          ? Array.from({ length: 8 }, (_, i) => (
              <div key={i} className="grid grid-cols-[1fr_80px_80px_36px] items-center gap-3 border-b border-surface-sunken px-4 py-3.5 wide:grid-cols-[1.4fr_1fr_1fr_1.1fr_100px_44px]">
                <Skeleton className="h-3 w-[70%]" />
                <Skeleton className="hidden h-3 w-[60%] wide:block" />
                <Skeleton className="h-[22px] w-[80px] rounded-pill" />
                <Skeleton className="hidden h-3 w-[70%] wide:block" />
                <Skeleton className="h-3 w-[60%]" />
                <span />
              </div>
            ))
          : null}

        {(data?.users ?? []).map((u) => (
          <UserRow
            key={u.id}
            u={u}
            menuOpen={menuFor === u.id}
            onToggleMenu={() => setMenuFor((m) => (m === u.id ? null : u.id))}
            onCloseMenu={() => setMenuFor(null)}
            onEdit={() => setDialog({ kind: 'edit', user: u })}
            onBanToggle={async () => {
              if (u.bannedAt) {
                await unbanUser(u.id).catch((e) => showToast(e instanceof Error ? e.message : pick(['تعذّرت العملية', 'Something went wrong'])));
                reload();
              } else {
                setDialog({ kind: 'ban', user: u });
              }
            }}
            onDelete={() => setDialog({ kind: 'delete', user: u })}
          />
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

      <UserDialogs
        state={dialog}
        onClose={() => setDialog(null)}
        onDone={(message) => {
          setDialog(null);
          if (message) showToast(message);
          reload();
        }}
      />
    </Page>
  );
}

function UserRow({
  u,
  menuOpen,
  onToggleMenu,
  onCloseMenu,
  onEdit,
  onBanToggle,
  onDelete,
}: {
  u: ApiUser;
  menuOpen: boolean;
  onToggleMenu: () => void;
  onCloseMenu: () => void;
  onEdit: () => void;
  onBanToggle: () => void;
  onDelete: () => void;
}) {
  const { pick, isAr, lang } = useLang();
  const displayName = (lang === 'en' && u.nameEn) || u.name;
  const joined = ago(u.createdAt, isAr);
  const menuRef = useRef<HTMLDivElement>(null);
  const canManage = u.role !== 'ADMIN';

  useEffect(() => {
    if (!menuOpen) return;
    const onClickOutside = (e: MouseEvent) => {
      if (menuRef.current && !menuRef.current.contains(e.target as Node)) onCloseMenu();
    };
    document.addEventListener('mousedown', onClickOutside);
    return () => document.removeEventListener('mousedown', onClickOutside);
  }, [menuOpen, onCloseMenu]);

  return (
    <div className="grid grid-cols-[1fr_80px_80px_36px] items-center gap-3 border-b border-surface-sunken px-4 py-3 text-sm wide:grid-cols-[1.4fr_1fr_1fr_1.1fr_100px_44px] wide:py-[11px]">
      <span className="flex min-w-0 items-center gap-2.5">
        <Avatar initials={initialsOf(displayName)} />
        <span className="flex min-w-0 flex-col">
          <span className="flex items-center gap-1.5 truncate font-medium">
            {displayName}
            {u.bannedAt ? <Pill tone="error">{pick(['محظور', 'Banned'])}</Pill> : null}
            {u.therapistProfile?.suspendedAt ? <Pill tone="warning">{pick(['موقوف', 'Suspended'])}</Pill> : null}
          </span>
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

      <span className="relative flex justify-end" ref={menuRef}>
        {canManage ? (
          <>
            <button
              type="button"
              onClick={onToggleMenu}
              aria-label={pick(['خيارات', 'Actions'])}
              className="flex h-8 w-8 items-center justify-center rounded-control text-ink-3 hover:bg-surface-alt hover:text-ink"
            >
              <IconDots size={17} stroke={1.8} />
            </button>
            {menuOpen ? (
              <div className="absolute end-0 top-9 z-10 flex w-[190px] flex-col overflow-hidden rounded-card border border-line bg-surface py-1 text-sm shadow-[0_8px_24px_rgba(0,0,0,.12)]">
                {u.role === 'THERAPIST' && u.therapistProfile ? (
                  <Link to={`/therapists/${u.id}`} onClick={onCloseMenu} className="flex items-center gap-2 px-3 py-2 text-start hover:bg-surface-alt">
                    <IconReportMoney size={16} stroke={1.8} />
                    {pick(['الإيقاف والمستحقات', 'Suspension & dues'])}
                  </Link>
                ) : null}
                <button
                  type="button"
                  onClick={() => {
                    onCloseMenu();
                    onEdit();
                  }}
                  className="flex items-center gap-2 px-3 py-2 text-start hover:bg-surface-alt"
                >
                  <IconEdit size={16} stroke={1.8} />
                  {pick(['تعديل البيانات', 'Edit details'])}
                </button>
                <button
                  type="button"
                  onClick={() => {
                    onCloseMenu();
                    onBanToggle();
                  }}
                  className="flex items-center gap-2 px-3 py-2 text-start hover:bg-surface-alt"
                >
                  <IconBan size={16} stroke={1.8} />
                  {u.bannedAt ? pick(['رفع الحظر', 'Unban']) : pick(['حظر', 'Ban'])}
                </button>
                <button
                  type="button"
                  onClick={() => {
                    onCloseMenu();
                    onDelete();
                  }}
                  className="flex items-center gap-2 px-3 py-2 text-start text-error hover:bg-error-tint"
                >
                  <IconTrash size={16} stroke={1.8} />
                  {pick(['حذف', 'Delete'])}
                </button>
              </div>
            ) : null}
          </>
        ) : null}
      </span>
    </div>
  );
}

function UserDialogs({ state, onClose, onDone }: { state: DialogState; onClose: () => void; onDone: (message?: string) => void }) {
  const { pick } = useLang();
  return (
    <>
      <EditUserDialog
        key={state?.kind === 'edit' ? state.user.id : 'edit-none'}
        open={state?.kind === 'edit'}
        user={state?.kind === 'edit' ? state.user : null}
        onClose={onClose}
        onDone={onDone}
      />
      <BanUserDialog
        key={state?.kind === 'ban' ? state.user.id : 'ban-none'}
        open={state?.kind === 'ban'}
        user={state?.kind === 'ban' ? state.user : null}
        onClose={onClose}
        onDone={onDone}
      />
      <Dialog
        open={state?.kind === 'delete'}
        onClose={onClose}
        title={state?.kind === 'delete' ? pick([`حذف ${state.user.name}؟`, `Delete ${state.user.name}?`]) : ''}
        actions={
          <>
            <Button onClick={onClose}>{pick(['إلغاء', 'Cancel'])}</Button>
            <Button
              variant="danger"
              onClick={async () => {
                if (state?.kind !== 'delete') return;
                try {
                  await deleteUser(state.user.id);
                  onDone(pick(['تم حذف المستخدم', 'User deleted']));
                } catch (e) {
                  onDone(e instanceof Error ? e.message : pick(['تعذّر الحذف', 'Delete failed']));
                }
              }}
            >
              {pick(['حذف نهائي', 'Delete'])}
            </Button>
          </>
        }
      >
        <span className="text-sm leading-relaxed text-ink-2">
          {pick([
            'سيفقد المستخدم القدرة على الدخول وستُخفى بياناته من القائمة. تبقى حجوزاته ومحادثاته وسجلاته المالية محفوظة لأغراض السجلات.',
            "The user loses access and disappears from this list. Their bookings, chats, and financial records stay on file for the record.",
          ])}
        </span>
      </Dialog>
    </>
  );
}

function EditUserDialog({
  open,
  user,
  onClose,
  onDone,
}: {
  open: boolean;
  user: ApiUser | null;
  onClose: () => void;
  onDone: (message?: string) => void;
}) {
  const { pick } = useLang();
  const [name, setName] = useState(user?.name ?? '');
  const [nameEn, setNameEn] = useState(user?.nameEn ?? '');
  const [phone, setPhone] = useState(user?.phone ?? '');
  const [busy, setBusy] = useState(false);
  const [err, setErr] = useState<string | null>(null);

  const phoneChanged = user ? phone.trim() !== user.phone : false;

  return (
    <Dialog
      open={open}
      onClose={onClose}
      title={pick(['تعديل بيانات المستخدم', 'Edit user details'])}
      actions={
        <>
          <Button onClick={onClose}>{pick(['إلغاء', 'Cancel'])}</Button>
          <Button
            variant="primary"
            disabled={busy || !name.trim()}
            onClick={async () => {
              if (!user) return;
              setBusy(true);
              setErr(null);
              try {
                await updateUser(user.id, { name: name.trim(), nameEn: nameEn.trim(), phone: phone.trim() || undefined });
                onDone(pick(['تم حفظ التعديلات', 'Changes saved']));
              } catch (e) {
                setErr(e instanceof Error ? e.message : pick(['تعذّر الحفظ', 'Save failed']));
              } finally {
                setBusy(false);
              }
            }}
          >
            {pick(['حفظ', 'Save'])}
          </Button>
        </>
      }
    >
      <label className="flex flex-col gap-1.5 text-sm">
        <span className="font-medium">{pick(['الاسم (عربي)', 'Name (Arabic)'])}</span>
        <input
          value={name}
          onChange={(e) => setName(e.target.value)}
          dir="auto"
          className="h-10 rounded-control border border-line-strong bg-surface px-2.5 text-sm outline-none focus:border-accent"
        />
      </label>
      <label className="flex flex-col gap-1.5 text-sm">
        <span className="font-medium">{pick(['الاسم (إنجليزي)', 'Name (English)'])}</span>
        <input
          value={nameEn}
          onChange={(e) => setNameEn(e.target.value)}
          dir="ltr"
          className="h-10 rounded-control border border-line-strong bg-surface px-2.5 text-sm outline-none focus:border-accent"
        />
      </label>
      <label className="flex flex-col gap-1.5 text-sm">
        <span className="font-medium">{pick(['رقم الهاتف', 'Phone number'])}</span>
        <input
          value={phone}
          onChange={(e) => setPhone(e.target.value)}
          dir="ltr"
          className="h-10 rounded-control border border-line-strong bg-surface px-2.5 text-sm outline-none focus:border-accent"
        />
      </label>
      {phoneChanged ? (
        <span className="text-[13px] leading-relaxed text-warning">
          {pick([
            'تغيير الرقم يغيّر طريقة دخول المستخدم — سيصله رمز التحقق على الرقم الجديد من الآن فصاعداً.',
            "Changing the number changes how this user logs in — OTP codes will go to the new number from now on.",
          ])}
        </span>
      ) : null}
      {err ? <span className="text-[13px] text-error">{err}</span> : null}
    </Dialog>
  );
}

function BanUserDialog({
  open,
  user,
  onClose,
  onDone,
}: {
  open: boolean;
  user: ApiUser | null;
  onClose: () => void;
  onDone: (message?: string) => void;
}) {
  const { pick } = useLang();
  const [reason, setReason] = useState('');
  const [busy, setBusy] = useState(false);

  return (
    <Dialog
      open={open}
      onClose={onClose}
      title={user ? pick([`حظر ${user.name}`, `Ban ${user.name}`]) : ''}
      actions={
        <>
          <Button onClick={onClose}>{pick(['إلغاء', 'Cancel'])}</Button>
          <Button
            variant="danger"
            disabled={busy}
            onClick={async () => {
              if (!user) return;
              setBusy(true);
              try {
                await banUser(user.id, reason.trim() || undefined);
                onDone(pick(['تم حظر المستخدم', 'User banned']));
              } catch (e) {
                onDone(e instanceof Error ? e.message : pick(['تعذّر الحظر', 'Ban failed']));
              } finally {
                setBusy(false);
              }
            }}
          >
            {pick(['حظر', 'Ban'])}
          </Button>
        </>
      }
    >
      <span className="text-sm leading-relaxed text-ink-2">
        {pick([
          'سيفقد المستخدم القدرة على الدخول فوراً وتُنهى جلساته الحالية.',
          'The user immediately loses access and their current sessions are ended.',
        ])}
      </span>
      <label className="flex flex-col gap-1.5 text-sm">
        <span className="font-medium">{pick(['السبب (اختياري)', 'Reason (optional)'])}</span>
        <textarea
          value={reason}
          onChange={(e) => setReason(e.target.value)}
          maxLength={300}
          rows={3}
          dir="auto"
          className="rounded-control border border-line-strong bg-surface px-2.5 py-2 text-sm outline-none placeholder:text-ink-3 focus:border-accent"
        />
      </label>
    </Dialog>
  );
}
