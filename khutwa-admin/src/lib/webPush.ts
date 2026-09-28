import { initializeApp, type FirebaseApp } from 'firebase/app';
import { getMessaging, getToken, onMessage, isSupported, type Messaging } from 'firebase/messaging';
import { api } from './api';

/**
 * Browser push (FCM for Web) for the admin dashboard, mirroring
 * khutwa_physio's lib/core/push.dart: every call is best-effort and never
 * throws into the caller, so a missing/broken Firebase config just means no
 * push — the realtime socket toast (see App.tsx) still works either way.
 *
 * Config comes from Vite env vars (see .env.example) rather than a
 * google-services-style file, since a Vite app has no build step that reads
 * one — unset means push init silently no-ops.
 */
const config = {
  apiKey: import.meta.env.VITE_FIREBASE_API_KEY,
  authDomain: import.meta.env.VITE_FIREBASE_AUTH_DOMAIN,
  projectId: import.meta.env.VITE_FIREBASE_PROJECT_ID,
  storageBucket: import.meta.env.VITE_FIREBASE_STORAGE_BUCKET,
  messagingSenderId: import.meta.env.VITE_FIREBASE_MESSAGING_SENDER_ID,
  appId: import.meta.env.VITE_FIREBASE_APP_ID,
};
const vapidKey = import.meta.env.VITE_FIREBASE_VAPID_KEY as string | undefined;

let app: FirebaseApp | null = null;
let messaging: Messaging | null = null;
let initialized = false;

async function ensureInit(): Promise<Messaging | null> {
  if (initialized) return messaging;
  initialized = true;
  if (!config.apiKey || !vapidKey) return null; // not configured yet
  if (!(await isSupported().catch(() => false))) return null; // e.g. Safari without push support
  try {
    app = initializeApp(config);
    await navigator.serviceWorker.register('/firebase-messaging-sw.js');
    messaging = getMessaging(app);
    onMessage(messaging, (payload) => {
      // The tab is focused (that's the only time onMessage fires instead of
      // the service worker) — App.tsx's socket toast already covers this
      // case, so this only needs to exist to stop FCM logging a warning
      // about a missing foreground handler.
      void payload;
    });
    return messaging;
  } catch (e) {
    console.warn('webPush: Firebase not configured, push disabled', e);
    return null;
  }
}

/** Requests permission (if not already granted/denied) and registers this
 * browser's token with the backend. Call once after login. */
export async function registerWebPush(): Promise<void> {
  const m = await ensureInit();
  if (!m) return;
  try {
    if (Notification.permission === 'default') {
      const perm = await Notification.requestPermission();
      if (perm !== 'granted') return;
    }
    if (Notification.permission !== 'granted') return;
    const token = await getToken(m, { vapidKey });
    if (token) await api.post('/api/notifications/device-token', { token, platform: 'WEB' });
  } catch (e) {
    console.warn('webPush: could not register token', e);
  }
}

/** A same-tab system notification for an event that already arrived over
 * the realtime socket (see App.tsx) — gives a desktop notification even
 * though the toast already covered the in-tab case, matching what a native
 * push would do if the tab weren't focused. */
export function notifyBrowser(title: string, body: string, rtl: boolean): void {
  if (typeof Notification === 'undefined' || Notification.permission !== 'granted') return;
  try {
    new Notification(title, { body, dir: rtl ? 'rtl' : 'ltr', icon: '/favicon.svg' });
  } catch {
    // Best-effort — some browsers (e.g. iOS Safari PWA) restrict this API.
  }
}
