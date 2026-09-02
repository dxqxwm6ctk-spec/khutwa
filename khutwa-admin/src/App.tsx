import { useEffect } from 'react';
import { Route, Routes } from 'react-router-dom';
import { Sidebar } from './components/Sidebar';
import { ToastProvider } from './components/ToastContext';
import { LangProvider, useLang } from './i18n/LangContext';
import { Overview } from './pages/Overview';
import { Ops } from './pages/Ops';
import { Verify } from './pages/Verify';
import { Finance } from './pages/Finance';
import { Quality } from './pages/Quality';
import { Settings } from './pages/Settings';

function DirSync() {
  const { dir, lang, fontStack } = useLang();
  useEffect(() => {
    document.documentElement.dir = dir;
    document.documentElement.lang = lang;
    document.documentElement.style.fontFamily = fontStack;
  }, [dir, lang, fontStack]);
  return null;
}

function AppShell() {
  return (
    <div className="flex min-h-screen bg-[#F6F2EC] text-[#14312C]">
      <DirSync />
      <Sidebar />
      <main className="flex min-w-0 flex-1 flex-col">
        <Routes>
          <Route path="/" element={<Overview />} />
          <Route path="/ops" element={<Ops />} />
          <Route path="/verify" element={<Verify />} />
          <Route path="/finance" element={<Finance />} />
          <Route path="/quality" element={<Quality />} />
          <Route path="/settings" element={<Settings />} />
        </Routes>
      </main>
    </div>
  );
}

export default function App() {
  return (
    <LangProvider>
      <ToastProvider>
        <AppShell />
      </ToastProvider>
    </LangProvider>
  );
}
