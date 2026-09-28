import { Injectable, Logger, OnModuleDestroy, OnModuleInit } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { PushService } from './push.service';

const TICK_MS = 10_000;
const BATCH = 20;
const MAX_ATTEMPTS = 3;
// A push older than this is never sent — a stale "therapist is on the way"
// notification arriving late is worse than none (mirrors the WhatsApp outbox).
const MAX_AGE_MINUTES = 30;

interface Claimed {
  id: string;
  userId: string;
  kind: string;
  titleAr: string;
  titleEn: string;
  bodyAr: string;
  bodyEn: string;
}

/**
 * Copies in-app notifications to push (Firebase Cloud Messaging), the same
 * outbox shape as WhatsappOutboxService: rows are picked up only once their
 * transaction has committed, a Firebase outage just delays retries (up to
 * three), and FOR UPDATE SKIP LOCKED lets several API instances share the
 * work without double-sending. Sends to every device the user has
 * registered (DeviceToken), in Arabic — the app's default and, so far, only
 * shipped locale for push copy.
 */
@Injectable()
export class PushOutboxService implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(PushOutboxService.name);
  private timer?: NodeJS.Timeout;
  private running = false;

  constructor(
    private prisma: PrismaService,
    private push: PushService,
  ) {}

  onModuleInit() {
    this.timer = setInterval(() => void this.tick(), TICK_MS);
    this.timer.unref();
  }

  onModuleDestroy() {
    clearInterval(this.timer);
  }

  /** Sends one batch; returns how many notifications went out to at least one device. */
  async tick(): Promise<number> {
    if (this.running || !this.push.isRealProvider) return 0;
    this.running = true;
    try {
      const rows = await this.prisma.$queryRawUnsafe<Claimed[]>(
        `UPDATE "Notification" SET "pushSentAt" = now(), "pushAttempts" = "pushAttempts" + 1
         WHERE id IN (
           SELECT id FROM "Notification"
           WHERE "pushSentAt" IS NULL AND "pushAttempts" < $1::int
             AND "createdAt" > now() - make_interval(mins => $2::int)
           ORDER BY "createdAt" LIMIT $3::int
           FOR UPDATE SKIP LOCKED)
         RETURNING id, "userId", kind::text, "titleAr", "titleEn", "bodyAr", "bodyEn"`,
        MAX_ATTEMPTS,
        MAX_AGE_MINUTES,
        BATCH,
      );
      if (!rows.length) return 0;
      const tokensByUser = new Map<string, { token: string; id: string }[]>();
      const devices = await this.prisma.deviceToken.findMany({
        where: { userId: { in: rows.map((r) => r.userId) } },
        select: { id: true, userId: true, token: true },
      });
      for (const d of devices) {
        const list = tokensByUser.get(d.userId) ?? [];
        list.push({ token: d.token, id: d.id });
        tokensByUser.set(d.userId, list);
      }
      let sent = 0;
      for (const r of rows) {
        const tokens = tokensByUser.get(r.userId) ?? [];
        if (!tokens.length) continue;
        let delivered = false;
        for (const { token, id } of tokens) {
          try {
            const ok = await this.push.send(token, r.titleAr, r.bodyAr, { notificationId: r.id, kind: r.kind });
            if (ok) delivered = true;
            else await this.prisma.deviceToken.delete({ where: { id } }).catch(() => {});
          } catch (e) {
            this.logger.warn(`push send failed for device ${id}: ${e}`);
          }
        }
        if (delivered) sent++;
        else await this.prisma.notification.update({ where: { id: r.id }, data: { pushSentAt: null } });
      }
      return sent;
    } catch (e) {
      this.logger.error(`Push outbox failed: ${e instanceof Error ? e.message : e}`);
      return 0;
    } finally {
      this.running = false;
    }
  }
}
