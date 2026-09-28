import { useEffect, useState } from 'react';
import { IconBell } from '@tabler/icons-react';
import { useLang } from '../i18n/LangContext';
import { useApi } from '../lib/useApi';
import { fetchAdminNotifications, markAdminNotificationRead, markAllAdminNotificationsRead } from '../lib/adminApi';
import { onAdminNotification } from '../lib/realtime';
import { ago } from '../lib/format';
import { Button, EmptyState, ErrorBanner, Page, PageHeader, Skeleton } from '../components/ui';
import type { ApiAdminNotification } from '../types';

/** Full history of the dashboard's own notification inbox — the page the
 * bell icon (Sidebar) opens on click. */
export function Notifications() {
  const { pick, isAr } = useLang();
  const [live, setLive] = useState<ApiAdminNotification[]>([]);
  const { data, loading, error, reload } = useApi(fetchAdminNotifications, []);

  useEffect(() => onAdminNotification((n) => setLive((prev) => [n, ...prev])), []);

  const seen = new Set<string>();
  const items = [...live, ...(data ?? [])].filter((n) => (seen.has(n.id) ? false : (seen.add(n.id), true)));
  const unread = items.filter((n) => !n.isRead).length;

  const markOne = async (n: ApiAdminNotification) => {
    if (n.isRead) return;
    setLive((prev) => prev.map((x) => (x.id === n.id ? { ...x, isRead: true } : x)));
    await markAdminNotificationRead(n.id).catch(() => {});
    reload();
  };

  const markAll = async () => {
    setLive((prev) => prev.map((x) => ({ ...x, isRead: true })));
    await markAllAdminNotificationsRead().catch(() => {});
    reload();
  };

  return (
    <Page gap="gap-[18px]">
      <PageHeader
        title={pick(['الإشعارات', 'Notifications'])}
        subtitle={data ? pick([`${items.length} إشعار`, `${items.length} notifications`]) : undefined}
      >
        {unread ? (
          <Button onClick={() => void markAll()}>{pick(['تعليم الكل كمقروء', 'Mark all read'])}</Button>
        ) : null}
      </PageHeader>

      {error ? <ErrorBanner message={error} onRetry={reload} /> : null}

      <div className="overflow-hidden rounded-card border border-line bg-surface">
        {loading && !data
          ? Array.from({ length: 6 }, (_, i) => (
              <div key={i} className="flex flex-col gap-1.5 border-b border-surface-sunken px-4 py-3.5">
                <Skeleton className="h-3 w-[40%]" />
                <Skeleton className="h-3 w-[70%]" />
              </div>
            ))
          : null}

        {items.map((n) => (
          <button
            key={n.id}
            type="button"
            onClick={() => void markOne(n)}
            className={`flex w-full flex-col gap-1 border-b border-surface-sunken px-4 py-3.5 text-start hover:bg-surface-alt ${n.isRead ? '' : 'bg-accent-soft/40'}`}
          >
            <span className="flex items-center gap-2 text-sm font-medium">
              {!n.isRead ? <span className="h-1.5 w-1.5 shrink-0 rounded-full bg-accent" /> : null}
              {pick([n.titleAr, n.titleEn])}
            </span>
            <span className="text-[13px] text-ink-2">{pick([n.bodyAr, n.bodyEn])}</span>
            <span className="text-xs text-ink-3">{ago(n.createdAt, isAr)}</span>
          </button>
        ))}

        {data && items.length === 0 ? (
          <EmptyState icon={IconBell} title={pick(['لا إشعارات بعد', 'No notifications yet'])} />
        ) : null}
      </div>
    </Page>
  );
}
