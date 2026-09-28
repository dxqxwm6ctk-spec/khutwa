import { Injectable, Logger } from '@nestjs/common';
import type { App } from 'firebase-admin/app';
import { cert, getApps, initializeApp } from 'firebase-admin/app';
import { getMessaging } from 'firebase-admin/messaging';

/**
 * Thin wrapper around the Firebase Admin SDK, mirroring WhatsappService's
 * shape: `isRealProvider` gates every call, so an unconfigured deploy is a
 * silent no-op rather than a crash. Configured with the full service-account
 * JSON in FIREBASE_SERVICE_ACCOUNT_JSON (see .env.example) — Railway and
 * most hosts handle a JSON blob with embedded newlines fine inside one env
 * var, so this avoids shipping a second secret file alongside the app.
 */
@Injectable()
export class PushService {
  private readonly logger = new Logger(PushService.name);
  private app: App | null = null;

  get isRealProvider(): boolean {
    return !!process.env.FIREBASE_SERVICE_ACCOUNT_JSON;
  }

  private getApp(): App {
    if (this.app) return this.app;
    const existing = getApps();
    if (existing.length) {
      this.app = existing[0];
      return this.app;
    }
    const serviceAccount = JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT_JSON!);
    this.app = initializeApp({ credential: cert(serviceAccount) });
    return this.app;
  }

  /**
   * Sends one push to one device token. Returns false for a token Firebase
   * reports as no-longer-valid (uninstalled, or the app cleared its data) so
   * the caller can drop it from DeviceToken; other failures (network,
   * misconfiguration) throw so the outbox retries later.
   */
  async send(token: string, title: string, body: string, data?: Record<string, string>): Promise<boolean> {
    if (!this.isRealProvider) {
      this.logger.log(`[dev] Push to ${token.slice(0, 12)}…: ${title} — ${body}`);
      return true;
    }
    try {
      await getMessaging(this.getApp()).send({
        token,
        notification: { title, body },
        data,
        android: { priority: 'high' },
        apns: { payload: { aps: { sound: 'default' } } },
      });
      return true;
    } catch (e: unknown) {
      const code = (e as { code?: string })?.code;
      if (code === 'messaging/registration-token-not-registered' || code === 'messaging/invalid-registration-token') {
        return false;
      }
      throw e;
    }
  }
}
