import { INestApplication } from '@nestjs/common';
import { PrismaClient } from '@prisma/client';
import request from 'supertest';
import { currentDay } from '../src/config/month';
import { at, assertTestDatabase, createApp, login, PHONES, resetBookings } from './helpers';

describe('Security and validation (e2e)', () => {
  let app: INestApplication;
  const prisma = new PrismaClient();
  const http = () => request(app.getHttpServer());

  beforeAll(async () => {
    assertTestDatabase();
    await resetBookings(prisma);
    app = await createApp();
  });

  afterAll(async () => {
    await app.close();
    await prisma.$disconnect();
  });

  it('never lets someone sign up as an admin', async () => {
    const phone = '+962791230001';
    await prisma.user.deleteMany({ where: { phone } });
    await http().post('/api/auth/otp/request').send({ phone }).expect(201);
    await http().post('/api/auth/otp/verify').send({ phone, code: process.env.OTP_MASTER_CODE, role: 'ADMIN' }).expect(400);
    await http().post('/api/auth/social').send({ idToken: 'x', role: 'ADMIN' }).expect(400);
    expect(await prisma.user.findUnique({ where: { phone } })).toBeNull();
  });

  it('checks Google and Apple tokens with just the Firebase project ID', async () => {
    const saved = process.env.FIREBASE_PROJECT_ID;
    delete process.env.FIREBASE_PROJECT_ID;
    await http().post('/api/auth/social').send({ idToken: 'x' }).expect(503);
    process.env.FIREBASE_PROJECT_ID = 'khutwa-application';
    await http().post('/api/auth/social').send({ idToken: 'x' }).expect(401);
    if (saved === undefined) delete process.env.FIREBASE_PROJECT_ID;
    else process.env.FIREBASE_PROJECT_ID = saved;
  });

  it('gives a new pair to only one of several simultaneous refreshes', async () => {
    const res = await http()
      .post('/api/auth/otp/verify')
      .send({ phone: PHONES.patient, code: process.env.OTP_MASTER_CODE })
      .expect(201);
    const { refreshToken } = res.body;
    const codes = await Promise.all(
      [1, 2, 3, 4, 5].map(() => http().post('/api/auth/refresh').send({ refreshToken }).then((r) => r.status)),
    );
    expect(codes.filter((c) => c === 201)).toHaveLength(1);
    expect(codes.filter((c) => c === 401)).toHaveLength(4);
  });

  it('answers bad input with 400, not 500', async () => {
    const patient = await login(app, PHONES.patient);
    const admin = await login(app, PHONES.admin);
    await http().get('/api/therapists?gender=xx').expect(400);
    await http().get('/api/therapists?q=%00').expect(400);
    await http().get('/api/admin/appointments?status=xx').set(admin.auth).expect(400);
    await http().get('/api/exercises/log?date=abc').set(patient.auth).expect(400);
    await http().patch('/api/auth/me').set(patient.auth).send({ name: '    ' }).expect(400);
    const address = { titleAr: 'a', titleEn: 'a', detailAr: 'a', detailEn: 'a' };
    await http().post('/api/patients/addresses').set(patient.auth).send({ ...address, isDefault: 'yes' }).expect(400);
    await http().post('/api/patients/addresses').set(patient.auth).send({ ...address, titleAr: 'a'.repeat(101) }).expect(400);
  });

  it('counts exercises on the Amman day, also just after midnight', () => {
    expect(currentDay(new Date('2026-12-27T21:30:00Z'))).toBe('2026-12-28');
    expect(currentDay(new Date('2026-12-28T20:59:00Z'))).toBe('2026-12-28');
  });

  it('accepts only known settings with sensible values', async () => {
    const admin = await login(app, PHONES.admin);
    const patch = (body: object) => http().patch('/api/admin/settings').set(admin.auth).send(body);
    await patch({ made_up: '1' }).expect(400);
    await patch({ commission_home_pct: '101' }).expect(400);
    await patch({ commission_home_pct: '-1' }).expect(400);
    await patch({ require_home_plan: 'maybe' }).expect(400);
    await patch({ travel_allowance_jod: { a: 1 } }).expect(400);
    await patch({ commission_home_pct: '22', support_whatsapp: '962770600234', require_home_plan: 'true' }).expect(200);
  });

  it("keeps a therapist's licence, bank and review details from patients", async () => {
    const patient = await login(app, PHONES.patient);
    const therapist = await login(app, PHONES.therapist);
    const booked = await http()
      .post('/api/appointments')
      .set(patient.auth)
      .send({ therapistId: therapist.userId, scheduledAt: at(2, 9), conditionAr: 'ألم', conditionEn: 'Pain' })
      .expect(201);
    const detail = await http().get(`/api/therapists/${therapist.userId}`).expect(200);
    for (const shown of [booked.body.therapist, detail.body]) {
      for (const field of ['licenseNumber', 'bankName', 'bankAccountLast4', 'commissionPctOverride', 'reviewNote', 'suspendReason']) {
        expect(shown).not.toHaveProperty(field);
      }
    }
  });

  it('sends security headers and hides the framework', async () => {
    const res = await http().get('/api/health').expect(200);
    expect(res.headers).toMatchObject({ 'x-frame-options': 'DENY', 'x-content-type-options': 'nosniff' });
    expect(res.headers).not.toHaveProperty('x-powered-by');
  });

  // Last: it uses up this address's allowance.
  it('limits how many numbers one address can request codes for', async () => {
    const codes: number[] = [];
    for (let i = 0; i < 31; i++) {
      codes.push((await http().post('/api/auth/otp/request').send({ phone: `07800${10000 + i}` })).status);
    }
    expect(codes[0]).toBe(201);
    expect(codes[30]).toBe(429);
  });
});
