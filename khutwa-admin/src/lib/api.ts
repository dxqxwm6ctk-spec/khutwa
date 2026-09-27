/**
 * Fetch-based API client for the Khutwa NestJS backend.
 *
 * Base URL: VITE_API_URL if set, otherwise '' (same-origin). Same-origin
 * works because vite.config.ts proxies /api/* to http://localhost:3000 in
 * dev, so the browser never makes a cross-origin request — no CORS
 * configuration needed on the backend for local development. In production
 * set VITE_API_URL to the deployed API's origin (e.g. https://api.khutwa.jo).
 */
export const API_BASE = import.meta.env.VITE_API_URL ?? '';

const ACCESS_TOKEN_KEY = 'khutwa_admin_access_token';
const REFRESH_TOKEN_KEY = 'khutwa_admin_refresh_token';

export function getAccessToken(): string | null {
  return localStorage.getItem(ACCESS_TOKEN_KEY);
}

export function getRefreshToken(): string | null {
  return localStorage.getItem(REFRESH_TOKEN_KEY);
}

export function setTokens(accessToken: string, refreshToken: string): void {
  localStorage.setItem(ACCESS_TOKEN_KEY, accessToken);
  localStorage.setItem(REFRESH_TOKEN_KEY, refreshToken);
}

export function clearTokens(): void {
  localStorage.removeItem(ACCESS_TOKEN_KEY);
  localStorage.removeItem(REFRESH_TOKEN_KEY);
}

/**
 * Error thrown for any non-2xx response. `body` carries the parsed JSON
 * error payload when available (Nest's default shape is
 * { statusCode, message, error }, where `message` may be a string or an
 * array of strings from class-validator).
 */
export class ApiError extends Error {
  status: number;
  body: unknown;

  constructor(status: number, body: unknown, message: string) {
    super(message);
    this.name = 'ApiError';
    this.status = status;
    this.body = body;
  }
}

function extractMessage(body: unknown, fallback: string): string {
  if (body && typeof body === 'object' && 'message' in body) {
    const msg = (body as { message?: unknown }).message;
    if (typeof msg === 'string') return msg;
    if (Array.isArray(msg)) return msg.join(', ');
  }
  return fallback;
}

let refreshPromise: Promise<boolean> | null = null;

/** Calls POST /api/auth/refresh with the stored refresh token, persists the
 * rotated pair on success. Concurrent 401s share a single in-flight refresh
 * so we don't burn the (single-use, rotating) refresh token on a race. */
async function refreshTokens(): Promise<boolean> {
  if (!refreshPromise) {
    refreshPromise = (async () => {
      const refreshToken = getRefreshToken();
      if (!refreshToken) return false;
      try {
        const res = await fetch(`${API_BASE}/api/auth/refresh`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ refreshToken }),
        });
        if (!res.ok) {
          clearTokens();
          return false;
        }
        const data = (await res.json()) as { accessToken: string; refreshToken: string };
        setTokens(data.accessToken, data.refreshToken);
        return true;
      } catch {
        return false;
      }
    })().finally(() => {
      refreshPromise = null;
    });
  }
  return refreshPromise;
}

interface RequestOptions {
  method?: 'GET' | 'POST' | 'PATCH' | 'DELETE';
  body?: unknown;
  /** Internal: set on the retry attempt to prevent infinite 401 loops. */
  _isRetry?: boolean;
}

async function request<T>(path: string, options: RequestOptions = {}): Promise<T> {
  const { method = 'GET', body, _isRetry = false } = options;
  const headers: Record<string, string> = {};
  const accessToken = getAccessToken();
  if (accessToken) headers['Authorization'] = `Bearer ${accessToken}`;
  if (body !== undefined) headers['Content-Type'] = 'application/json';

  let res: Response;
  try {
    res = await fetch(`${API_BASE}${path}`, {
      method,
      headers,
      body: body !== undefined ? JSON.stringify(body) : undefined,
    });
  } catch (err) {
    // Network-level failure (server down, DNS, CORS block) — distinct from
    // an auth failure, which arrives as a normal HTTP response below.
    throw new ApiError(0, null, err instanceof Error ? err.message : 'Network error');
  }

  if (res.status === 401 && !_isRetry && getRefreshToken()) {
    const refreshed = await refreshTokens();
    if (refreshed) {
      return request<T>(path, { method, body, _isRetry: true });
    }
    clearTokens();
  }

  if (!res.ok) {
    let parsedBody: unknown = null;
    try {
      parsedBody = await res.json();
    } catch {
      // No JSON body — leave parsedBody null.
    }
    throw new ApiError(res.status, parsedBody, extractMessage(parsedBody, `Request failed with status ${res.status}`));
  }

  if (res.status === 204) return undefined as T;
  return (await res.json()) as T;
}

export const api = {
  get: <T>(path: string) => request<T>(path, { method: 'GET' }),
  post: <T>(path: string, body?: unknown) => request<T>(path, { method: 'POST', body }),
  patch: <T>(path: string, body?: unknown) => request<T>(path, { method: 'PATCH', body }),
  delete: <T>(path: string) => request<T>(path, { method: 'DELETE' }),
};
