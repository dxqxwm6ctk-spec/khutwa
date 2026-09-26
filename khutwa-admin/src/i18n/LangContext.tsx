import { createContext, useContext, useMemo, useState, type ReactNode } from 'react';
import type { Bi, Lang } from '../types';
import { strings } from './strings';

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
  /** Format JOD money, e.g. 28 -> "28 JOD" / "28 د.أ" */
  money: (v: number) => string;
  /** Format thousands of JOD, e.g. 18.4 -> "18.4k JOD" / "18.4 ألف د.أ" */
  kmoney: (v: number) => string;
  /** Format a percentage. */
  pct: (v: number) => string;
}

const LangContext = createContext<LangContextValue | null>(null);

export function LangProvider({ children }: { children: ReactNode }) {
  const [lang, setLang] = useState<Lang>('ar');
  const isAr = lang === 'ar';

  const value = useMemo<LangContextValue>(() => {
    // The design system uses Western digits in both languages.
    const num = (n: number | string) => String(n);
    const pick = (v: Bi) => v[isAr ? 0 : 1];
    const t = (key: keyof typeof strings) => strings[key][isAr ? 0 : 1];
    const money = (v: number) => (isAr ? `${num(v)} د.أ` : `${v} JOD`);
    const kmoney = (v: number) => (isAr ? `${num(v)} ألف د.أ` : `${v}k JOD`);
    const pct = (v: number) => `${num(v)}%`;
    return {
      lang,
      setLang,
      dir: isAr ? 'rtl' : 'ltr',
      isAr,
      fontStack: "'Readex Pro', sans-serif",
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
