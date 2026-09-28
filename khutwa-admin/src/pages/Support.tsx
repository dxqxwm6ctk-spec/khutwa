import { useEffect, useRef, useState } from 'react';
import { IconCheck, IconHeadset, IconLock, IconSend, IconX } from '@tabler/icons-react';
import { useLang } from '../i18n/LangContext';
import { useToast } from '../components/ToastContext';
import { useApi } from '../lib/useApi';
import { acceptSupportThread, closeSupportThread, fetchSupportThread, fetchSupportThreads, sendSupportMessage } from '../lib/adminApi';
import { clockTime, initialsOf } from '../lib/format';
import { Avatar, Button, EmptyState, ErrorBanner, Page, Pill, Skeleton } from '../components/ui';
import type { ApiSupportThread, SupportThreadStatus } from '../types';

const REFRESH_MS = 15_000;

const tabLabel: Record<SupportThreadStatus, [string, string]> = {
  PENDING: ['بانتظار القبول', 'Awaiting acceptance'],
  ACTIVE: ['نشطة', 'Active'],
  CLOSED: ['مغلقة', 'Closed'],
};

/** G · Support inbox: one conversation per user with the admin team. Users
 * can send up to 3 messages before an admin accepts; from there it's a
 * normal back-and-forth until an admin closes it. */
export function Support() {
  const { pick } = useLang();
  const { showToast } = useToast();
  const [tab, setTab] = useState<SupportThreadStatus>('PENDING');
  const [selectedId, setSelectedId] = useState<string | null>(null);

  const { data: threads, loading, error, reload } = useApi(() => fetchSupportThreads(tab), [tab]);

  useEffect(() => {
    const t = setInterval(reload, REFRESH_MS);
    return () => clearInterval(t);
  }, [reload]);

  // The selection stays valid as the list refreshes or the tab changes:
  // fall back to the first thread once the explicit pick no longer exists.
  const selected = threads?.find((t) => t.id === selectedId) ?? threads?.[0] ?? null;

  const tabs: SupportThreadStatus[] = ['PENDING', 'ACTIVE', 'CLOSED'];

  return (
    <Page gap="gap-[18px]">
      <h1 className="m-0 text-[26px] font-semibold">{pick(['الدعم', 'Support'])}</h1>

      <div className="flex gap-1 border-b border-line">
        {tabs.map((t) => (
          <button
            key={t}
            type="button"
            onClick={() => {
              setTab(t);
              setSelectedId(null);
            }}
            className={`-mb-px flex h-[42px] items-center gap-1.5 whitespace-nowrap border-b-2 px-3.5 text-sm ${
              tab === t ? 'border-ink font-semibold text-ink' : 'border-transparent text-ink-2 hover:text-ink'
            }`}
          >
            {pick(tabLabel[t])}
          </button>
        ))}
      </div>

      {error ? <ErrorBanner message={error} onRetry={reload} /> : null}

      <div className="grid min-h-[560px] grid-cols-1 gap-4 wide:grid-cols-[340px_1fr]">
        <div className="overflow-hidden rounded-card border border-line bg-surface">
          {loading && !threads
            ? Array.from({ length: 5 }, (_, i) => (
                <div key={i} className="flex items-center gap-2.5 border-b border-surface-sunken px-4 py-3.5">
                  <Skeleton className="h-9 w-9 rounded-full" />
                  <div className="flex flex-1 flex-col gap-1.5">
                    <Skeleton className="h-3 w-[60%]" />
                    <Skeleton className="h-3 w-[80%]" />
                  </div>
                </div>
              ))
            : null}

          {threads?.map((t) => (
            <ThreadRow key={t.id} thread={t} selected={t.id === selected?.id} onClick={() => setSelectedId(t.id)} />
          ))}

          {threads && threads.length === 0 ? (
            <EmptyState icon={IconHeadset} title={pick(['لا محادثات هنا', 'No conversations here'])} body={pick(['جرّب تبويباً آخر.', 'Try another tab.'])} />
          ) : null}
        </div>

        <div className="rounded-card border border-line bg-surface">
          {selected ? (
            <ThreadPanel threadId={selected.id} onChanged={reload} onToast={showToast} />
          ) : (
            <div className="flex h-full min-h-[400px] items-center justify-center">
              <EmptyState icon={IconHeadset} title={pick(['اختر محادثة', 'Select a conversation'])} />
            </div>
          )}
        </div>
      </div>
    </Page>
  );
}

function ThreadRow({ thread, selected, onClick }: { thread: ApiSupportThread; selected: boolean; onClick: () => void }) {
  const { lang } = useLang();
  const name = (lang === 'en' && thread.user.nameEn) || thread.user.name;
  const last = thread.messages[0];
  return (
    <button
      type="button"
      onClick={onClick}
      className={`flex w-full items-center gap-2.5 border-b border-surface-sunken px-4 py-3 text-start ${selected ? 'bg-surface-alt' : 'hover:bg-surface-alt'}`}
    >
      <Avatar initials={initialsOf(name)} size={36} />
      <span className="flex min-w-0 flex-1 flex-col">
        <span className="truncate text-sm font-medium">{name}</span>
        <span className="truncate text-xs text-ink-3">{last ? last.text : ''}</span>
      </span>
      {thread._count ? <span className="shrink-0 text-xs text-ink-3">{thread._count.messages}</span> : null}
    </button>
  );
}

