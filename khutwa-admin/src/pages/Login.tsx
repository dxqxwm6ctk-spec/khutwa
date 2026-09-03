import { useState, type FormEvent } from 'react';
import { useLang } from '../i18n/LangContext';
import { useAuth } from '../auth/AuthContext';
import { requestOtp, verifyOtp, persistSession } from '../lib/authApi';
import { ApiError } from '../lib/api';

type Step = 'phone' | 'code';

export function Login() {
  const { t, lang, setLang } = useLang();
  const { setUser } = useAuth();

  const [step, setStep] = useState<Step>('phone');
  const [phone, setPhone] = useState('+962790000001');
  const [code, setCode] = useState('');
  const [devCode, setDevCode] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const submitPhone = async (e: FormEvent) => {
    e.preventDefault();
    setError(null);
    setBusy(true);
    try {
      const res = await requestOtp(phone);
      setPhone(res.phone);
      setDevCode(res.devCode ?? null);
      setStep('code');
    } catch (err) {
      setError(err instanceof ApiError ? err.message : 'Could not send the code — check your connection');
    } finally {
      setBusy(false);
    }
  };

  const submitCode = async (e: FormEvent) => {
    e.preventDefault();
    setError(null);
    setBusy(true);
    try {
      const res = await verifyOtp(phone, code);
      if (res.user.role !== 'ADMIN') {
        setError(t('loginNotAdmin'));
        return;
      }
      persistSession(res);
      setUser(res.user);
    } catch (err) {
      setError(err instanceof ApiError ? err.message : 'Could not verify the code — check your connection');
    } finally {
      setBusy(false);
    }
  };

  return (
    <div className="flex min-h-screen items-center justify-center bg-[#F6F2EC] px-4 text-[#14312C]">
      <div className="w-full max-w-[400px] rounded-[26px] border border-[#E8E0D5] bg-white p-8 shadow-[0_30px_60px_-30px_rgba(20,49,44,.25)]">
        <div className="mb-7 flex flex-col items-center gap-3 text-center">
          <div className="flex h-12 w-12 items-center justify-center rounded-2xl bg-[#14312C] text-xl font-semibold text-[#F6F2EC]">
            خ
          </div>
          <div>
            <div className="text-[19px] font-semibold">{t('loginTitle')}</div>
            <div className="mt-1 text-[13px] font-light text-[#6B807C]">{t('loginSubtitle')}</div>
          </div>
        </div>

        {step === 'phone' ? (
          <form onSubmit={submitPhone} className="flex flex-col gap-4">
            <div className="flex flex-col gap-2">
              <label htmlFor="phone" className="text-[12.5px] font-medium text-[#4F6663]">
                {t('loginPhoneLabel')}
              </label>
              <input
                id="phone"
                value={phone}
                onChange={(e) => setPhone(e.target.value)}
                placeholder={t('loginPhonePh')}
                dir="ltr"
                className="h-12 rounded-2xl border border-[#E8E0D5] bg-[#FBF8F3] px-4 text-sm text-[#14312C] outline-none focus:border-[#0E5F55]"
                required
              />
            </div>
            {error ? <div className="rounded-xl bg-[#FBEEEC] px-3 py-2 text-[12.5px] text-[#B3392F]">{error}</div> : null}
            <button
              type="submit"
              disabled={busy}
              className="h-12 rounded-[15px] bg-[#0E5F55] text-[14.5px] font-semibold text-[#F6F2EC] active:scale-[.985] disabled:opacity-60"
            >
              {busy ? t('loginSending') : t('loginSendCode')}
            </button>
          </form>
        ) : (
          <form onSubmit={submitCode} className="flex flex-col gap-4">
            <div className="text-[12.5px] font-light text-[#6B807C]">
              {t('loginCodeSentTo')} <span dir="ltr" className="font-medium text-[#14312C]">{phone}</span>
            </div>
            {devCode ? (
              <div className="rounded-xl bg-[#F8E7DB] px-3 py-2 text-[12.5px] text-[#7A3A17]">
                {t('loginDevCode')}: <span dir="ltr" className="font-semibold">{devCode}</span>
              </div>
            ) : null}
            <div className="flex flex-col gap-2">
              <label htmlFor="code" className="text-[12.5px] font-medium text-[#4F6663]">
                {t('loginCodeLabel')}
              </label>
              <input
                id="code"
                value={code}
                onChange={(e) => setCode(e.target.value)}
                dir="ltr"
                inputMode="numeric"
                autoFocus
                className="h-12 rounded-2xl border border-[#E8E0D5] bg-[#FBF8F3] px-4 text-center text-lg tracking-[6px] text-[#14312C] outline-none focus:border-[#0E5F55]"
                required
              />
            </div>
            {error ? <div className="rounded-xl bg-[#FBEEEC] px-3 py-2 text-[12.5px] text-[#B3392F]">{error}</div> : null}
            <button
              type="submit"
              disabled={busy}
              className="h-12 rounded-[15px] bg-[#0E5F55] text-[14.5px] font-semibold text-[#F6F2EC] active:scale-[.985] disabled:opacity-60"
            >
              {busy ? t('loginVerifying') : t('loginVerify')}
            </button>
            <button
              type="button"
              onClick={() => {
                setStep('phone');
                setCode('');
                setError(null);
              }}
              className="text-[12.5px] font-medium text-[#6B807C]"
            >
              {t('loginChangeNumber')}
            </button>
          </form>
        )}

        <div className="mt-7 flex justify-center gap-[3px] rounded-[11px] bg-[#F1EBE1] p-[3px]">
          {(['ar', 'en'] as const).map((l) => (
            <button
              key={l}
              onClick={() => setLang(l)}
              className={`flex-1 rounded-[9px] py-[7px] text-xs font-semibold ${
                lang === l ? 'bg-[#0E5F55] text-[#F6F2EC]' : 'text-[#6B807C]'
              }`}
            >
              {l === 'ar' ? 'عربي' : 'EN'}
            </button>
          ))}
        </div>
      </div>
    </div>
  );
}
