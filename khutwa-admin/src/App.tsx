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
import { Users } from './pages/Users';
import { Support } from './pages/Support';
import { Settings } from './pages/Settings';

function DirSync() {
  const { dir, lang } = useLang();
  useEffect(() => {
    document.documentElement.dir = dir;
    document.documentElement.lang = lang;
  }, [dir, lang]);
  return null;
}

function AppShell() {
  return (
    <div className="flex min-h-screen bg-bg text-ink">
      <Sidebar />
      <main className="min-w-0 flex-1">
        <Routes>
          <Route path="/" element={<Overview />} />
          <Route path="/ops" element={<Ops />} />
          <Route path="/verify" element={<Verify />} />
          <Route path="/finance" element={<Finance />} />
          <Route path="/quality" element={<Quality />} />
          <Route path="/users" element={<Users />} />
          <Route path="/support" element={<Support />} />
          <Route path="/settings" element={<Settings />} />
        </Routes>
      </main>
    </div>
  );
}

function Gate() {
  const { user, initializing } = useAuth();
  const { pick } = useLang();

  if (initializing) {
    return (
      <div className="flex min-h-screen items-center justify-center bg-bg text-sm text-ink-2">
        {pick(['جارٍ التحقق…', 'Checking your session…'])}
      </div>
    );
  }
  return user ? <AppShell /> : <Login />;
}

export default function App() {
  return (
    <LangProvider>
      <DirSync />
      <ToastProvider>
        <AuthProvider>
          <Gate />
        </AuthProvider>
      </ToastProvider>
    </LangProvider>
  );
}
