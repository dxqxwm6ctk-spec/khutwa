import { Injectable, Logger } from '@nestjs/common';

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
 * this process, and is addressed by WHATSAPP_SESSION_ID.
 */
@Injectable()
export class WhatsappService {
  private readonly logger = new Logger(WhatsappService.name);

  get isRealProvider(): boolean {
    return (
      process.env.WHATSAPP_PROVIDER === 'openwa' &&
      !!process.env.WHATSAPP_API_URL &&
      !!process.env.WHATSAPP_SESSION_ID &&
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

  async send(phone: string, message: string): Promise<void> {
    if (!this.isRealProvider) {
      this.logger.log(`[dev] WhatsApp to ${phone}: ${message}`);
      return;
    }
    const sessionId = process.env.WHATSAPP_SESSION_ID!;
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

  /** The gateway session's state ("ready", "qr_ready", "disconnected", …)
   * and linked number, for the admin dashboard. Null when not configured;
   * status "unreachable" when the gateway can't be reached. Uses
   * GET {base}/sessions/{id} (OpenWA's session.controller.ts). */
  async sessionStatus(): Promise<{ status: string; phone: string | null } | null> {
    if (!this.isRealProvider) return null;
    try {
      const res = await fetch(`${this.baseUrl}/sessions/${process.env.WHATSAPP_SESSION_ID}`, {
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
