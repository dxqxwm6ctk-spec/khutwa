import { createContext, useCallback, useContext, useMemo, useState, type ReactNode } from 'react';
import type { Bi, Lang } from '../types';

interface LangContextValue {
  lang: Lang;
  setLang: (l: Lang) => void;
  dir: 'rtl' | 'ltr';
  isAr: boolean;
  /** Pick the current language's half of an [Arabic, English] pair. */
  pick: (v: Bi) => string;
}

const LangContext = createContext<LangContextValue | null>(null);
const STORAGE_KEY = 'khutwa_admin_lang';

export function LangProvider({ children }: { children: ReactNode }) {
  // Arabic by default; the choice is remembered per browser.
  const [lang, setLangState] = useState<Lang>(() => {
    try {
      return localStorage.getItem(STORAGE_KEY) === 'en' ? 'en' : 'ar';
    } catch {
      return 'ar';
    }
  });
  const setLang = useCallback((l: Lang) => {
    setLangState(l);
    try {
      localStorage.setItem(STORAGE_KEY, l);
    } catch {
      // Storage unavailable (private mode): the choice lasts this visit only.
    }
  }, []);

  const value = useMemo<LangContextValue>(() => {
    const isAr = lang === 'ar';
    return { lang, setLang, dir: isAr ? 'rtl' : 'ltr', isAr, pick: (v) => v[isAr ? 0 : 1] };
  }, [lang, setLang]);

  return <LangContext.Provider value={value}>{children}</LangContext.Provider>;
}

export function useLang(): LangContextValue {
  const ctx = useContext(LangContext);
  if (!ctx) throw new Error('useLang must be used within a LangProvider');
  return ctx;
}
