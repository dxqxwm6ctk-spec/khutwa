import { useEffect, useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { IconBell, IconBellRinging } from '@tabler/icons-react';
import { useLang } from '../i18n/LangContext';
import { useApi } from '../lib/useApi';
import { fetchAdminNotifications, markAdminNotificationRead, markAllAdminNotificationsRead } from '../lib/adminApi';
import { onAdminNotification } from '../lib/realtime';
import { ago } from '../lib/format';
import { EmptyState } from './ui';
import type { ApiAdminNotification } from '../types';

/** Bell icon + dropdown for the admin dashboard's own notification inbox —
 * separate from the app-facing WhatsApp/push notifications. New rows arrive
 * live over the existing /realtime socket (see realtime.ts), the same
 * channel support:* events already use. */
export function NotificationBell() {
  const { pick, isAr } = useLang();
  const navigate = useNavigate();
  const [open, setOpen] = useState(false);
  const [live, setLive] = useState<ApiAdminNotification[]>([]);
  const ref = useRef<HTMLDivElement>(null);
  const { data, reload } = useApi(fetchAdminNotifications, []);

  useEffect(() => onAdminNotification((n) => setLive((prev) => [n, ...prev])), []);

  useEffect(() => {
    if (!open) return;
    const onClickOutside = (e: MouseEvent) => {
      if (ref.current && !ref.current.contains(e.target as Node)) setOpen(false);
    };
    document.addEventListener('mousedown', onClickOutside);
    return () => document.removeEventListener('mousedown', onClickOutside);
  }, [open]);

  // Merge the live (socket-pushed) list on top of the polled list, deduped
  // by id — a notification created while the dropdown was already loaded
  // shouldn't appear twice once the next reload() picks it up too.
  const seen = new Set<string>();
  const items = [...live, ...(data ?? [])].filter((n) => (seen.has(n.id) ? false : (seen.add(n.id), true)));
  const unread = items.filter((n) => !n.isRead).length;

  // Clicking any notification always goes to the full inbox page — the
  // per-notification [link] (e.g. /users, /verify) isn't used for
  // navigation here, only the dedicated Notifications page reads it.
  const open_ = async (n: ApiAdminNotification) => {
    setOpen(false);
    if (!n.isRead) {
      setLive((prev) => prev.map((x) => (x.id === n.id ? { ...x, isRead: true } : x)));
      await markAdminNotificationRead(n.id).catch(() => {});
      reload();
    }
    navigate('/notifications');
  };

  const markAll = async () => {
    setLive((prev) => prev.map((x) => ({ ...x, isRead: true })));
    await markAllAdminNotificationsRead().catch(() => {});
    reload();
  };

  return (
    <div ref={ref} className="relative">
      <button
        type="button"
        onClick={() => setOpen((v) => !v)}
        aria-label={pick(['الإشعارات', 'Notifications'])}
        className={`relative flex h-10 w-10 shrink-0 items-center justify-center rounded-full border transition-colors ${
          unread || open
            ? 'border-accent bg-accent-soft text-accent-strong'
            : 'border-line-strong bg-surface text-ink hover:bg-surface-alt'
        }`}
      >
        {unread ? <IconBellRinging size={21} stroke={1.9} /> : <IconBell size={21} stroke={1.9} />}
        {unread ? (
          <span className="absolute -end-1 -top-1 flex h-[18px] min-w-[18px] items-center justify-center rounded-pill bg-clay px-1 text-[11px] font-semibold text-white ring-2 ring-surface">
            {unread > 9 ? '9+' : unread}
          </span>
        ) : null}
      </button>

      {open ? (
        // Opens toward the main content (inline-start): the sidebar sits at the
        // screen's inline-start edge, so opening the other way ran off-screen.
        <div className="absolute start-0 top-12 z-40 flex max-h-[70vh] w-[360px] max-w-[calc(100vw-96px)] flex-col overflow-hidden rounded-card border border-line bg-surface shadow-[0_8px_24px_rgba(0,0,0,.16)]">
          <div className="flex items-center justify-between border-b border-line px-3.5 py-2.5">
            <span className="text-sm font-semibold">{pick(['الإشعارات', 'Notifications'])}</span>
            {unread ? (
              <button type="button" onClick={() => void markAll()} className="text-xs font-medium text-accent-strong hover:underline">
                {pick(['تعليم الكل كمقروء', 'Mark all read'])}
              </button>
            ) : null}
          </div>
          <div className="flex-1 overflow-y-auto">
            {items.length === 0 ? (
              <EmptyState icon={IconBell} title={pick(['لا إشعارات', 'No notifications'])} />
            ) : (
              items.map((n) => (
                <button
                  key={n.id}
                  type="button"
                  onClick={() => void open_(n)}
                  className={`flex w-full flex-col gap-0.5 border-b border-surface-sunken px-3.5 py-2.5 text-start hover:bg-surface-alt ${n.isRead ? '' : 'bg-accent-soft/40'}`}
                >
                  <span className="flex items-center gap-1.5 text-sm font-medium">
                    {!n.isRead ? <span className="h-1.5 w-1.5 shrink-0 rounded-full bg-accent" /> : null}
                    {pick([n.titleAr, n.titleEn])}
                  </span>
                  <span className="truncate text-[13px] text-ink-2">{pick([n.bodyAr, n.bodyEn])}</span>
                  <span className="text-xs text-ink-3">{ago(n.createdAt, isAr)}</span>
                </button>
              ))
            )}
          </div>
          <button
            type="button"
            onClick={() => {
              setOpen(false);
              navigate('/notifications');
            }}
            className="border-t border-line px-3.5 py-2.5 text-center text-[13px] font-medium text-accent-strong hover:bg-surface-alt"
          >
            {pick(['عرض كل الإشعارات', 'See all notifications'])}
          </button>
        </div>
      ) : null}
    </div>
  );
}