function ThreadPanel({ threadId, onChanged, onToast }: { threadId: string; onChanged: () => void; onToast: (m: string) => void }) {
  const { pick, isAr, lang } = useLang();
  const { data: thread, loading, error, reload } = useApi(() => fetchSupportThread(threadId), [threadId]);
  const [text, setText] = useState('');
  const [busy, setBusy] = useState(false);
  const bottomRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const t = setInterval(reload, REFRESH_MS);
    return () => clearInterval(t);
  }, [reload]);

  useEffect(() => {
    bottomRef.current?.scrollIntoView({ block: 'end' });
  }, [thread?.messages.length]);

  if (loading && !thread) return <div className="p-5"><Skeleton className="h-6 w-40" /></div>;
  if (!thread) return null;

  const name = (lang === 'en' && thread.user.nameEn) || thread.user.name;
  const closed = thread.status === 'CLOSED';
  const pending = thread.status === 'PENDING';

  const send = async () => {
    const body = text.trim();
    if (!body || busy) return;
    setBusy(true);
    try {
      setText('');
      await sendSupportMessage(threadId, body);
      reload();
    } catch (e) {
      onToast(e instanceof Error ? e.message : pick(['تعذّر الإرسال', 'Failed to send']));
    } finally {
      setBusy(false);
    }
  };

  const accept = async () => {
    setBusy(true);
    try {
      await acceptSupportThread(threadId);
      reload();
      onChanged();
      onToast(pick(['تم قبول المحادثة', 'Conversation accepted']));
    } catch (e) {
      onToast(e instanceof Error ? e.message : pick(['تعذّرت العملية', 'Something went wrong']));
    } finally {
      setBusy(false);
    }
  };

  const close = async () => {
    setBusy(true);
    try {
      await closeSupportThread(threadId);
      reload();
      onChanged();
      onToast(pick(['تم إنهاء المحادثة', 'Conversation closed']));
    } catch (e) {
      onToast(e instanceof Error ? e.message : pick(['تعذّرت العملية', 'Something went wrong']));
    } finally {
      setBusy(false);
    }
  };

  return (
    <div className="flex h-full min-h-[560px] flex-col">
      <div className="flex items-center justify-between gap-3 border-b border-line px-5 py-3.5">
        <span className="flex items-center gap-2.5">
          <Avatar initials={initialsOf(name)} size={36} />
          <span className="flex flex-col">
            <span className="text-sm font-semibold">{name}</span>
            <span className="text-xs text-ink-3" dir="ltr">{thread.user.phone}</span>
          </span>
        </span>
        <span className="flex items-center gap-2">
          <Pill tone={thread.status === 'ACTIVE' ? 'accent' : thread.status === 'PENDING' ? 'warning' : 'neutral'}>{pick(tabLabel[thread.status])}</Pill>
          {pending ? (
            <Button variant="primary" size={36} icon={IconCheck} onClick={accept} disabled={busy}>
              {pick(['قبول', 'Accept'])}
            </Button>
          ) : null}
          {!closed ? (
            <Button variant="danger" size={36} icon={IconX} onClick={close} disabled={busy}>
              {pick(['إنهاء', 'Close'])}
            </Button>
          ) : null}
        </span>
      </div>

      {error ? <div className="p-3"><ErrorBanner message={error} onRetry={reload} /></div> : null}

      <div className="flex-1 space-y-3 overflow-y-auto px-5 py-4">
        {thread.messages.map((m) => (
          <div key={m.id} className={`flex ${m.fromAdmin ? 'justify-end' : 'justify-start'}`}>
            <div
              className={`max-w-[70%] rounded-[14px] px-3.5 py-2.5 text-sm ${
                m.fromAdmin ? 'bg-accent text-on-accent' : 'bg-surface-alt text-ink'
              }`}
            >
              <span className="block whitespace-pre-wrap">{m.text}</span>
              <span className={`mt-1 block text-[11px] ${m.fromAdmin ? 'text-on-accent/70' : 'text-ink-3'}`}>{clockTime(m.createdAt, isAr)}</span>
            </div>
          </div>
        ))}
        {thread.messages.length === 0 ? (
          <div className="flex h-full items-center justify-center text-sm text-ink-3">{pick(['لا رسائل بعد', 'No messages yet'])}</div>
        ) : null}
        <div ref={bottomRef} />
      </div>

      <div className="border-t border-line p-3.5">
        {closed ? (
          <div className="flex items-center justify-center gap-2 py-2 text-sm text-ink-3">
            <IconLock size={16} stroke={1.8} />
            {pick(['هذه المحادثة مغلقة', 'This conversation is closed'])}
          </div>
        ) : (
          <div className="flex items-end gap-2">
            <textarea
              value={text}
              onChange={(e) => setText(e.target.value)}
              onKeyDown={(e) => {
                if (e.key === 'Enter' && !e.shiftKey) {
                  e.preventDefault();
                  void send();
                }
              }}
              rows={1}
              placeholder={pick(['اكتب رسالة…', 'Write a message…'])}
              className="max-h-32 min-h-[40px] flex-1 resize-none rounded-control border border-line-strong bg-surface px-3 py-2 text-sm outline-none placeholder:text-ink-3"
            />
            <Button variant="primary" size={40} icon={IconSend} onClick={send} disabled={busy || !text.trim()}>
              {pick(['إرسال', 'Send'])}
            </Button>
          </div>
        )}
      </div>
    </div>
  );
}
