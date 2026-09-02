import { createContext, useContext, useMemo, useState, type ReactNode } from 'react';
import type { Bi, Lang } from '../types';
import { strings } from './strings';

const arabicDigits = '٠١٢٣٤٥٦٧٨٩';

function toArabicDigits(input: string): string {
  return input.replace(/[0-9]/g, (d) => arabicDigits[Number(d)]);
}

interface LangContextValue {
  lang: Lang;
  setLang: (l: Lang) => void;
  dir: 'rtl' | 'ltr';
  isAr: boolean;
  fontStack: string;
  /** Pick the correct half of a bilingual tuple. */
  pick: (v: Bi) => string;
  /** Look up a static dictionary string. */
  t: (key: keyof typeof strings) => string;
  /** Format a number, converting digits to Arabic numerals when needed. */
  num: (n: number | string) => string;
  /** Format JOD money, e.g. 28 -> "28 JOD" / "٢٨ د.أ" */
  money: (v: number) => string;
  /** Format thousands of JOD, e.g. 18.4 -> "18.4k JOD" / "١٨٫٤ ألف د.أ" */
  kmoney: (v: number) => string;
  /** Format a percentage. */
  pct: (v: number) => string;
}

const LangContext = createContext<LangContextValue | null>(null);

export function LangProvider({ children }: { children: ReactNode }) {
  const [lang, setLang] = useState<Lang>('ar');
  const isAr = lang === 'ar';

  const value = useMemo<LangContextValue>(() => {
    const num = (n: number | string) => (isAr ? toArabicDigits(String(n)) : String(n));
    const pick = (v: Bi) => v[isAr ? 0 : 1];
    const t = (key: keyof typeof strings) => strings[key][isAr ? 0 : 1];
    const money = (v: number) => (isAr ? `${num(v)} د.أ` : `${v} JOD`);
    const kmoney = (v: number) => (isAr ? `${num(v)} ألف د.أ` : `${v}k JOD`);
    const pct = (v: number) => (isAr ? `${num(v)}٪` : `${v}%`);
    return {
      lang,
      setLang,
      dir: isAr ? 'rtl' : 'ltr',
      isAr,
      fontStack: isAr
        ? "'IBM Plex Sans Arabic', sans-serif"
        : "'Inter', 'IBM Plex Sans Arabic', sans-serif",
      pick,
      t,
      num,
      money,
      kmoney,
      pct,
    };
  }, [lang, isAr]);

  return <LangContext.Provider value={value}>{children}</LangContext.Provider>;
}

export function useLang(): LangContextValue {
  const ctx = useContext(LangContext);
  if (!ctx) throw new Error('useLang must be used within a LangProvider');
  return ctx;
}
