import { useEffect, useState } from 'react';
import { useLang } from '../i18n/LangContext';
import { useToast } from '../components/ToastContext';
import { PageHeader } from '../components/PageHeader';
import { useAuth } from '../auth/AuthContext';
import { defaultPrices, defaultToggles, priceSettingsDefs, toggleDefs } from '../data/mockData';
import { useApi } from '../lib/useApi';
import {
  addZone,
  fetchSettings,
  fetchTeam,
  fetchZones,
  inviteTeamMember,
  removeTeamMember,
  setZoneActive,
  updateSettings,
} from '../lib/adminApi';
import type { PriceSetting, ToggleSetting } from '../types';

// PlatformSetting is a flat, open-ended key-value store on the backend (no
// fixed schema) — these string keys are the contract this page writes/reads.
// Prices are persisted as strings (parsed back to numbers on load); toggles
// as 'true'/'false' strings. Service zones and the team (ADMIN accounts)
// have their own endpoints.
const PRICE_SETTING_KEYS: Record<PriceSetting['key'], string> = {
  home: 'commission_home_pct',
  online: 'commission_online_pct',
  travel: 'travel_allowance_jod',
  cancel: 'late_cancel_fee_jod',
};

const TOGGLE_SETTING_KEYS: Record<ToggleSetting['key'], string> = {
  auto: 'auto_assign_requests',
  plan: 'require_home_plan',
  family: 'allow_family_bookings',
};

