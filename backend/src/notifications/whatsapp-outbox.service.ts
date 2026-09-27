import { Injectable, Logger, OnModuleDestroy, OnModuleInit } from '@nestjs/common';
import { WhatsappService } from '../auth/whatsapp.service';
import { SettingsService } from '../config/settings.service';
import { PrismaService } from '../prisma/prisma.service';

const TICK_MS = 10_000;
const BATCH = 20;
const MAX_ATTEMPTS = 3;
// Notifications older than this are never sent (e.g. after the feature is
// switched on, or a long gateway outage) — a stale "therapist is on the
// way" is worse than none.
const MAX_AGE_MINUTES = 30;
// Booking, payout and licence notices go to WhatsApp; chat has its own
// push and promotions stay in the app.
const KINDS = ['REQUEST', 'REMINDER', 'PAYOUT', 'LICENSE'];

interface Claimed {
  id: string;
  userId: string;
  titleAr: string;
  bodyAr: string;
  titleEn: string;
  bodyEn: string;
}

/**
 * Copies in-app notifications to WhatsApp through the OpenWA gateway.
 *
 * An outbox rather than a send at each call site: rows are picked up only
 * once their transaction has committed, a gateway outage just delays them
 * (up to three tries), and FOR UPDATE SKIP LOCKED lets several API instances
 * share the work without sending anything twice. Does nothing unless the
 * gateway is configured (WHATSAPP_PROVIDER=openwa) and the admin setting
 * whatsapp_notifications is on.
 */
@Injectable()
export class WhatsappOutboxService implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(WhatsappOutboxService.name);
  private timer?: NodeJS.Timeout;
  private running = false;

  constructor(
    private prisma: PrismaService,
    private whatsapp: WhatsappService,
    private settings: SettingsService,
  ) {}

  onModuleInit() {
    this.timer = setInterval(() => void this.tick(), TICK_MS);
    this.timer.unref();
  }

  onModuleDestroy() {
    clearInterval(this.timer);
  }

  /** Sends one batch; returns how many messages went out. */
  async tick(): Promise<number> {
    if (this.running || !this.whatsapp.isRealProvider) return 0;
    if (!(await this.settings.flag('whatsapp_notifications'))) return 0;
    this.running = true;
    try {
      const rows = await this.prisma.$queryRawUnsafe<Claimed[]>(
        `UPDATE "Notification" SET "whatsappSentAt" = now(), "whatsappAttempts" = "whatsappAttempts" + 1
         WHERE id IN (
           SELECT id FROM "Notification"
           WHERE "whatsappSentAt" IS NULL AND "whatsappAttempts" < $1::int
             AND kind::text = ANY($2::text[])
             AND "createdAt" > now() - make_interval(mins => $3::int)
           ORDER BY "createdAt" LIMIT $4::int
           FOR UPDATE SKIP LOCKED)
         RETURNING id, "userId", "titleAr", "bodyAr", "titleEn", "bodyEn"`,
        MAX_ATTEMPTS,
        KINDS,
        MAX_AGE_MINUTES,
        BATCH,
      );
      if (!rows.length) return 0;
      const phones = new Map(
        (await this.prisma.user.findMany({ where: { id: { in: rows.map((r) => r.userId) } }, select: { id: true, phone: true } })).map(
          (u) => [u.id, u.phone],
        ),
      );
      let sent = 0;
      for (const r of rows) {
        const phone = phones.get(r.userId);
        if (!phone) continue;
        try {
          await this.whatsapp.send(phone, WhatsappOutboxService.text(r));
          sent++;
        } catch {
          // Put it back for another try (the attempt is already counted).
          await this.prisma.notification.update({ where: { id: r.id }, data: { whatsappSentAt: null } });
        }
      }
      return sent;
    } catch (e) {
      this.logger.error(`WhatsApp outbox failed: ${e instanceof Error ? e.message : e}`);
      return 0;
    } finally {
      this.running = false;
    }
  }

  /** Arabic first (the app's default), English below. */
  static text(n: { titleAr: string; bodyAr: string; titleEn: string; bodyEn: string }): string {
    return [`*${n.titleAr}*`, n.bodyAr, '', `*${n.titleEn}*`, n.bodyEn, '', 'خِطوة · Khutwa'].join('\n');
  }
}
