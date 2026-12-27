import type { App } from 'firebase-admin/app';
import { cert, getApps, initializeApp } from 'firebase-admin/app';

/** Whether FIREBASE_SERVICE_ACCOUNT_JSON is set (needed for push). */
export const firebaseConfigured = (): boolean => !!process.env.FIREBASE_SERVICE_ACCOUNT_JSON;

/** The single firebase-admin app, initialized on first use. Callers must check [firebaseConfigured] first. */
export function firebaseApp(): App {
  const existing = getApps().find((a) => a.name === '[DEFAULT]');
  if (existing) return existing;
  return initializeApp({ credential: cert(JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT_JSON!)) });
}

const SIGN_IN_APP = 'sign-in';

/** Whether Google and Apple sign-in can be checked: that takes only the
 * (public) project ID, no service account. */
export const firebaseSignInConfigured = (): boolean => !!process.env.FIREBASE_PROJECT_ID || firebaseConfigured();

/** The app used to verify sign-in tokens. They are checked against Google's
 * public keys, so without a service account the project ID is enough. */
export function firebaseSignInApp(): App {
  if (firebaseConfigured()) return firebaseApp();
  const existing = getApps().find((a) => a.name === SIGN_IN_APP);
  return existing ?? initializeApp({ projectId: process.env.FIREBASE_PROJECT_ID }, SIGN_IN_APP);
}
