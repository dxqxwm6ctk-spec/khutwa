import { useEffect } from 'react';
import { Route, Routes } from 'react-router-dom';
import { Sidebar } from './components/Sidebar';
import { ToastProvider } from './components/ToastContext';
import { LangProvider, useLang } from './i18n/LangContext';
import { AuthProvider, useAuth } from './auth/AuthContext';
import { Login } from './pages/Login';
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
    <div className="flex min-h-screen bg-[#F6F4EF] text-[#1C1B18]">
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

function Gate() {
  const { user, initializing } = useAuth();
  const { t } = useLang();

  if (initializing) {
    return (
      <div className="flex min-h-screen items-center justify-center bg-[#F6F4EF] text-[#57534A]">
        <DirSync />
        <div className="text-sm font-medium">{t('loginVerifying')}</div>
      </div>
    );
  }

  if (!user) {
    return (
      <>
        <DirSync />
        <Login />
      </>
    );
  }

  return <AppShell />;
}

export default function App() {
  return (
    <LangProvider>
      <ToastProvider>
        <AuthProvider>
          <Gate />
        </AuthProvider>
      </ToastProvider>
    </LangProvider>
  );
}
