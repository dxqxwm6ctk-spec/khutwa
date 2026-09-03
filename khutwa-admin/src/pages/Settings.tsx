import { useEffect, useState } from 'react';
import { useLang } from '../i18n/LangContext';
import { useToast } from '../components/ToastContext';
import { PageHeader } from '../components/PageHeader';
import {
  defaultActiveZones,
  defaultPrices,
  defaultToggles,
  priceSettingsDefs,
  team,
  toggleDefs,
  zoneDefs,
} from '../data/mockData';
import { useRange } from '../lib/useRange';
import { useApi } from '../lib/useApi';
import { fetchSettings, updateSettings } from '../lib/adminApi';
import type { PriceSetting, ToggleSetting } from '../types';

// PlatformSetting is a flat, open-ended key-value store on the backend (no
// fixed schema) — these string keys are the contract this page writes/reads.
// Prices are persisted as strings (parsed back to numbers on load); toggles
// as 'true'/'false' strings. Zone coverage and the team roster have no
// backing model at all (no Zone or TeamMember table) — they stay local/mock.
// TODO(backend): no endpoint yet for service-zone coverage or team members.
const PRICE_SETTING_KEYS: Record<PriceSetting['key'], string> = {
  home: 'commission_home_pct',
  online: 'commission_online_pct',
  travel: 'travel_allowance_jod',
  cancel: 'late_cancel_fee_jod',
};

const TOGGLE_SETTING_KEYS: Record<ToggleSetting['key'], string> = {
  cash: 'allow_cash_payment',
  auto: 'auto_assign_requests',
  plan: 'require_home_plan',
  family: 'allow_family_bookings',
  insurance: 'insurance_check_before_booking',
};

