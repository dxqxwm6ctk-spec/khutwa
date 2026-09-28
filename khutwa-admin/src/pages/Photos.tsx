import { useEffect, useState } from 'react';
import { IconCheck, IconPhotoCheck, IconX } from '@tabler/icons-react';
import { useLang } from '../i18n/LangContext';
import { useToast } from '../components/ToastContext';
import { useApi } from '../lib/useApi';
import { approvePhoto, fetchPendingPhotos, pendingPhotoLink, publishedPhotoUrl, rejectPhoto } from '../lib/adminApi';
import { onAdminNotification } from '../lib/realtime';
import { ago, localPhone } from '../lib/format';
import { Button, Dialog, EmptyState, ErrorBanner, Page, PageHeader, Skeleton } from '../components/ui';
import type { ApiPendingPhoto } from '../types';

const quickReasons: [string, string][] = [
  ['الوجه غير واضح — نحتاج صورة يظهر فيها وجهك بوضوح ومتجهاً للكاميرا.', 'Your face isn’t clear — we need a photo showing your face clearly, facing the camera.'],
  ['الخلفية أو الإضاءة غير مناسبة — استخدم خلفية فاتحة وبسيطة وإضاءة جيدة.', 'The background or lighting isn’t suitable — use a plain, light background and good lighting.'],
  ['الصورة غير مهنية — نرجو صورة بلباس مهني وبدون فلاتر أو نظارات شمسية.', 'The photo isn’t professional — please use professional clothing, no filters or sunglasses.'],
  ['يظهر في الصورة أشخاص آخرون — نحتاج صورتك وحدك.', 'Other people appear in the photo — we need a photo of just you.'],
  ['جودة الصورة منخفضة — ارفع صورة أوضح.', 'The image quality is too low — upload a sharper photo.'],
];

/** Therapists' new profile photos, waiting for approval before patients see them. */
export function Photos() {
  const { pick } = useLang();
  const { showToast } = useToast();
  const { data, loading, error, reload } = useApi(fetchPendingPhotos, []);
  const [rejecting, setRejecting] = useState<ApiPendingPhoto | null>(null);
  const [note, setNote] = useState('');
  const [busy, setBusy] = useState<string | null>(null);

  useEffect(
    () =>
      onAdminNotification((n) => {
        if (n.kind === 'PHOTO_PENDING') reload();
      }),
    [reload],
  );

  const approve = async (p: ApiPendingPhoto) => {
    setBusy(p.therapistId);
    try {
      await approvePhoto(p.therapistId);
      showToast(pick(['تمت الموافقة — الصورة ظاهرة للمرضى الآن', 'Approved — the photo is now shown to patients']));
      reload();
    } catch (e) {
      showToast(e instanceof Error ? e.message : pick(['تعذّرت العملية', 'Something went wrong']));
    } finally {
      setBusy(null);
    }
  };

  const reject = async () => {
    if (!rejecting) return;
    setBusy(rejecting.therapistId);
    try {
      await rejectPhoto(rejecting.therapistId, note.trim());
      showToast(pick(['تم الرفض وإبلاغ المعالج بالسبب', 'Rejected — the therapist was told why']));
      setRejecting(null);
      reload();
    } catch (e) {
      showToast(e instanceof Error ? e.message : pick(['تعذّرت العملية', 'Something went wrong']));
    } finally {
      setBusy(null);
    }
  };

  return (
    <Page gap="gap-[18px]">
      <PageHeader
        title={pick(['الصور الشخصية', 'Profile photos'])}
        subtitle={pick([
          'صور المعالجين الجديدة لا تظهر للمرضى قبل موافقتك.',
          'New therapist photos stay hidden from patients until you approve them.',
        ])}
      />

      {error ? <ErrorBanner message={error} onRetry={reload} /> : null}

      {loading && !data ? (
        <div className="grid grid-cols-1 gap-4 wide:grid-cols-3">
          {Array.from({ length: 3 }, (_, i) => (
            <Skeleton key={i} className="h-[340px] rounded-card" />
          ))}
        </div>
      ) : null}

      {data && data.length === 0 ? (
        <div className="rounded-card border border-line bg-surface">
          <EmptyState
            icon={IconPhotoCheck}
            title={pick(['لا صور بانتظار المراجعة', 'No photos waiting for review'])}
            body={pick(['نعلمك هنا عند رفع معالج صورة جديدة.', 'You’ll see new uploads here as therapists send them.'])}
          />
        </div>
      ) : null}

      {data && data.length > 0 ? (
        <div className="grid grid-cols-1 gap-4 wide:grid-cols-3">
          {data.map((p) => (
            <PhotoCard
              key={`${p.therapistId}-${p.pendingAt}`}
              photo={p}
              busy={busy === p.therapistId}
              onApprove={() => void approve(p)}
              onReject={() => {
                setNote('');
                setRejecting(p);
              }}
            />
          ))}
        </div>
      ) : null}

      <Dialog
        open={rejecting !== null}
        onClose={() => setRejecting(null)}
        title={rejecting ? pick([`رفض صورة ${rejecting.therapist.user.name}`, `Reject ${rejecting.therapist.user.name}'s photo`]) : ''}
        actions={
          <>
            <Button onClick={() => setRejecting(null)}>{pick(['إلغاء', 'Cancel'])}</Button>
            <Button variant="danger" disabled={busy !== null || note.trim().length < 3} onClick={() => void reject()}>
              {pick(['رفض الصورة', 'Reject photo'])}
            </Button>
          </>
        }
      >
        <div className="flex flex-wrap gap-1.5">
          {quickReasons.map((r) => (
            <button
              key={r[1]}
              type="button"
              onClick={() => setNote(pick(r))}
              className="rounded-[6px] border border-line-strong px-2.5 py-1 text-start text-[13px] hover:bg-surface-alt"
            >
              {pick(r).split(' — ')[0]}
            </button>
          ))}
        </div>
        <label className="flex flex-col gap-1.5 text-sm">
          <span className="font-medium">{pick(['السبب (يصل للمعالج)', 'Reason (sent to the therapist)'])}</span>
          <textarea
            value={note}
            onChange={(e) => setNote(e.target.value)}
            maxLength={300}
            rows={3}
            dir="auto"
            className="rounded-control border border-line-strong bg-surface px-2.5 py-2 text-sm outline-none focus:border-accent"
          />
        </label>
        <span className="text-[13px] text-ink-2">
          {pick([
            'يصل السبب للمعالج في التطبيق، ويستطيع رفع صورة أخرى. صورته الحالية (إن وُجدت) تبقى ظاهرة.',
            'The therapist sees the reason in the app and can upload another. Their current photo (if any) stays up.',
          ])}
        </span>
      </Dialog>
    </Page>
  );
}

