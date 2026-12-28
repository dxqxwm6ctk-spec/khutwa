import { INestApplication } from '@nestjs/common';
import { PrismaClient } from '@prisma/client';
import { createServer, type Server } from 'http';
import { AddressInfo } from 'net';
import request from 'supertest';
import { WhatsappService } from '../src/auth/whatsapp.service';
import { WhatsappOutboxService } from '../src/notifications/whatsapp-outbox.service';
import { assertTestDatabase, createApp, login, PHONES, resetBookings } from './helpers';

/** Booking notifications copied to WhatsApp through a (fake) OpenWA gateway. */
describe('WhatsApp notifications via OpenWA (e2e)', () => {
  let app: INestApplication;
  let gateway: Server;
  const prisma = new PrismaClient();
  const sent: { url: string; key: string | undefined; body: { chatId: string; text: string } }[] = [];
  let failNext = 0;
  const env = { ...process.env };

  beforeAll(async () => {
    assertTestDatabase();
    await resetBookings(prisma);
    app = await createApp();
    // A stand-in for the gateway, speaking the routes Khutwa uses.
    gateway = createServer((req, res) => {
      let raw = '';
      req.on('data', (c) => (raw += c));
      req.on('end', () => {
        if (req.method === 'GET' && req.url === '/api/sessions/sess-1') {
          res.writeHead(200, { 'content-type': 'application/json' }).end(JSON.stringify({ status: 'ready', phone: '962790009999' }));
          return;
        }
        if (req.method === 'GET' && req.url === '/api/sessions') {
          res.writeHead(200, { 'content-type': 'application/json' }).end(JSON.stringify([{ id: 'other', name: 'other' }, { id: 'sess-1', name: 'khutwa' }]));
          return;
        }
        if (req.method === 'POST' && req.url === '/api/sessions/sess-1/messages/send-text') {
          if (failNext > 0) {
            failNext--;
            res.writeHead(503).end();
            return;
          }
          sent.push({ url: req.url, key: req.headers['x-api-key'] as string, body: JSON.parse(raw) });
          res.writeHead(201, { 'content-type': 'application/json' }).end('{}');
          return;
        }
        res.writeHead(404).end();
      });
    });
    await new Promise<void>((r) => gateway.listen(0, r));
  });

  afterAll(async () => {
    process.env = env;
    gateway.close();
    await app.close();
    await prisma.$disconnect();
  });

  const useGateway = () => {
    const { port } = gateway.address() as AddressInfo;
    Object.assign(process.env, {
      WHATSAPP_PROVIDER: 'openwa',
      WHATSAPP_API_URL: `http://127.0.0.1:${port}`,
      WHATSAPP_SESSION_ID: 'sess-1',
      WHATSAPP_API_KEY: 'test-key',
      WHATSAPP_BASE_PATH: '/api',
    });
  };

  it('sends new booking notices once, retries failures, and skips chat and stale rows', async () => {
    const patient = await login(app, PHONES.patient, 'PATIENT');
    const admin = await login(app, PHONES.admin);
    const outbox = app.get(WhatsappOutboxService);
    // The platform health check answers without auth.
    expect((await request(app.getHttpServer()).get('/api/health').expect(200)).body).toEqual({ ok: true });

    // Not configured: nothing is sent, and the dashboard says so.
    expect(await outbox.tick()).toBe(0);
    expect((await request(app.getHttpServer()).get('/api/admin/whatsapp').set(admin.auth).expect(200)).body).toMatchObject({
      configured: false,
      session: null,
    });

    useGateway();
    const base = { userId: patient.userId, titleAr: 'تم تأكيد الحجز', titleEn: 'Booking confirmed', bodyAr: 'الموعد غداً', bodyEn: 'See you tomorrow' };
    const fresh = await prisma.notification.create({ data: { ...base, kind: 'REMINDER' } });
    await prisma.notification.create({ data: { ...base, kind: 'MESSAGE' } });
    await prisma.notification.create({ data: { ...base, kind: 'REMINDER', createdAt: new Date(Date.now() - 2 * 3600_000) } });

    failNext = 1;
    expect(await outbox.tick()).toBe(0); // the gateway was down
    expect(await outbox.tick()).toBe(1); // …and the retry went through
    expect(await outbox.tick()).toBe(0); // never twice
    expect(sent).toHaveLength(1);
    expect(sent[0].key).toBe('test-key');
    expect(sent[0].body.chatId).toBe(`${PHONES.patient.replace(/\D/g, '')}@c.us`);
    expect(sent[0].body.text).toContain('تم تأكيد الحجز');
    expect(sent[0].body.text).toContain('Booking confirmed');
    expect((await prisma.notification.findUniqueOrThrow({ where: { id: fresh.id } })).whatsappSentAt).toBeTruthy();

    // The admin switch turns it off.
    await request(app.getHttpServer()).patch('/api/admin/settings').set(admin.auth).send({ whatsapp_notifications: 'false' }).expect(200);
    await prisma.notification.create({ data: { ...base, kind: 'REQUEST' } });
    expect(await outbox.tick()).toBe(0);
    await request(app.getHttpServer()).patch('/api/admin/settings').set(admin.auth).send({ whatsapp_notifications: 'true' }).expect(200);
    expect(await outbox.tick()).toBe(1);

    const status = await request(app.getHttpServer()).get('/api/admin/whatsapp').set(admin.auth).expect(200);
    expect(status.body).toMatchObject({ configured: true, enabled: true, session: { status: 'ready', phone: '962790009999' }, sentLastDay: 2 });
    await request(app.getHttpServer()).get('/api/admin/whatsapp').set(patient.auth).expect(403);
  });

  it('finds the session by name, and retries a code while the gateway wakes up', async () => {
    useGateway();
    delete process.env.WHATSAPP_SESSION_ID;
    process.env.WHATSAPP_SESSION_NAME = 'khutwa';
    const whatsapp = app.get(WhatsappService);
    expect(whatsapp.isRealProvider).toBe(true);
    expect(await whatsapp.sessionStatus()).toMatchObject({ status: 'ready' });

    sent.length = 0;
    failNext = 1;
    whatsapp.retryInBackground('+962790000077', 'old code', Date.now() + 5000, 50);
    whatsapp.retryInBackground('+962790000077', 'new code', Date.now() + 5000, 50);
    await new Promise((r) => setTimeout(r, 1000));
    expect(sent.map((m) => m.body.text)).toEqual(['new code']); // retried once, and only the newest

    // Asking for a code while the gateway is down still answers normally.
    failNext = 1;
    await request(app.getHttpServer()).post('/api/auth/otp/request').send({ phone: '+962790000078' }).expect((r) => {
      if (r.status >= 300) throw new Error(`status ${r.status}`);
    });

    process.env.WHATSAPP_SESSION_NAME = 'missing';
    expect(await whatsapp.sessionStatus()).toEqual({ status: 'not_found', phone: null });
    await expect(whatsapp.send('+962790000077', 'x')).rejects.toThrow('WHATSAPP_SEND_FAILED');
    delete process.env.WHATSAPP_SESSION_NAME;
  });
});