export function Settings() {
  const { t, pick, money, pct, isAr } = useLang();
  const { showToast } = useToast();
  const { range, setRange } = useRange();
  const [prices, setPrices] = useState(defaultPrices);
  const [zones, setZones] = useState<number[]>(defaultActiveZones);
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

  const toggleZone = (i: number) => {
    setZones((prev) => (prev.includes(i) ? prev.filter((x) => x !== i) : [...prev, i]));
  };

  const toggleSetting = (key: ToggleSetting['key']) => {
    setToggles((prev) => {
      const value = !prev[key];
      void persist({ [TOGGLE_SETTING_KEYS[key]]: String(value) });
      return { ...prev, [key]: value };
    });
  };

  const invite = () => showToast(t('tInvite'));

  return (
    <div className="animate-scIn flex flex-1 min-h-0 flex-col">
      <PageHeader title={t('titleSettings')} subtitle={t('subSettings')} range={range} onRangeChange={setRange} />
      <div className="flex-1 min-h-0 overflow-y-auto px-[30px] pt-[26px] pb-10">
        {loading ? <div className="mb-4 text-sm text-[#6B807C]">Loading…</div> : null}
        {error ? <div className="mb-4 rounded-xl bg-[#FBEEEC] px-3 py-2 text-[12.5px] text-[#B3392F]">{error}</div> : null}
        {saving ? <div className="mb-4 text-xs text-[#93A29F]">{isAr ? 'جارٍ الحفظ...' : 'Saving...'}</div> : null}
        <div className="grid items-start gap-[18px] grid-cols-2">
          <div className="flex flex-col gap-[18px]">
            <div className="flex flex-col gap-[17px] rounded-[22px] border border-[#E8E0D5] bg-white p-[21px]">
              <div className="flex flex-col gap-1">
                <div className="text-[16.5px] font-semibold">{t('pricing')}</div>
                <div className="text-[12.5px] font-light text-[#6B807C]">{t('pricingSub')}</div>
              </div>
              {priceSettingsDefs.map((p) => {
                const value = prices[p.key];
                const display = p.kind === 'pct' ? pct(value) : money(value);
                return (
                  <div key={p.key} className="flex items-center gap-[13px] border-t border-[#F0EAE0] py-[13px]">
                    <div className="flex min-w-0 flex-1 flex-col gap-[3px]">
                      <div className="text-[13.5px] font-medium">{pick(p.label)}</div>
                      <div className="text-[11.5px] font-light leading-[1.5] text-[#93A29F]">{pick(p.meta)}</div>
                    </div>
                    <div className="flex shrink-0 items-center gap-[9px]">
                      <button
                        onClick={() => bump(p.key, -p.step, p.min, p.max)}
                        className="flex h-8 w-8 items-center justify-center rounded-[10px] border border-[#E8E0D5] bg-[#F6F2EC] text-[#4F6663] hover:bg-[#EFE9DE]"
                      >
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.4" strokeLinecap="round">
                          <path d="M5 12h14" />
                        </svg>
                      </button>
                      <div className="min-w-[64px] text-center text-[14.5px] font-semibold">{display}</div>
                      <button
                        onClick={() => bump(p.key, p.step, p.min, p.max)}
                        className="flex h-8 w-8 items-center justify-center rounded-[10px] border border-[#E8E0D5] bg-[#F6F2EC] text-[#4F6663] hover:bg-[#EFE9DE]"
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

            <div className="flex flex-col gap-[15px] rounded-[22px] border border-[#E8E0D5] bg-white p-[21px]">
              <div className="text-[16.5px] font-semibold">{t('coverage')}</div>
              <div className="flex flex-wrap gap-2">
                {zoneDefs.map((z, i) => {
                  const active = zones.includes(i);
                  return (
                    <button
                      key={z[0]}
                      onClick={() => toggleZone(i)}
                      className="rounded-full border-[1.5px] px-[14px] py-[10px] text-[13px] font-medium"
                      style={{
                        background: active ? '#0E5F55' : '#fff',
                        color: active ? '#F6F2EC' : '#4F6663',
                        borderColor: active ? '#0E5F55' : '#E8E0D5',
                      }}
                    >
                      {pick(z as [string, string])}
                    </button>
                  );
                })}
              </div>
              <div className="text-xs font-light leading-[1.6] text-[#93A29F]">{t('zonesMeta')}</div>
            </div>
          </div>

          <div className="flex flex-col gap-[18px]">
            <div className="flex flex-col gap-[6px] rounded-[22px] border border-[#E8E0D5] bg-white p-[21px]">
              <div className="pb-[9px] text-[16.5px] font-semibold">{t('policies')}</div>
              {toggleDefs.map((tg) => {
                const on = toggles[tg.key];
                return (
                  <div key={tg.key} className="flex items-center gap-[13px] border-t border-[#F0EAE0] py-[13px]">
                    <div className="flex min-w-0 flex-1 flex-col gap-[3px]">
                      <div className="text-[13.5px] font-medium">{pick(tg.label)}</div>
                      <div className="text-[11.5px] font-light leading-[1.55] text-[#93A29F]">{pick(tg.meta)}</div>
                    </div>
                    <button
                      onClick={() => toggleSetting(tg.key)}
                      className="flex h-[29px] w-12 shrink-0 rounded-full p-[3px] transition-colors"
                      style={{ background: on ? '#0E5F55' : '#D8D0C2', justifyContent: on ? 'flex-start' : 'flex-end' }}
                    >
                      <div className="h-[23px] w-[23px] rounded-full bg-white shadow-[0_1px_3px_rgba(0,0,0,.2)]" />
                    </button>
                  </div>
                );
              })}
            </div>

            <div className="flex flex-col gap-[15px] rounded-[22px] border border-[#E8E0D5] bg-white p-[21px]">
              <div className="text-[16.5px] font-semibold">{t('team')}</div>
              <div className="flex flex-col gap-[2px]">
                {team.map((m) => (
                  <div key={m.email} className="flex items-center gap-3 border-b border-[#F0EAE0] py-3 last:border-0">
                    <div
                      className="flex h-9 w-9 shrink-0 items-center justify-center rounded-xl text-xs font-semibold"
                      style={{ background: m.owner ? '#F8E7DB' : '#E3EDE9', color: m.owner ? '#C7622F' : '#0E5F55' }}
                    >
                      {pick(m.initials)}
                    </div>
                    <div className="flex min-w-0 flex-1 flex-col gap-[2px]">
                      <div className="text-[13.5px] font-semibold">{pick(m.name)}</div>
                      <div className="text-[11.5px] font-light text-[#93A29F]">{m.email}</div>
                    </div>
                    <div
                      className="shrink-0 rounded-full px-[11px] py-[5px] text-[11px] font-semibold"
                      style={{ background: m.owner ? '#F8E7DB' : '#F1EBE1', color: m.owner ? '#C7622F' : '#6B807C' }}
                    >
                      {pick(m.role)}
                    </div>
                  </div>
                ))}
              </div>
              <button onClick={invite} className="flex items-center gap-2 self-start text-[13px] font-semibold text-[#0E5F55]">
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
