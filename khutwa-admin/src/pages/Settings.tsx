import { useState } from 'react';
import { IconInfoCircle, IconPlus, IconTrash } from '@tabler/icons-react';
import { useLang } from '../i18n/LangContext';
import { useToast } from '../components/ToastContext';
import { useAuth } from '../auth/AuthContext';
import { useApi } from '../lib/useApi';
import { addZone, fetchSettings, fetchTeam, fetchZones, inviteTeamMember, removeTeamMember, setZoneActive, updateSettings } from '../lib/adminApi';
import { currency, initialsOf, localPhone } from '../lib/format';
import { Avatar, Button, Card, ErrorBanner, Page, Skeleton, Switch } from '../components/ui';
import type { ApiZone } from '../types';

// PlatformSetting keys (backend src/config/settings.service.ts has the
// defaults used until something is saved).
const pricing: { key: string; label: [string, string]; unit: '%' | 'jod'; def: string; min: number; max: number }[] = [
  { key: 'commission_home_pct', label: ['عمولة الزيارة المنزلية', 'Home-visit commission'], unit: '%', def: '22', min: 0, max: 60 },
  { key: 'commission_online_pct', label: ['عمولة الجلسة عبر الإنترنت', 'Online-session commission'], unit: '%', def: '15', min: 0, max: 60 },
  { key: 'travel_allowance_jod', label: ['رسوم المواصلات', 'Transport fee'], unit: 'jod', def: '3', min: 0, max: 20 },
  { key: 'late_cancel_fee_jod', label: ['رسوم الإلغاء المتأخر', 'Late-cancellation fee'], unit: 'jod', def: '5', min: 0, max: 50 },
];

const policies: { key: string; def: boolean; title: [string, string]; body: [string, string] }[] = [
  { key: 'allow_family_bookings', def: true, title: ['السماح بالحجز لأفراد العائلة', 'Allow family bookings'], body: ['حجز لشخص آخر من نفس الحساب.', 'Booking for someone else from the same account.'] },
  { key: 'require_home_plan', def: true, title: ['إلزام البرنامج المنزلي لإغلاق الزيارة', 'Require a home plan to close a visit'], body: ['لا تُغلق الزيارة دون تمرين منزلي واحد على الأقل.', 'A visit can’t close without at least one home exercise.'] },
  { key: 'auto_assign_requests', def: false, title: ['إعادة تعيين الطلبات تلقائياً', 'Auto-reassign requests'], body: ['إذا لم يرد المعالج خلال 15 دقيقة أو رفض، يُحوَّل الطلب لأقرب معالج متاح.', 'If the therapist doesn’t answer within 15 minutes or declines, the request goes to the nearest available therapist.'] },
];

