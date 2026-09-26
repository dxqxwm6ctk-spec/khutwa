import { NavLink } from 'react-router-dom';
import { useLang } from '../i18n/LangContext';
import { useAuth } from '../auth/AuthContext';
import { useApi } from '../lib/useApi';
import { fetchVerificationQueue } from '../lib/adminApi';

function initialsOf(name: string): string {
  const parts = name.trim().split(/\s+/).filter(Boolean);
  if (parts.length === 0) return '—';
  if (parts.length === 1) return parts[0].slice(0, 2);
  return `${parts[0][0]}${parts[1][0]}`;
}

const navItems: { to: string; labelKey: 'navOverview' | 'navOps' | 'navVerify' | 'navFinance' | 'navQuality' | 'navSettings'; icon: string }[] = [
  { to: '/', labelKey: 'navOverview', icon: 'M4 13h7V4H4v9zM13 20h7v-9h-7v9zM4 20h7v-4H4v4zM13 8h7V4h-7v4z' },
  { to: '/ops', labelKey: 'navOps', icon: 'M5 5h14a2 2 0 012 2v12a2 2 0 01-2 2H5a2 2 0 01-2-2V7a2 2 0 012-2zM8 3v4M16 3v4M3 11h18' },
  { to: '/verify', labelKey: 'navVerify', icon: 'M12 3l7 3v6c0 4.3-3 7.6-7 8.8C8 19.6 5 16.3 5 12V6l7-3zM9 12l2.2 2.2L15.5 10' },
  { to: '/finance', labelKey: 'navFinance', icon: 'M4 19V9M10 19V5M16 19v-7M22 19H2' },
  { to: '/quality', labelKey: 'navQuality', icon: 'M12 3l2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1L3.2 9.5l6.1-.9z' },
  { to: '/settings', labelKey: 'navSettings', icon: 'M12 15.5a3.5 3.5 0 100-7 3.5 3.5 0 000 7zM19.4 15a7.9 7.9 0 000-6l2-1.2-2-3.4-2 1.2a8 8 0 00-5.2-3L12 .4 8.8 2.6a8 8 0 00-5.2 3l-2-1.2-2 3.4 2 1.2a7.9 7.9 0 000 6l-2 1.2 2 3.4 2-1.2a8 8 0 005.2 3l3.2 2.2 3.2-2.2a8 8 0 005.2-3l2 1.2 2-3.4-2-1.2z' },
];

export function Sidebar() {
  const { t, pick, num, lang, setLang } = useLang();
  const { user, logout } = useAuth();
  // Doubles as the API health check shown in the status card.
  const { data: queue, error: apiError, loading } = useApi(fetchVerificationQueue);
  const badges: Partial<Record<string, number>> = { '/verify': queue?.length ?? 0 };

  return (
    <div className="flex w-[250px] shrink-0 flex-col bg-[#1C1B18] p-4 pt-6 pb-5 text-[#F6F4EF]">
      <div className="flex items-center gap-[11px] px-2 pb-[26px]">
        <div className="flex h-[38px] w-[38px] shrink-0 items-center justify-center rounded-xl border border-white/20 bg-white/[.16] text-[17px] font-semibold">
          خ
        </div>
        <div className="flex min-w-0 flex-col gap-[1px]">
          <div className="text-[16px] font-semibold tracking-[-.2px]">{t('brand')}</div>
          <div className="text-[10px] font-semibold tracking-[1.4px] text-[#E0906F]">{t('console')}</div>
        </div>
      </div>

      <nav className="flex flex-col gap-[3px]">
        {navItems.map((item) => (
          <NavLink
            key={item.to}
            to={item.to}
            end={item.to === '/'}
            className={({ isActive }) =>
              `flex items-center gap-[11px] rounded-xl px-3 py-[11px] text-sm hover:bg-white/[.09] ${
                isActive ? 'bg-white/[.13] font-semibold text-[#F6F4EF]' : 'font-normal text-white/70'
              }`
            }
          >
            {({ isActive }) => (
              <>
                <svg
                  width="18"
                  height="18"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth={isActive ? 2.2 : 1.8}
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  className={isActive ? 'opacity-100' : 'opacity-75'}
                >
                  <path d={item.icon} />
                </svg>
                <span className="flex-1">{t(item.labelKey)}</span>
                {badges[item.to] ? (
                  <div className="rounded-full bg-[#B4613D] px-2 py-[3px] text-[10.5px] font-semibold text-[#F5EBD3]">
                    {num(badges[item.to]!)}
                  </div>
                ) : null}
              </>
            )}
          </NavLink>
        ))}
      </nav>

      <div className="flex-1" />

      <div className="flex flex-col gap-[11px] rounded-2xl border border-white/[.13] bg-white/[.07] p-[14px]">
        <div className="flex items-center justify-between gap-2">
          <div className="text-[11.5px] font-medium text-white/70">{t('systemStatus')}</div>
          <div className="flex items-center gap-[6px]">
            <div className={`h-[7px] w-[7px] rounded-full ${apiError ? 'bg-[#EF8C82]' : 'bg-[#8CC0A2]'}`} />
            <span className={`text-[11px] font-semibold ${apiError ? 'text-[#EF8C82]' : 'text-[#8CC0A2]'}`}>
              {loading ? '…' : apiError ? pick(['لا يوجد اتصال', 'Unreachable']) : t('healthy')}
            </span>
          </div>
        </div>
        <div className="h-px bg-white/[.13]" />
        <div className="flex gap-[3px] rounded-[11px] bg-white/10 p-[3px]">
          {(['ar', 'en'] as const).map((l) => (
            <button
              key={l}
              onClick={() => setLang(l)}
              className={`flex-1 rounded-[9px] py-[7px] text-xs font-semibold ${
                lang === l ? 'bg-[#2F5B45] text-[#F6F4EF]' : 'text-white/60'
              }`}
            >
              {l === 'ar' ? pick(['عربي', 'ع']) : 'EN'}
            </button>
          ))}
        </div>
      </div>

      <div className="flex items-center gap-[10px] px-2 pt-[14px]">
        <div className="flex h-[34px] w-[34px] shrink-0 items-center justify-center rounded-[11px] bg-[#B4613D] text-xs font-semibold text-[#F5EBD3]">
          {user ? initialsOf(user.name) : t('ownerInitials')}
        </div>
        <div className="flex min-w-0 flex-1 flex-col gap-[1px]">
          <div className="truncate text-[12.5px] font-semibold">{user?.name ?? t('ownerName')}</div>
          <div className="text-[10.5px] font-light text-white/55">{t('ownerRole')}</div>
        </div>
        <button
          onClick={() => void logout()}
          title={t('logout')}
          className="flex h-8 w-8 shrink-0 items-center justify-center rounded-lg text-white/55 hover:bg-white/[.09] hover:text-white/85"
        >
          <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
            <path d="M9 21H5a2 2 0 01-2-2V5a2 2 0 012-2h4M16 17l5-5-5-5M21 12H9" />
          </svg>
        </button>
      </div>
    </div>
  );
}
