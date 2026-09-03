import { Injectable, Logger } from '@nestjs/common';

/**
 * Swappable SMS delivery layer, controlled via environment variables:
 *
 *  - SMS_PROVIDER=dev (default): no real send — the code is logged, and the
 *    OTP request endpoint echoes it back as `devCode` outside production.
 *  - SMS_PROVIDER=http: delivers via an external provider with a POST to
 *    SMS_API_URL, header Authorization: Bearer SMS_API_KEY, body
 *    { to, message }. Fits most local providers, or a thin shim in front of
 *    something like Twilio.
 */
@Injectable()
export class SmsService {
  private readonly logger = new Logger(SmsService.name);

  get isRealProvider(): boolean {
    return process.env.SMS_PROVIDER === 'http' && !!process.env.SMS_API_URL;
  }

  async send(phone: string, message: string): Promise<void> {
    if (!this.isRealProvider) {
      this.logger.log(`[dev] SMS to ${phone}: ${message}`);
      return;
    }
    const res = await fetch(process.env.SMS_API_URL!, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        ...(process.env.SMS_API_KEY
          ? { Authorization: `Bearer ${process.env.SMS_API_KEY}` }
          : {}),
      },
      body: JSON.stringify({ to: phone, message }),
    });
    if (!res.ok) {
      // Failure details are never surfaced to the client — logged only.
      this.logger.error(`Failed to send SMS to ${phone}: HTTP ${res.status}`);
      throw new Error('SMS_SEND_FAILED');
    }
  }
}
