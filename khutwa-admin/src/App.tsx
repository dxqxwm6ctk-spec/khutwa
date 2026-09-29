import { useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { Route, Routes } from 'react-router-dom';
import { Sidebar } from './components/Sidebar';
import { ToastProvider, useToast } from './components/ToastContext';
import { LangProvider, useLang } from './i18n/LangContext';
import { AuthProvider, useAuth } from './auth/AuthContext';
import { connectRealtime, disconnectRealtime, onSupportMessage } from './lib/realtime';
import { notifyBrowser, registerWebPush } from './lib/webPush';
import { Login } from './pages/Login';
import { Overview } from './pages/Overview';
import { Ops } from './pages/Ops';
import { Verify } from './pages/Verify';
import { Finance } from './pages/Finance';
import { Quality } from './pages/Quality';
import { Users } from './pages/Users';
import { Support } from './pages/Support';
import { Notifications } from './pages/Notifications';
import { Photos } from './pages/Photos';
import { TherapistDetail } from './pages/TherapistDetail';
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
  const { showToast } = useToast();
  const { pick, isAr } = useLang();
  const navigate = useNavigate();

  useEffect(() => {
    connectRealtime();
    void registerWebPush();
    const off = onSupportMessage((event) => {
      if (event.fromAdmin) return; // the sender's own tab shouldn't toast itself
      const body = event.text.length > 60 ? `${event.text.slice(0, 60)}…` : event.text;
      showToast(`${event.sender.name}: ${body}`, {
        action: { label: pick(['فتح', 'Open']), onClick: () => navigate('/support') },
      });
      notifyBrowser(pick([`رسالة من ${event.sender.name}`, `Message from ${event.sender.name}`]), body, isAr);
    });
    return () => {
      off();
      disconnectRealtime();
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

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
          <Route path="/therapists/:id" element={<TherapistDetail />} />
          <Route path="/support" element={<Support />} />
          <Route path="/notifications" element={<Notifications />} />
          <Route path="/photos" element={<Photos />} />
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
