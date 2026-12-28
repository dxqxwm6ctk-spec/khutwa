import { Injectable, Logger, OnModuleDestroy, OnModuleInit } from '@nestjs/common';

const WAKE_EVERY_MS = 10 * 60_000;
const RETRY_EVERY_MS = 10_000;

/**
 * Swappable WhatsApp delivery layer, mirroring SmsService:
 *
 *  - WHATSAPP_PROVIDER=dev (default): no real send — the code is logged only.
 *  - WHATSAPP_PROVIDER=openwa: sends through a self-hosted OpenWA gateway.
 *
 * Contract verified against the gateway's own source (message.controller.ts
 * and send-message.dto.ts), not guessed:
 *   POST {WHATSAPP_API_URL}{BASE_PATH}/sessions/{SESSION_ID}/messages/send-text
 *   Header: X-API-Key: {WHATSAPP_API_KEY}
 *   Body:   { chatId: "<digits>@c.us", text: string }
 *
 * BASE_PATH defaults to `/api` — confirmed against a deployed gateway, which
 * serves the dashboard SPA at the root and the REST API under `/api`. It stays
 * configurable because the prefix differs between gateway builds: set
 * WHATSAPP_BASE_PATH="" for one that mounts routes at the root.
 *
 * One session serves the whole system; it lives inside the gateway, not in
 * this process, and is addressed by WHATSAPP_SESSION_ID — or, on a gateway
 * without a persistent disk (each relink gives the session a new ID), by
 * WHATSAPP_SESSION_NAME, looked up through GET {base}/sessions.
 */
@Injectable()
export class WhatsappService implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(WhatsappService.name);
  private wakeTimer?: NodeJS.Timeout;
  /** The latest message being retried, per phone. */
  private readonly retrying = new Map<string, symbol>();

  /** A gateway on a free host sleeps when idle and takes about a minute to
   * wake, so it is woken with the API and kept up for as long as the API is. */
  onModuleInit() {
    const wake = () => {
      if (!this.isRealProvider) return;
      fetch(`${this.baseUrl}/health`, { signal: AbortSignal.timeout(90_000) }).catch(() => undefined);
    };
    wake();
    this.wakeTimer = setInterval(wake, WAKE_EVERY_MS);
    this.wakeTimer.unref();
  }

  onModuleDestroy() {
    clearInterval(this.wakeTimer);
    this.retrying.clear();
  }

  get isRealProvider(): boolean {
    return (
      process.env.WHATSAPP_PROVIDER === 'openwa' &&
      !!process.env.WHATSAPP_API_URL &&
      !!(process.env.WHATSAPP_SESSION_ID || process.env.WHATSAPP_SESSION_NAME) &&
      !!process.env.WHATSAPP_API_KEY
    );
  }

  private get baseUrl(): string {
    const root = process.env.WHATSAPP_API_URL!.replace(/\/$/, '');
    // Defaults to /api: verified against a deployed gateway, where
    // POST /api/sessions/.../send-text answers 401 (route exists, key needed)
    // while the same path without the prefix answers 404. Set the variable to
    // an empty string for a build that mounts routes at the root instead.
    const prefix = (process.env.WHATSAPP_BASE_PATH ?? '/api').replace(
      /\/$/,
      '',
    );
    return `${root}${prefix}`;
  }

  /** +9627XXXXXXXX -> "9627XXXXXXXX@c.us", the chatId OpenWA expects. */
  private toChatId(phone: string): string {
    return `${phone.replace(/\D/g, '')}@c.us`;
  }

  /** The configured session's ID, or null when no session has the configured name. */
  private async sessionId(timeoutMs: number): Promise<string | null> {
    if (process.env.WHATSAPP_SESSION_ID) return process.env.WHATSAPP_SESSION_ID;
    const res = await fetch(`${this.baseUrl}/sessions`, {
      headers: { 'X-API-Key': process.env.WHATSAPP_API_KEY! },
      signal: AbortSignal.timeout(timeoutMs),
    });
    if (!res.ok) throw new Error(`WHATSAPP_SESSION_LOOKUP_HTTP_${res.status}`);
    const sessions = (await res.json()) as { id: string; name: string }[];
    return sessions.find((s) => s.name === process.env.WHATSAPP_SESSION_NAME)?.id ?? null;
  }

  async send(phone: string, message: string): Promise<void> {
    if (!this.isRealProvider) {
      this.logger.log(`[dev] WhatsApp to ${phone}: ${message}`);
      return;
    }
    const sessionId = await this.sessionId(10000);
    if (!sessionId) {
      this.logger.error('The WhatsApp session is not linked on the gateway');
      throw new Error('WHATSAPP_SEND_FAILED');
    }
    const res = await fetch(
      `${this.baseUrl}/sessions/${sessionId}/messages/send-text`,
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'X-API-Key': process.env.WHATSAPP_API_KEY!,
        },
        body: JSON.stringify({
          chatId: this.toChatId(phone),
          text: message,
        }),
        // A hung gateway must not hold the OTP request open indefinitely.
        signal: AbortSignal.timeout(15000),
      },
    );
    if (!res.ok) {
      // Gateway details are never surfaced to the client — logged only.
      this.logger.error(
        `Failed to send WhatsApp to ${phone}: HTTP ${res.status}`,
      );
      throw new Error('WHATSAPP_SEND_FAILED');
    }
  }

  /** Keeps trying to send in the background until [until] (epoch ms), e.g. while
   * the gateway is waking up. A newer message to the same phone replaces it. */
  retryInBackground(phone: string, message: string, until: number, everyMs = RETRY_EVERY_MS): void {
    const token = Symbol(phone);
    this.retrying.set(phone, token);
    const attempt = async () => {
      if (this.retrying.get(phone) !== token) return;
      if (Date.now() >= until) {
        this.retrying.delete(phone);
        this.logger.error(`Gave up sending WhatsApp to ${phone}`);
        return;
      }
      try {
        await this.send(phone, message);
        if (this.retrying.get(phone) === token) this.retrying.delete(phone);
      } catch {
        setTimeout(() => void attempt(), everyMs).unref();
      }
    };
    setTimeout(() => void attempt(), everyMs).unref();
  }

  /** Drops a pending background retry for [phone]. */
  cancelRetry(phone: string): void {
    this.retrying.delete(phone);
  }

  /** The gateway session's state ("ready", "qr_ready", "disconnected", …)
   * and linked number, for the admin dashboard. Null when not configured;
   * status "unreachable" when the gateway can't be reached. Uses
   * GET {base}/sessions/{id} (OpenWA's session.controller.ts). */
  async sessionStatus(): Promise<{ status: string; phone: string | null } | null> {
    if (!this.isRealProvider) return null;
    try {
      const sessionId = await this.sessionId(8000);
      if (!sessionId) return { status: 'not_found', phone: null };
      const res = await fetch(`${this.baseUrl}/sessions/${sessionId}`, {
        headers: { 'X-API-Key': process.env.WHATSAPP_API_KEY! },
        signal: AbortSignal.timeout(8000),
      });
      if (!res.ok) return { status: res.status === 404 ? 'not_found' : `http_${res.status}`, phone: null };
      const body = (await res.json()) as { status?: string; phone?: string | null };
      return { status: body.status ?? 'unknown', phone: body.phone ?? null };
    } catch {
      return { status: 'unreachable', phone: null };
    }
  }
}
