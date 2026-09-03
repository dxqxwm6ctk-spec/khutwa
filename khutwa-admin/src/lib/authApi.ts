import { api, clearTokens, setTokens } from './api';
import type { AdminUser } from '../types';

export interface OtpRequestResponse {
  phone: string;
  message: string;
  devCode?: string;
}

export interface OtpVerifyResponse {
  accessToken: string;
  refreshToken: string;
  user: AdminUser;
}

export function requestOtp(phone: string) {
  return api.post<OtpRequestResponse>('/api/auth/otp/request', { phone });
}

export function verifyOtp(phone: string, code: string) {
  return api.post<OtpVerifyResponse>('/api/auth/otp/verify', { phone, code });
}

/** Persists the token pair only after the caller has confirmed user.role === 'ADMIN'. */
export function persistSession(res: OtpVerifyResponse) {
  setTokens(res.accessToken, res.refreshToken);
}

export async function logout() {
  const refreshToken = localStorage.getItem('khutwa_admin_refresh_token');
  clearTokens();
  if (refreshToken) {
    // Best-effort — we've already cleared local tokens regardless of outcome.
    try {
      await api.post('/api/auth/logout', { refreshToken });
    } catch {
      // Ignore network/server errors on logout; local session is already cleared.
    }
  }
}
