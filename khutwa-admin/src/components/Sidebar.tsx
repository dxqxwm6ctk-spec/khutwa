import { NavLink, useLocation } from 'react-router-dom';
import {
  IconCalendarEvent,
  IconHeadset,
  IconLayoutDashboard,
  IconLogout,
  IconPhotoCheck,
  IconReceipt,
  IconRosetteDiscountCheck,
  IconSettings,
  IconStar,
  IconUsers,
  type Icon,
} from '@tabler/icons-react';
import { useLang } from '../i18n/LangContext';
import { useAuth } from '../auth/AuthContext';
import { useApi } from '../lib/useApi';
import { fetchInsights, fetchPendingPhotos, fetchSettings, fetchSupportThreads, fetchVerificationQueue } from '../lib/adminApi';
import { initialsOf } from '../lib/format';
import { openFollowUps } from '../lib/followUps';
import { NotificationBell } from './NotificationBell';
import { Logo, Segmented } from './ui';

type NavKey = '/' | '/ops' | '/verify' | '/photos' | '/finance' | '/quality' | '/users' | '/support' | '/settings';

const navItems: { to: NavKey; label: [string, string]; icon: Icon }[] = [
  { to: '/', label: ['نظرة عامة', 'Overview'], icon: IconLayoutDashboard },
  { to: '/ops', label: ['الحجوزات', 'Bookings'], icon: IconCalendarEvent },
  { to: '/verify', label: ['التحقق', 'Verification'], icon: IconRosetteDiscountCheck },
  { to: '/photos', label: ['الصور', 'Photos'], icon: IconPhotoCheck },
  { to: '/finance', label: ['المالية', 'Finance'], icon: IconReceipt },
  { to: '/quality', label: ['الجودة', 'Quality'], icon: IconStar },
  { to: '/users', label: ['المستخدمون', 'Users'], icon: IconUsers },
  { to: '/support', label: ['الدعم', 'Support'], icon: IconHeadset },
  { to: '/settings', label: ['الإعدادات', 'Settings'], icon: IconSettings },
];

/**
 * 248px sidebar on the inline-start side; an icon rail (72px) at ≤1100px.
 * Badges: unfilled requests, applications waiting, open low ratings. They
 * refresh on every navigation so they follow what was just handled.
 */
