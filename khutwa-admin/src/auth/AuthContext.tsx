import { createContext, useCallback, useContext, useEffect, useState, type ReactNode } from 'react';
import { api, clearTokens, getAccessToken } from '../lib/api';
import { logout as apiLogout } from '../lib/authApi';
import type { AdminUser } from '../types';

interface AuthContextValue {
  user: AdminUser | null;
  /** True while the initial /auth/me check (session restore) is in flight. */
  initializing: boolean;
  setUser: (u: AdminUser | null) => void;
  logout: () => Promise<void>;
}

const AuthContext = createContext<AuthContextValue | null>(null);

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<AdminUser | null>(null);
  // Only a stored session needs checking; without one there is nothing to wait for.
  const [initializing, setInitializing] = useState(() => getAccessToken() !== null);

  // On mount, if a token pair is already in localStorage from a previous
  // session, confirm it's still valid (and still an admin) via GET /auth/me
  // instead of dropping the user back to the login screen on every refresh.
  useEffect(() => {
    let cancelled = false;
    if (!getAccessToken()) return;
    api
      .get<AdminUser>('/api/auth/me')
      .then((me) => {
        if (cancelled) return;
        if (me.role === 'ADMIN') {
          setUser(me);
        } else {
          clearTokens();
        }
      })
      .catch(() => {
        if (!cancelled) clearTokens();
      })
      .finally(() => {
        if (!cancelled) setInitializing(false);
      });
    return () => {
      cancelled = true;
    };
  }, []);

  const logout = useCallback(async () => {
    await apiLogout();
    setUser(null);
  }, []);

  return (
    <AuthContext.Provider value={{ user, initializing, setUser, logout }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth(): AuthContextValue {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error('useAuth must be used within an AuthProvider');
  return ctx;
}