function PhotoCard({ photo, busy, onApprove, onReject }: { photo: ApiPendingPhoto; busy: boolean; onApprove: () => void; onReject: () => void }) {
  const { pick, isAr, lang } = useLang();
  const [src, setSrc] = useState<string | null>(null);
  const [failed, setFailed] = useState(false);
  const u = photo.therapist.user;
  const name = (lang === 'en' && u.nameEn) || u.name;

  useEffect(() => {
    let cancelled = false;
    pendingPhotoLink(photo.therapistId)
      .then((url) => !cancelled && setSrc(url))
      .catch(() => !cancelled && setFailed(true));
    return () => {
      cancelled = true;
    };
  }, [photo.therapistId, photo.pendingAt]);

  return (
    <div className="flex flex-col overflow-hidden rounded-card border border-line bg-surface">
      <div className="relative aspect-square bg-surface-sunken">
        {src ? (
          <img src={src} alt={name} className="h-full w-full object-cover" onError={() => setFailed(true)} />
        ) : failed ? (
          <span className="absolute inset-0 flex items-center justify-center text-sm text-ink-3">
            {pick(['تعذّر تحميل الصورة', 'Couldn’t load the photo'])}
          </span>
        ) : (
          <Skeleton className="h-full w-full" />
        )}
        {photo.therapist.photoUpdatedAt ? (
          <div className="absolute bottom-2 start-2 flex items-center gap-2 rounded-pill bg-surface/90 py-1 pe-3 ps-1 text-xs text-ink-2 shadow">
            <img
              src={publishedPhotoUrl(photo.therapistId, photo.therapist.photoUpdatedAt)}
              alt=""
              className="h-7 w-7 rounded-full object-cover"
            />
            {pick(['الصورة الحالية', 'Current photo'])}
          </div>
        ) : null}
      </div>
      <div className="flex flex-1 flex-col gap-1 p-4">
        <span className="font-semibold">{name}</span>
        <span className="text-[13px] text-ink-2">{pick([photo.therapist.specialtyAr, photo.therapist.specialtyEn]) || '—'}</span>
        <span className="text-xs text-ink-3" dir="auto">
          {localPhone(u.phone)} · {pick(['رُفعت', 'Uploaded'])} {ago(photo.pendingAt, isAr)}
        </span>
        <div className="mt-3 flex gap-2">
          <Button variant="primary" icon={IconCheck} className="flex-1" disabled={busy || !src} onClick={onApprove}>
            {pick(['موافقة ونشر', 'Approve'])}
          </Button>
          <Button variant="danger" icon={IconX} className="flex-1" disabled={busy} onClick={onReject}>
            {pick(['رفض', 'Reject'])}
          </Button>
        </div>
      </div>
    </div>
  );
}
