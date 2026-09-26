import { useEffect, useRef, useState, type FormEvent } from 'react';
import { IconArrowLeft, IconArrowRight } from '@tabler/icons-react';
import { useLang } from '../i18n/LangContext';
import { useAuth } from '../auth/AuthContext';
import { requestOtp, verifyOtp, persistSession } from '../lib/authApi';
import { ApiError } from '../lib/api';
import { Button, Logo } from '../components/ui';

const RESEND_SECONDS = 60;

/** "791002244" → "79 100 2244" */
const groupPhone = (d: string) => [d.slice(0, 2), d.slice(2, 5), d.slice(5, 9)].filter(Boolean).join(' ');

/**
 * A · Sign-in: phone, then a 6-digit code. Only ADMIN accounts get in.
 * Jordanian mobiles are 9 digits starting with 7 (a leading 0 is dropped).
 */
export function Login() {
  const { pick, lang, setLang, isAr } = useLang();
  const { setUser } = useAuth();

  const [step, setStep] = useState<'phone' | 'code'>('phone');
  const [digits, setDigits] = useState('');
  const [code, setCode] = useState('');
  const [devCode, setDevCode] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [codeError, setCodeError] = useState(false);
  const [left, setLeft] = useState(0);
  const [codeFocused, setCodeFocused] = useState(false);
  const codeInput = useRef<HTMLInputElement>(null);

  useEffect(() => {
    if (left <= 0) return;
    const t = setTimeout(() => setLeft((s) => s - 1), 1000);
    return () => clearTimeout(t);
  }, [left]);

  const phoneValid = /^7\d{8}$/.test(digits);
  const fullPhone = `+962${digits}`;

  const send = async () => {
    setError(null);
    setBusy(true);
    try {
      const res = await requestOtp(fullPhone);
      setDevCode(res.devCode ?? null);
      setStep('code');
      setCode('');
      setCodeError(false);
      setLeft(RESEND_SECONDS);
      codeInput.current?.focus();
    } catch (err) {
      setError(err instanceof ApiError ? err.message : pick(['تعذّر إرسال الرمز — تحقّق من الاتصال', 'Could not send the code — check your connection']));
    } finally {
      setBusy(false);
    }
  };

  const submitPhone = (e: FormEvent) => {
    e.preventDefault();
    if (phoneValid) void send();
  };

  const submitCode = async (e?: FormEvent) => {
    e?.preventDefault();
    if (code.length !== 6) return;
    setError(null);
    setBusy(true);
    try {
      const res = await verifyOtp(fullPhone, code);
      if (res.user.role !== 'ADMIN') {
        setError(pick(['هذا الحساب غير مخوّل بالدخول إلى لوحة الإدارة.', 'This account is not authorised for the admin dashboard.']));
        return;
      }
      persistSession(res);
      setUser(res.user);
    } catch (err) {
      setCodeError(true);
      setError(
        err instanceof ApiError && err.status < 500
          ? pick(['الرمز غير صحيح أو منتهي. حاول مرة أخرى.', 'That code is wrong or expired. Try again.'])
          : pick(['تعذّر التحقق — تحقّق من الاتصال', 'Could not verify — check your connection']),
      );
    } finally {
      setBusy(false);
    }
  };

  const Back = isAr ? IconArrowRight : IconArrowLeft;
  const mmss = `${Math.floor(left / 60)}:${String(left % 60).padStart(2, '0')}`;

  return (
    <div className="relative flex min-h-screen items-center justify-center bg-bg px-4 py-24 text-ink">
      <div className="absolute start-8 top-7 flex items-center gap-2.5">
        <Logo />
        <span className="text-lg font-semibold">{pick(['خِطوة', 'Khutwa'])}</span>
        <span className="border-s border-line-strong ps-2.5 text-sm text-ink-2">{pick(['لوحة الإدارة', 'Admin dashboard'])}</span>
      </div>
      <button
        type="button"
        onClick={() => setLang(lang === 'ar' ? 'en' : 'ar')}
        className="absolute end-8 top-7 flex h-9 items-center rounded-control border border-line-strong px-3 text-sm hover:bg-surface"
      >
        {lang === 'ar' ? 'English' : 'عربي'}
      </button>

      <div className="flex w-full max-w-[420px] flex-col gap-6 rounded-[14px] border border-line bg-surface p-9">
        {step === 'phone' ? (
          <form onSubmit={submitPhone} className="flex flex-col gap-6" noValidate>
            <div className="flex flex-col gap-1.5">
              <span dir="ltr" className="font-mono text-[11px] font-medium text-ink-3 rtl:text-right">1 / 2</span>
              <h1 className="m-0 text-2xl font-semibold">{pick(['تسجيل الدخول', 'Sign in'])}</h1>
              <span className="text-[15px] text-ink-2">{pick(['للمالك وفريق العمليات فقط.', 'For the owner and the operations team only.'])}</span>
            </div>
            <label className="flex flex-col gap-1.5">
              <span className="text-sm font-medium">{pick(['رقم الهاتف', 'Phone number'])}</span>
              <div
                dir="ltr"
                className={`flex h-12 items-center rounded-[10px] border-[1.5px] bg-surface focus-within:border-accent focus-within:shadow-[0_0_0_3px_var(--color-accent-soft)] ${
                  error ? 'border-error' : 'border-line-strong'
                }`}
              >
                <span className="flex h-full items-center border-e border-line px-3 text-base text-ink-2">+962</span>
                <input
                  autoFocus
                  inputMode="numeric"
                  autoComplete="tel-national"
                  value={groupPhone(digits)}
                  onChange={(e) => {
                    setError(null);
                    setDigits(e.target.value.replace(/\D/g, '').replace(/^0/, '').slice(0, 9));
                  }}
                  placeholder="7X XXX XXXX"
                  className="h-full min-w-0 flex-1 bg-transparent px-3 text-base tracking-[.04em] outline-none placeholder:text-ink-3"
                />
              </div>
              {digits.length === 9 && !phoneValid ? (
                <span className="text-[13px] text-error">{pick(['رقم أردني من 9 خانات يبدأ بـ 7.', 'A Jordanian mobile: 9 digits starting with 7.'])}</span>
              ) : null}
            </label>
            {error ? <span className="-mt-3 text-[13px] text-error">{error}</span> : null}
            <Button type="submit" variant="primary" size={48} disabled={!phoneValid || busy}>
              {busy ? pick(['جارٍ الإرسال…', 'Sending…']) : pick(['إرسال رمز التحقق', 'Send verification code'])}
            </Button>
          </form>
        ) : (
          <form onSubmit={submitCode} className="flex flex-col gap-6" noValidate>
            <div className="flex flex-col gap-1.5">
              <div className="flex items-center justify-between">
                <span dir="ltr" className="font-mono text-[11px] font-medium text-ink-3 rtl:text-right">2 / 2</span>
                <button
                  type="button"
                  onClick={() => {
                    setStep('phone');
                    setError(null);
                  }}
                  className="flex items-center gap-1 text-[13px] font-medium text-accent hover:text-accent-strong"
                >
                  <Back size={15} stroke={2} />
                  {pick(['تغيير الرقم', 'Change number'])}
                </button>
              </div>
              <h1 className="m-0 text-2xl font-semibold">{pick(['أدخل الرمز', 'Enter the code'])}</h1>
              <span className="text-[15px] text-ink-2">
                {pick(['أُرسل إلى', 'Sent to'])}{' '}
                <span dir="ltr" className="text-ink">
                  +962 {groupPhone(digits)}
                </span>
              </span>
            </div>

            <div dir="ltr" className="relative grid grid-cols-6 gap-2" onClick={() => codeInput.current?.focus()}>
              {Array.from({ length: 6 }, (_, i) => {
                const active = codeFocused && i === Math.min(code.length, 5);
                return (
                  <span
                    key={i}
                    className={`flex h-[52px] items-center justify-center rounded-[10px] border text-xl font-medium ${
                      codeError ? 'border-error text-error' : active ? 'border-[1.5px] border-accent' : 'border-line-strong'
                    }`}
                  >
                    {code[i] ?? ''}
                  </span>
                );
              })}
              <input
                ref={codeInput}
                autoFocus
                aria-label={pick(['رمز التحقق', 'Verification code'])}
                inputMode="numeric"
                autoComplete="one-time-code"
                value={code}
                onChange={(e) => {
                  const v = e.target.value.replace(/\D/g, '').slice(0, 6);
                  setCode(v);
                  setCodeError(false);
                  setError(null);
                }}
                onFocus={() => setCodeFocused(true)}
                onBlur={() => setCodeFocused(false)}
                className="absolute inset-0 h-full w-full cursor-text opacity-0"
              />
            </div>

            {error ? <span className="-mt-3 text-[13px] text-error">{error}</span> : null}
            {devCode ? (
              <span className="-mt-3 rounded-control bg-warning-soft px-3 py-2 text-[13px] text-warning-ink">
                {pick(['رمز بيئة التطوير:', 'Development code:'])} <span dir="ltr" className="font-mono font-medium">{devCode}</span>
              </span>
            ) : null}

            {left > 0 ? (
              <span className="text-sm text-ink-2">
                {pick(['إعادة الإرسال بعد', 'Resend in'])} <span dir="ltr">{mmss}</span>
              </span>
            ) : (
              <button type="button" onClick={() => void send()} disabled={busy} className="self-start text-sm font-medium text-accent hover:text-accent-strong">
                {pick(['إعادة إرسال الرمز', 'Resend code'])}
              </button>
            )}

            <Button type="submit" variant="primary" size={48} disabled={code.length !== 6 || busy}>
              {busy ? pick(['جارٍ التحقق…', 'Verifying…']) : pick(['دخول', 'Sign in'])}
            </Button>
          </form>
        )}
      </div>
    </div>
  );
}
