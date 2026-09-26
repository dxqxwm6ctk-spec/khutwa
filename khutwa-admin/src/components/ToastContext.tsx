import { createContext, useCallback, useContext, useRef, useState, type ReactNode } from 'react';
import { IconAlertTriangle, IconCheck } from '@tabler/icons-react';

interface ToastOptions {
  /** e.g. "تراجع" — runs the callback and dismisses the toast. */
  action?: { label: string; onClick: () => void };
  tone?: 'success' | 'error';
}

interface Toast extends ToastOptions {
  id: number;
  message: string;
}

interface ToastContextValue {
  showToast: (message: string, options?: ToastOptions) => void;
}

const ToastContext = createContext<ToastContextValue | null>(null);

/** One toast at a time, bottom inline-end, white with a check (or error) mark. */
export function ToastProvider({ children }: { children: ReactNode }) {
  const [toast, setToast] = useState<Toast | null>(null);
  const timer = useRef<ReturnType<typeof setTimeout> | undefined>(undefined);

  const showToast = useCallback((message: string, options: ToastOptions = {}) => {
    clearTimeout(timer.current);
    setToast({ id: Date.now(), message, ...options });
    timer.current = setTimeout(() => setToast(null), options.action ? 6000 : 3200);
  }, []);

  const dismiss = () => {
    clearTimeout(timer.current);
    setToast(null);
  };

  return (
    <ToastContext.Provider value={{ showToast }}>
      {children}
      {toast ? (
        <div
          key={toast.id}
          role="status"
          className="animate-scIn fixed bottom-6 end-8 z-50 flex min-h-12 max-w-[calc(100vw-2rem)] items-center gap-2.5 rounded-[10px] border border-line bg-surface px-3.5 py-2 text-sm shadow-toast"
        >
          <span
            className={`flex h-[22px] w-[22px] shrink-0 items-center justify-center rounded-full text-white ${
              toast.tone === 'error' ? 'bg-error' : 'bg-accent'
            }`}
          >
            {toast.tone === 'error' ? <IconAlertTriangle size={13} stroke={2.4} /> : <IconCheck size={14} stroke={2.6} />}
          </span>
          <span>{toast.message}</span>
          {toast.action ? (
            <button
              type="button"
              onClick={() => {
                toast.action!.onClick();
                dismiss();
              }}
              className="ms-2 font-medium text-accent hover:text-accent-strong"
            >
              {toast.action.label}
            </button>
          ) : null}
        </div>
      ) : null}
    </ToastContext.Provider>
  );
}

export function useToast(): ToastContextValue {
  const ctx = useContext(ToastContext);
  if (!ctx) throw new Error('useToast must be used within a ToastProvider');
  return ctx;
}