/** G · Platform settings: pricing, operating policies, service coverage, team. */
export function Settings() {
  const { pick, isAr } = useLang();
  const { showToast } = useToast();
  const { user } = useAuth();
  const { data: settings, error, reload } = useApi(fetchSettings);
  const { data: zonesData, reload: reloadZones } = useApi(fetchZones);
  const { data: team, reload: reloadTeam } = useApi(fetchTeam);

  // Local changes, layered over what the server returned until it catches up.
  const [priceEdits, setPriceEdits] = useState<Record<string, string>>({});
  const [flagEdits, setFlagEdits] = useState<Record<string, boolean>>({});
  const [zoneEdits, setZoneEdits] = useState<Record<string, boolean>>({});
  const [saving, setSaving] = useState(false);
  const [newZone, setNewZone] = useState({ ar: '', en: '' });
  const [member, setMember] = useState({ name: '', nameEn: '', phone: '' });

  const saved = (key: string, def: string) => settings?.[key] ?? def;
  const prices: Record<string, string> = settings ? { ...Object.fromEntries(pricing.map((p) => [p.key, saved(p.key, p.def)])), ...priceEdits } : {};
  const flags: Record<string, boolean> = {
    ...Object.fromEntries(policies.map((p) => [p.key, settings?.[p.key] === undefined ? p.def : settings[p.key] !== 'false'])),
    ...flagEdits,
  };
  const zones: ApiZone[] | null = zonesData?.map((z) => ({ ...z, active: zoneEdits[z.id] ?? z.active })) ?? null;

  const failed = (e: unknown) => showToast(e instanceof Error ? e.message : pick(['تعذّر الحفظ — تحقّق من الاتصال', 'Could not save — check your connection']), { tone: 'error' });

  const invalid = pricing.filter((p) => {
    const n = Number(prices[p.key]);
    return prices[p.key] === '' || !Number.isFinite(n) || n < p.min || n > p.max;
  });
  const dirty = settings !== null && pricing.some((p) => Number(prices[p.key]) !== Number(saved(p.key, p.def)));

  const savePrices = async () => {
    setSaving(true);
    try {
      await updateSettings(Object.fromEntries(pricing.map((p) => [p.key, String(Number(prices[p.key]))])));
      showToast(pick(['حُفظت الأسعار · تُطبّق على الحجوزات الجديدة', 'Prices saved · they apply to new bookings']));
      reload();
    } catch (e) {
      failed(e);
    } finally {
      setSaving(false);
    }
  };

  const setFlag = async (key: string, on: boolean) => {
    setFlagEdits((f) => ({ ...f, [key]: on }));
    try {
      await updateSettings({ [key]: String(on) });
      showToast(on ? pick(['فُعّلت السياسة', 'Policy turned on']) : pick(['أُوقفت السياسة', 'Policy turned off']));
    } catch (e) {
      setFlagEdits((f) => ({ ...f, [key]: !on }));
      failed(e);
    }
  };

  const setZone = async (z: ApiZone, active: boolean, undoable = true) => {
    setZoneEdits((e) => ({ ...e, [z.id]: active }));
    try {
      await setZoneActive(z.id, active);
      const name = isAr ? z.nameAr : z.nameEn;
      showToast(
        active ? pick([`فُعّلت منطقة ${name}`, `${name} is on`]) : pick([`أُوقفت منطقة ${name} · الحجوزات القائمة لم تتأثر`, `${name} is off · existing bookings are unaffected`]),
        undoable ? { action: { label: pick(['تراجع', 'Undo']), onClick: () => void setZone(z, !active, false) } } : {},
      );
    } catch (e) {
      setZoneEdits((e) => ({ ...e, [z.id]: !active }));
      failed(e);
    }
  };

  const submitZone = async () => {
    try {
      await addZone(newZone.ar.trim(), newZone.en.trim());
      setNewZone({ ar: '', en: '' });
      reloadZones();
    } catch (e) {
      failed(e);
    }
  };

  const phoneOk = /^07\d{8}$/.test(member.phone);
  const invite = async () => {
    try {
      await inviteTeamMember(member.name.trim(), member.nameEn.trim(), `+962${member.phone.slice(1)}`);
      setMember({ name: '', nameEn: '', phone: '' });
      showToast(pick(['أُضيف للفريق — يدخل برقم هاتفه ورمز التحقق', 'Added — they sign in with their phone and a code']));
      reloadTeam();
    } catch (e) {
      failed(e);
    }
  };

  const remove = async (id: string, name: string) => {
    if (!window.confirm(pick([`إزالة ${name} من فريق العمليات؟`, `Remove ${name} from the operations team?`]))) return;
    try {
      await removeTeamMember(id);
      showToast(pick([`أُزيل ${name} من الفريق`, `${name} removed from the team`]));
      reloadTeam();
    } catch (e) {
      failed(e);
    }
  };

  const field = 'h-10 min-w-0 rounded-control border border-line-strong bg-surface px-2.5 text-sm outline-none placeholder:text-ink-3 focus:border-accent';
  const activeCount = zones?.filter((z) => z.active).length ?? 0;

  return (
    <Page gap="gap-5">
      <h1 className="m-0 text-[26px] font-semibold">{pick(['إعدادات المنصة', 'Platform settings'])}</h1>
      {error ? <ErrorBanner message={error} onRetry={reload} /> : null}

      <div className="grid items-start gap-5 wide:grid-cols-2">
        <div className="flex flex-col gap-5">
          <Card className="flex flex-col gap-3.5 px-5 py-[18px]">
            <span className="text-base font-semibold">{pick(['التسعير والعمولة', 'Pricing & commission'])}</span>
            <div className="grid grid-cols-2 gap-3">
              {pricing.map((p) => {
                const bad = invalid.some((x) => x.key === p.key);
                return (
                  <label key={p.key} className="flex flex-col gap-1.5">
                    <span className="text-[13px] font-medium text-ink-2">{pick(p.label)}</span>
                    {settings ? (
                      <span className={`flex h-11 items-center justify-between rounded-control border px-3 focus-within:border-accent ${bad ? 'border-error' : 'border-line-strong'}`}>
                        <input
                          inputMode="decimal"
                          value={prices[p.key] ?? ''}
                          onChange={(e) => setPriceEdits({ ...priceEdits, [p.key]: e.target.value.replace(/[^\d.]/g, '') })}
                          className="w-full min-w-0 bg-transparent text-[15px] font-medium outline-none"
                        />
                        <span className="text-[13px] text-ink-3">{p.unit === '%' ? '%' : currency(isAr)}</span>
                      </span>
                    ) : (
                      <Skeleton className="h-11 w-full rounded-control" />
                    )}
                    {bad ? <span className="text-xs text-error">{pick([`بين ${p.min} و${p.max}`, `Between ${p.min} and ${p.max}`])}</span> : null}
                  </label>
                );
              })}
            </div>
            <div className="flex items-center gap-2 text-[13px] text-ink-2">
              <IconInfoCircle size={16} stroke={1.8} className="shrink-0" />
              {pick(['تُطبّق على الحجوزات الجديدة فقط.', 'Applies to new bookings only.'])}
            </div>
            <Button variant="primary" className="self-start" disabled={!dirty || invalid.length > 0 || saving} onClick={() => void savePrices()}>
              {saving ? pick(['جارٍ الحفظ…', 'Saving…']) : pick(['حفظ التغييرات', 'Save changes'])}
            </Button>
          </Card>

          <Card className="flex flex-col px-5 py-[18px]">
            <span className="pb-1.5 text-base font-semibold">{pick(['سياسات التشغيل', 'Operating policies'])}</span>
            {policies.map((p) => (
              <div key={p.key} className="flex items-center gap-3 border-b border-surface-sunken py-3 last:border-0">
                <div className="flex min-w-0 flex-1 flex-col gap-0.5">
                  <span className="text-sm font-medium">{pick(p.title)}</span>
                  <span className="text-[13px] text-ink-2">{pick(p.body)}</span>
                </div>
                <Switch on={flags[p.key] ?? p.def} disabled={!settings} label={pick(p.title)} onChange={(v) => void setFlag(p.key, v)} />
              </div>
            ))}
          </Card>
        </div>

        <div className="flex flex-col gap-5">
          <Card className="flex flex-col px-5 py-[18px]">
            <div className="flex items-center justify-between gap-3 pb-1.5">
              <span className="text-base font-semibold">{pick(['تغطية الخدمة', 'Service coverage'])}</span>
              {zones ? <span className="text-[13px] text-ink-2">{pick([`${activeCount} من ${zones.length} مناطق مفعّلة`, `${activeCount} of ${zones.length} districts on`])}</span> : null}
            </div>
            <span className="pb-1.5 text-[13px] leading-normal text-ink-2">
              {pick(['إيقاف منطقة يخفي معالجيها ويوقف الحجوزات الجديدة فيها فوراً.', 'Turning a district off hides its therapists and stops new bookings there immediately.'])}
            </span>
            {!zones ? Array.from({ length: 5 }, (_, i) => <Skeleton key={i} className="my-2.5 h-4 w-full" />) : null}
            {zones?.map((z) => (
              <div key={z.id} className="flex items-center gap-3 border-b border-surface-sunken py-[9px]">
                <span className={`flex-1 text-sm ${z.active ? '' : 'text-ink-3'}`}>{isAr ? z.nameAr : z.nameEn}</span>
                <span className="text-xs text-ink-3">{pick([`${z.therapistCount} معالجين`, `${z.therapistCount} therapists`])}</span>
                <Switch on={z.active} label={isAr ? z.nameAr : z.nameEn} onChange={(v) => void setZone(z, v)} />
              </div>
            ))}
            <div className="grid grid-cols-[1fr_1fr_auto] items-end gap-2 pt-3">
              <input value={newZone.ar} onChange={(e) => setNewZone({ ...newZone, ar: e.target.value })} placeholder="اسم المنطقة" dir="rtl" className={field} />
              <input value={newZone.en} onChange={(e) => setNewZone({ ...newZone, en: e.target.value })} placeholder="District name" dir="ltr" className={field} />
              <Button icon={IconPlus} disabled={newZone.ar.trim().length < 2 || newZone.en.trim().length < 2} onClick={() => void submitZone()}>
                {pick(['منطقة', 'District'])}
              </Button>
            </div>
          </Card>

          <Card className="flex flex-col gap-2.5 px-5 py-[18px]">
            <span className="text-base font-semibold">{pick(['فريق العمليات', 'Operations team'])}</span>
            {!team ? Array.from({ length: 2 }, (_, i) => <Skeleton key={i} className="my-2 h-6 w-full" />) : null}
            {team?.map((m) => (
              <div key={m.id} className="flex items-center gap-2.5 border-b border-surface-sunken py-1.5">
                <Avatar initials={initialsOf(m.name)} size={32} />
                <span className="flex min-w-0 flex-1 flex-col">
                  <span className="truncate text-sm font-medium">{m.name}</span>
                  {m.nameEn ? (
                    <span dir="ltr" className="truncate text-xs text-ink-3 rtl:text-right">
                      {m.nameEn}
                    </span>
                  ) : null}
                </span>
                <span dir="ltr" className="text-[13px] text-ink-2">
                  {localPhone(m.phone)}
                </span>
                {m.id === user?.id ? (
                  <span className="flex h-8 w-8 items-center justify-center text-xs text-ink-3">{pick(['أنت', 'You'])}</span>
                ) : (
                  <button
                    type="button"
                    onClick={() => void remove(m.id, m.name)}
                    aria-label={pick([`إزالة ${m.name}`, `Remove ${m.name}`])}
                    className="flex h-8 w-8 items-center justify-center rounded-[7px] text-error hover:bg-error-soft"
                  >
                    <IconTrash size={17} stroke={1.8} />
                  </button>
                )}
              </div>
            ))}
            <div className="grid grid-cols-[1fr_1fr_1fr_auto] items-end gap-2 pt-1.5">
              <label className="flex min-w-0 flex-col gap-1">
                <span className="text-xs text-ink-2">{pick(['الاسم بالعربية', 'Arabic name'])}</span>
                <input value={member.name} onChange={(e) => setMember({ ...member, name: e.target.value })} dir="rtl" placeholder="مثال: سارة" className={field} />
              </label>
              <label className="flex min-w-0 flex-col gap-1">
                <span className="text-xs text-ink-2">{pick(['الاسم بالإنجليزية', 'English name'])}</span>
                <input value={member.nameEn} onChange={(e) => setMember({ ...member, nameEn: e.target.value })} dir="ltr" placeholder="Sara" className={field} />
              </label>
              <label className="flex min-w-0 flex-col gap-1">
                <span className="text-xs text-ink-2">{pick(['الهاتف', 'Phone'])}</span>
                <input
                  value={member.phone}
                  onChange={(e) => setMember({ ...member, phone: e.target.value.replace(/\D/g, '').slice(0, 10) })}
                  placeholder="07XXXXXXXX"
                  dir="ltr"
                  inputMode="numeric"
                  className={`${field} ${member.phone.length === 10 && !phoneOk ? 'border-error' : ''}`}
                />
              </label>
              <Button variant="dark" icon={IconPlus} disabled={member.name.trim().length < 2 || (member.nameEn.trim().length > 0 && member.nameEn.trim().length < 2) || !phoneOk} onClick={() => void invite()}>
                {pick(['إضافة', 'Add'])}
              </Button>
            </div>
          </Card>
        </div>
      </div>
    </Page>
  );
}