export function Sidebar() {
  const { pick, lang, setLang } = useLang();
  const { user, logout } = useAuth();
  const { pathname } = useLocation();
  // The queue call doubles as the platform health check.
  const { data: queue, error: apiError, loading, reload } = useApi(fetchVerificationQueue, [pathname]);
  const { data: insights } = useApi(() => fetchInsights('month'), [pathname]);
  const { data: settings } = useApi(fetchSettings, [pathname]);
  const { data: pendingSupport } = useApi(() => fetchSupportThreads('PENDING'), [pathname]);
  const { data: pendingPhotos } = useApi(fetchPendingPhotos, [pathname]);

  const unfilled = insights?.alerts.find((a) => a.kind === 'unfilled')?.count ?? 0;
  const badges: Partial<Record<NavKey, number>> = {
    '/ops': unfilled,
    // Applications waiting on the team (not those waiting on the therapist).
    '/verify': queue?.filter((a) => a.verificationStage !== 'DOCS_MISSING').length ?? 0,
    '/quality': insights && settings ? openFollowUps(insights.quality.lowReviews, settings).length : 0,
    '/support': pendingSupport?.length ?? 0,
    '/photos': pendingPhotos?.length ?? 0,
  };

  return (
    <aside className="sticky top-0 z-30 flex h-screen w-[72px] shrink-0 flex-col border-e border-line bg-surface px-2 py-5 wide:w-[248px] wide:px-3">
      <div className="flex flex-col items-center gap-3 px-2 pb-5 wide:flex-row wide:justify-start wide:gap-2.5">
        <Logo />
        <span className="hidden text-lg font-semibold wide:inline">{pick(['خِطوة', 'Khutwa'])}</span>
        <span className="ms-auto hidden text-xs text-ink-3 wide:inline">{pick(['إدارة', 'Admin'])}</span>
        <NotificationBell />
      </div>

      <nav className="flex flex-col gap-0.5">
        {navItems.map((item) => {
          const badge = badges[item.to] ?? 0;
          return (
            <NavLink
              key={item.to}
              to={item.to}
              end={item.to === '/'}
              title={pick(item.label)}
              className={({ isActive }) =>
                `relative flex h-10 items-center justify-center gap-2.5 rounded-control px-2.5 text-sm wide:justify-start ${
                  isActive ? 'bg-accent-soft font-semibold text-accent-strong' : 'text-ink hover:bg-surface-alt'
                }`
              }
            >
              {({ isActive }) => (
                <>
                  <item.icon size={19} stroke={1.8} className="shrink-0" />
                  <span className="hidden flex-1 wide:inline">{pick(item.label)}</span>
                  {badge ? (
                    <>
                      <span className={`hidden text-xs wide:inline ${isActive ? 'text-accent-strong' : 'text-ink-3'}`}>{badge}</span>
                      <span className="absolute end-3 top-2 h-2 w-2 rounded-full bg-clay wide:hidden" />
                    </>
                  ) : null}
                </>
              )}
            </NavLink>
          );
        })}
      </nav>

      <div className="mt-auto flex flex-col gap-3 wide:px-1">
        {apiError ? (
          <button
            type="button"
            onClick={reload}
            title={pick(['لا يوجد اتصال · إعادة المحاولة', 'Offline · Retry'])}
            className="flex items-center justify-center gap-2 rounded-control bg-error-soft px-2.5 py-2 text-[13px] text-error wide:justify-start"
          >
            <span className="h-2 w-2 shrink-0 rounded-full bg-error" />
            <span className="hidden text-start wide:inline">{pick(['لا يوجد اتصال · إعادة المحاولة', 'Offline · Retry'])}</span>
          </button>
        ) : (
          <div
            title={pick(['المنصة تعمل', 'Platform healthy'])}
            className="flex items-center justify-center gap-2 rounded-control bg-accent-soft px-2.5 py-2 text-[13px] text-accent-strong wide:justify-start"
          >
            <span className={`h-2 w-2 shrink-0 rounded-full ${loading && !queue ? 'bg-line-strong' : 'bg-accent'}`} />
            <span className="hidden wide:inline">{pick(['المنصة تعمل', 'Platform healthy'])}</span>
          </div>
        )}

        <Segmented
          className="hidden wide:flex"
          value={lang}
          onChange={setLang}
          options={[
            { value: 'ar', label: 'عربي' },
            { value: 'en', label: 'English' },
          ]}
        />
        <button
          type="button"
          onClick={() => setLang(lang === 'ar' ? 'en' : 'ar')}
          className="flex h-9 items-center justify-center rounded-control border border-line-strong text-[13px] wide:hidden"
        >
          {lang === 'ar' ? 'EN' : 'ع'}
        </button>

        <div className="flex flex-col items-center gap-2 border-t border-line pt-3 wide:flex-row wide:gap-2.5">
          <div className="flex h-[34px] w-[34px] shrink-0 items-center justify-center rounded-full bg-surface-sunken text-[13px] font-semibold" title={user?.name}>
            {user ? initialsOf(user.name) : '—'}
          </div>
          <div className="hidden min-w-0 flex-1 flex-col wide:flex">
            <span className="truncate text-sm font-medium">{user ? (lang === 'en' && user.nameEn) || user.name : ''}</span>
            <span className="text-xs text-ink-3">{pick(['فريق الإدارة', 'Admin team'])}</span>
          </div>
          <button
            type="button"
            onClick={() => void logout()}
            title={pick(['تسجيل الخروج', 'Log out'])}
            aria-label={pick(['تسجيل الخروج', 'Log out'])}
            className="flex h-8 w-8 shrink-0 items-center justify-center rounded-control text-ink-3 hover:bg-surface-alt hover:text-ink"
          >
            <IconLogout size={17} stroke={1.8} className="rtl:-scale-x-100" />
          </button>
        </div>
      </div>
    </aside>
  );
}
