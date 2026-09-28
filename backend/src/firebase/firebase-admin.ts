import type { App } from 'firebase-admin/app';
import { cert, getApps, initializeApp } from 'firebase-admin/app';

/** Whether FIREBASE_SERVICE_ACCOUNT_JSON is set (push and Google sign-in both need it). */
export const firebaseConfigured = (): boolean => !!process.env.FIREBASE_SERVICE_ACCOUNT_JSON;

/** The single firebase-admin app, initialized on first use. Callers must check [firebaseConfigured] first. */
export function firebaseApp(): App {
  const existing = getApps();
  if (existing.length) return existing[0];
  return initializeApp({ credential: cert(JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT_JSON!)) });
}