export function Settings() {
  const { t, pick, money, pct, isAr } = useLang();
  const { showToast } = useToast();
  const [prices, setPrices] = useState(defaultPrices);
  const { user } = useAuth();
  const { data: zones, reload: reloadZones } = useApi(fetchZones);
  const { data: team, reload: reloadTeam } = useApi(fetchTeam);
  const [newZone, setNewZone] = useState({ ar: '', en: '' });
  const [invitee, setInvitee] = useState({ name: '', phone: '' });
  const [toggles, setToggles] = useState(defaultToggles);
  const [saving, setSaving] = useState(false);

  const { data: settings, loading, error } = useApi(fetchSettings);

  // Seed local state from the server once settings load. Keys absent from
  // the store (first run, nothing saved yet) fall back to the same mock
  // defaults the UI shipped with.
  useEffect(() => {
    if (!settings) return;
    setPrices((prev) => {
      const next = { ...prev };
      for (const key of Object.keys(PRICE_SETTING_KEYS) as PriceSetting['key'][]) {
        const raw = settings[PRICE_SETTING_KEYS[key]];
        if (raw !== undefined) {
          const n = Number(raw);
          if (!Number.isNaN(n)) next[key] = n;
        }
      }
      return next;
    });
    setToggles((prev) => {
      const next = { ...prev };
      for (const key of Object.keys(TOGGLE_SETTING_KEYS) as ToggleSetting['key'][]) {
        const raw = settings[TOGGLE_SETTING_KEYS[key]];
        if (raw !== undefined) next[key] = raw === 'true';
      }
      return next;
    });
  }, [settings]);

  const persist = async (patch: Record<string, string>) => {
    setSaving(true);
    try {
      await updateSettings(patch);
    } catch {
      showToast(isAr ? 'تعذّر الحفظ — تحقق من الاتصال' : 'Save failed — check your connection');
    } finally {
      setSaving(false);
    }
  };

  const bump = (key: PriceSetting['key'], delta: number, min: number, max: number) => {
    setPrices((prev) => {
      const value = Math.min(max, Math.max(min, prev[key] + delta));
      void persist({ [PRICE_SETTING_KEYS[key]]: String(value) });
      return { ...prev, [key]: value };
    });
  };

  const failed = (e: unknown) => showToast(e instanceof Error ? e.message : isAr ? 'تعذّر الحفظ' : 'Save failed');

  const toggleZone = async (id: string, active: boolean) => {
    try {
      await setZoneActive(id, active);
      reloadZones();
    } catch (e) {
      failed(e);
    }
  };

  const submitZone = async () => {
    if (newZone.ar.trim().length < 2 || newZone.en.trim().length < 2) return;
    try {
      await addZone(newZone.ar, newZone.en);
      setNewZone({ ar: '', en: '' });
      reloadZones();
    } catch (e) {
      failed(e);
    }
  };

  const toggleSetting = (key: ToggleSetting['key']) => {
    setToggles((prev) => {
      const value = !prev[key];
      void persist({ [TOGGLE_SETTING_KEYS[key]]: String(value) });
      return { ...prev, [key]: value };
    });
  };

  const invite = async () => {
    if (invitee.name.trim().length < 2 || !invitee.phone.trim()) return;
    try {
      await inviteTeamMember(invitee.name, invitee.phone);
      setInvitee({ name: '', phone: '' });
      showToast(isAr ? 'تمت الإضافة — يدخل برقم هاتفه ورمز التحقق' : 'Added — they sign in with their phone and a code');
      reloadTeam();
    } catch (e) {
      failed(e);
    }
  };

  const remove = async (id: string, name: string) => {
    if (!window.confirm(isAr ? `إزالة ${name} من فريق اللوحة؟` : `Remove ${name} from the dashboard team?`)) return;
    try {
      await removeTeamMember(id);
      reloadTeam();
    } catch (e) {
      failed(e);
    }
  };

  return (
    <div className="animate-scIn flex flex-1 min-h-0 flex-col">
      <PageHeader title={t('titleSettings')} subtitle={t('subSettings')} />
      <div className="flex-1 min-h-0 overflow-y-auto px-[30px] pt-[26px] pb-10">
        {loading ? <div className="mb-4 text-sm text-[#57534A]">Loading…</div> : null}
        {error ? <div className="mb-4 rounded-xl bg-[#F8E2DF] px-3 py-2 text-[12.5px] text-[#B0281F]">{error}</div> : null}
        {saving ? <div className="mb-4 text-xs text-[#767166]">{isAr ? 'جارٍ الحفظ...' : 'Saving...'}</div> : null}
        <div className="grid items-start gap-[18px] grid-cols-2">
          <div className="flex flex-col gap-[18px]">
            <div className="flex flex-col gap-[17px] rounded-[22px] border border-[#E4DFD5] bg-white p-[21px]">
              <div className="flex flex-col gap-1">
                <div className="text-[16.5px] font-semibold">{t('pricing')}</div>
                <div className="text-[12.5px] font-light text-[#57534A]">{t('pricingSub')}</div>
              </div>
              {priceSettingsDefs.map((p) => {
                const value = prices[p.key];
                const display = p.kind === 'pct' ? pct(value) : money(value);
                return (
                  <div key={p.key} className="flex items-center gap-[13px] border-t border-[#E4DFD5] py-[13px]">
                    <div className="flex min-w-0 flex-1 flex-col gap-[3px]">
                      <div className="text-[13.5px] font-medium">{pick(p.label)}</div>
                      <div className="text-[11.5px] font-light leading-[1.5] text-[#767166]">{pick(p.meta)}</div>
                    </div>
                    <div className="flex shrink-0 items-center gap-[9px]">
                      <button
                        onClick={() => bump(p.key, -p.step, p.min, p.max)}
                        className="flex h-8 w-8 items-center justify-center rounded-[10px] border border-[#E4DFD5] bg-[#F6F4EF] text-[#57534A] hover:bg-[#EFECE5]"
                      >
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.4" strokeLinecap="round">
                          <path d="M5 12h14" />
                        </svg>
                      </button>
                      <div className="min-w-[64px] text-center text-[14.5px] font-semibold">{display}</div>
                      <button
                        onClick={() => bump(p.key, p.step, p.min, p.max)}
                        className="flex h-8 w-8 items-center justify-center rounded-[10px] border border-[#E4DFD5] bg-[#F6F4EF] text-[#57534A] hover:bg-[#EFECE5]"
                      >
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.4" strokeLinecap="round">
                          <path d="M12 5v14M5 12h14" />
                        </svg>
                      </button>
                    </div>
                  </div>
                );
              })}
            </div>

            <div className="flex flex-col gap-[15px] rounded-[22px] border border-[#E4DFD5] bg-white p-[21px]">
              <div className="text-[16.5px] font-semibold">{t('coverage')}</div>
              <div className="flex flex-wrap gap-2">
                {(zones ?? []).map((z) => (
                  <button
                    key={z.id}
                    onClick={() => toggleZone(z.id, !z.active)}
                    className="rounded-full border-[1.5px] px-[14px] py-[10px] text-[13px] font-medium"
                    style={{
                      background: z.active ? '#2F5B45' : '#fff',
                      color: z.active ? '#F6F4EF' : '#57534A',
                      borderColor: z.active ? '#2F5B45' : '#E4DFD5',
                    }}
                  >
                    {pick([z.nameAr, z.nameEn])}
                  </button>
                ))}
              </div>
              <div className="flex gap-2">
                <input
                  value={newZone.ar}
                  onChange={(e) => setNewZone({ ...newZone, ar: e.target.value })}
                  placeholder="الاسم بالعربي"
                  dir="rtl"
                  className="min-w-0 flex-1 rounded-xl border border-[#E4DFD5] px-3 py-2 text-[13px]"
                />
                <input
                  value={newZone.en}
                  onChange={(e) => setNewZone({ ...newZone, en: e.target.value })}
                  placeholder="English name"
                  dir="ltr"
                  className="min-w-0 flex-1 rounded-xl border border-[#E4DFD5] px-3 py-2 text-[13px]"
                />
                <button onClick={submitZone} className="shrink-0 rounded-xl bg-[#2F5B45] px-3 text-[12.5px] font-semibold text-[#F6F4EF]">
                  {isAr ? 'إضافة' : 'Add'}
                </button>
              </div>
              <div className="text-xs font-light leading-[1.6] text-[#767166]">{t('zonesMeta')}</div>
            </div>
          </div>

          <div className="flex flex-col gap-[18px]">
            <div className="flex flex-col gap-[6px] rounded-[22px] border border-[#E4DFD5] bg-white p-[21px]">
              <div className="pb-[9px] text-[16.5px] font-semibold">{t('policies')}</div>
              {toggleDefs.map((tg) => {
                const on = toggles[tg.key];
                return (
                  <div key={tg.key} className="flex items-center gap-[13px] border-t border-[#E4DFD5] py-[13px]">
                    <div className="flex min-w-0 flex-1 flex-col gap-[3px]">
                      <div className="text-[13.5px] font-medium">{pick(tg.label)}</div>
                      <div className="text-[11.5px] font-light leading-[1.55] text-[#767166]">{pick(tg.meta)}</div>
                    </div>
                    <button
                      onClick={() => toggleSetting(tg.key)}
                      className="flex h-[29px] w-12 shrink-0 rounded-full p-[3px] transition-colors"
                      style={{ background: on ? '#2F5B45' : '#CFC8BB', justifyContent: on ? 'flex-start' : 'flex-end' }}
                    >
                      <div className="h-[23px] w-[23px] rounded-full bg-white shadow-[0_1px_3px_rgba(0,0,0,.2)]" />
                    </button>
                  </div>
                );
              })}
            </div>

            <div className="flex flex-col gap-[15px] rounded-[22px] border border-[#E4DFD5] bg-white p-[21px]">
              <div className="text-[16.5px] font-semibold">{t('team')}</div>
              <div className="flex flex-col gap-[2px]">
                {(team ?? []).map((m) => (
                  <div key={m.id} className="flex items-center gap-3 border-b border-[#E4DFD5] py-3 last:border-0">
                    <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-xl bg-[#E3EBE5] text-xs font-semibold text-[#2F5B45]">
                      {m.name.slice(0, 1)}
                    </div>
                    <div className="flex min-w-0 flex-1 flex-col gap-[2px]">
                      <div className="text-[13.5px] font-semibold">{m.name}</div>
                      <div className="text-[11.5px] font-light text-[#767166]" dir="ltr">
                        {m.phone}
                      </div>
                    </div>
                    {m.id === user?.id ? (
                      <div className="shrink-0 rounded-full bg-[#F5EBD3] px-[11px] py-[5px] text-[11px] font-semibold text-[#B4613D]">
                        {isAr ? 'أنت' : 'You'}
                      </div>
                    ) : (
                      <button
                        onClick={() => remove(m.id, m.name)}
                        className="shrink-0 rounded-full bg-[#EFECE5] px-[11px] py-[5px] text-[11px] font-semibold text-[#57534A] hover:bg-[#F8E2DF] hover:text-[#B0281F]"
                      >
                        {isAr ? 'إزالة' : 'Remove'}
                      </button>
                    )}
                  </div>
                ))}
              </div>
              <div className="flex gap-2">
                <input
                  value={invitee.name}
                  onChange={(e) => setInvitee({ ...invitee, name: e.target.value })}
                  placeholder={isAr ? 'الاسم' : 'Name'}
                  className="min-w-0 flex-1 rounded-xl border border-[#E4DFD5] px-3 py-2 text-[13px]"
                />
                <input
                  value={invitee.phone}
                  onChange={(e) => setInvitee({ ...invitee, phone: e.target.value })}
                  placeholder="07XXXXXXXX"
                  dir="ltr"
                  className="min-w-0 flex-1 rounded-xl border border-[#E4DFD5] px-3 py-2 text-[13px]"
                />
              </div>
              <button onClick={invite} className="flex items-center gap-2 self-start text-[13px] font-semibold text-[#2F5B45]">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.3" strokeLinecap="round">
                  <path d="M12 5v14M5 12h14" />
                </svg>
                <span>{t('invite')}</span>
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
