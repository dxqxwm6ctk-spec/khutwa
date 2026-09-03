import { useCallback, useEffect, useState } from 'react';
import { ApiError } from './api';

interface UseApiState<T> {
  data: T | null;
  loading: boolean;
  error: string | null;
  /** Re-runs the fetcher (e.g. after a mutation). */
  reload: () => void;
}

/**
 * Small shared data-fetching hook used across the admin pages. Runs `fetcher`
 * once on mount (and whenever `deps` change), tracks loading/error state, and
 * exposes `reload` for manual refetches after a mutation (e.g. approving a
 * verification request, running payouts).
 */
export function useApi<T>(fetcher: () => Promise<T>, deps: unknown[] = []): UseApiState<T> {
  const [data, setData] = useState<T | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [reloadTick, setReloadTick] = useState(0);

  const reload = useCallback(() => setReloadTick((t) => t + 1), []);

  useEffect(() => {
    let cancelled = false;
    setLoading(true);
    setError(null);
    fetcher()
      .then((res) => {
        if (!cancelled) setData(res);
      })
      .catch((err) => {
        if (cancelled) return;
        const message = err instanceof ApiError ? err.message : err instanceof Error ? err.message : 'Something went wrong';
        setError(message);
      })
      .finally(() => {
        if (!cancelled) setLoading(false);
      });
    return () => {
      cancelled = true;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [...deps, reloadTick]);

  return { data, loading, error, reload };
}
