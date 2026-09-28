// Handles push while the dashboard tab isn't focused (or is closed) — the
// counterpart to onMessage() in src/lib/webPush.ts, which only fires while
// the tab is open and focused. Must be plain script (no ES modules/bundler:
// service workers load this as a classic script), hence importScripts and
// the compat SDK build rather than the modular one used elsewhere.
//
// Config is duplicated from .env.example rather than injected at build time
// — a service worker is served as a static file, outside Vite's env
// handling, and Firebase's config values aren't secret (see webPush.ts).
importScripts('https://www.gstatic.com/firebasejs/10.14.1/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.14.1/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'AIzaSyBsGBMYUYD-OqUVQv-G35wb_7_YBjpKAqM',
  authDomain: 'khutwa-application.firebaseapp.com',
  projectId: 'khutwa-application',
  storageBucket: 'khutwa-application.firebasestorage.app',
  messagingSenderId: '5688781305',
  appId: '1:5688781305:web:9c37c26555265f76da7528',
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  const { title, body } = payload.notification ?? {};
  if (!title) return;
  self.registration.showNotification(title, { body, icon: '/favicon.svg' });
});
