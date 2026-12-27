import { INestApplication } from '@nestjs/common';
import { PrismaClient } from '@prisma/client';
import request from 'supertest';
import { at, assertTestDatabase, createApp, login, PHONES, resetBookings } from './helpers';

type Auth = { Authorization: string };

describe('Booking lifecycle (e2e)', () => {
  let app: INestApplication;
  const prisma = new PrismaClient();
  let patient: { auth: Auth; userId: string };
  let therapist: { auth: Auth; userId: string };
  let admin: { auth: Auth; userId: string };
  let planId: string;
  const http = () => request(app.getHttpServer());

  const book = (scheduledAt: string, extra: Record<string, unknown> = {}) =>
    http()
      .post('/api/appointments')
      .set(patient.auth)
      .send({ therapistId: therapist.userId, scheduledAt, conditionAr: 'ألم', conditionEn: 'Pain', ...extra });

  beforeAll(async () => {
    assertTestDatabase();
    await resetBookings(prisma);
    // These tests book up to a few weeks out; the window test sets its own.
    await prisma.platformSetting.create({ data: { key: 'booking_window_days', value: '30' } });
    app = await createApp();
    patient = await login(app, PHONES.patient, 'PATIENT');
    therapist = await login(app, PHONES.therapist, 'THERAPIST');
    admin = await login(app, PHONES.admin);
    const library = (await http().get('/api/exercises?kind=HOME_PLAN').set(therapist.auth).expect(200)).body;
    planId = library[0].id;
    // The library is grouped by body area for the picker.
    expect(new Set(library.map((e: { category: string }) => e.category))).toEqual(new Set(['KNEE', 'BACK', 'SHOULDER', 'NECK', 'BALANCE', 'GENERAL']));
  });

  /** Accepts, arrives, starts and closes [id] as the therapist. */
  const completeVisit = async (id: string, homePlanSelected: string[] = [planId]) => {
    for (const step of ['accept', 'arrived', 'start-session']) {
      await http().patch(`/api/appointments/${id}/${step}`).set(therapist.auth).expect(200);
    }
    return http()
      .patch(`/api/appointments/${id}/wrap-up`)
      .set(therapist.auth)
      .send({ homePlanSelected, paymentCollection: 'CASH' });
  };
  const setSetting = (patch: Record<string, string>) =>
    http().patch('/api/admin/settings').set(admin.auth).send(patch).expect(200);

  afterAll(async () => {
    await app.close();
    await prisma.$disconnect();
  });

  it('runs a home visit from request to review, recording the commission owed', async () => {
    const address = await http()
      .post('/api/patients/addresses')
      .set(patient.auth)
      .send({ titleAr: 'البيت', titleEn: 'Home', detailAr: 'خلدا', detailEn: 'Khalda', lat: 31.99, lng: 35.86 })
      .expect(201);

    const created = await book(at(2, 9), { addressId: address.body.id }).expect(201);
    const id = created.body.id;
    expect(created.body).toMatchObject({ status: 'PENDING', durationMinutes: 60, transportFee: 3 });

    // It shows as a pending request on the therapist's today list.
    const start = new Date(at(2, 0)).toISOString();
    const end = new Date(at(3, 0)).toISOString();
    const today = await http().get(`/api/appointments/therapist/today?from=${start}&to=${end}`).set(therapist.auth).expect(200);
    expect(today.body.find((a: { id: string }) => a.id === id)).toMatchObject({ status: 'PENDING', address: { titleEn: 'Home' } });

    await http().patch(`/api/appointments/${id}/accept`).set(therapist.auth).expect(200);
    await http().patch(`/api/appointments/${id}/en-route`).set(therapist.auth).expect(200);
    await http().post(`/api/appointments/${id}/location`).set(therapist.auth).send({ lat: 31.98, lng: 35.87 }).expect(201);

    const tracked = await http().get(`/api/appointments/${id}`).set(patient.auth).expect(200);
    expect(tracked.body).toMatchObject({ status: 'EN_ROUTE', therapistLat: 31.98, therapistLng: 35.87 });

    const arrived = await http().patch(`/api/appointments/${id}/arrived`).set(therapist.auth).expect(200);
    expect(arrived.body.therapistLat).toBeNull(); // live position dropped on arrival

    await http().patch(`/api/appointments/${id}/start-session`).set(therapist.auth).expect(200);
    const [protocol] = (await http().get('/api/exercises?kind=PROTOCOL').set(therapist.auth).expect(200)).body;
    await http()
      .patch(`/api/appointments/${id}/session`)
      .set(therapist.auth)
      .send({ exerciseChecks: [{ exerciseId: protocol.id, done: true }], painScore: 4, elapsedSeconds: 1800 })
      .expect(200);
    const done = await http()
      .patch(`/api/appointments/${id}/wrap-up`)
      .set(therapist.auth)
      .send({
        homePlanSelected: [planId],
        homePlanDoses: [{ exerciseId: planId, sets: 4, reps: 12, holdSeconds: 20, timesPerDay: 2 }],
        paymentCollection: 'CASH',
      })
      .expect(200);
    expect(done.body.status).toBe('DONE');
    // The therapist's dose is kept with the plan (a hold time replaces reps).
    expect(done.body.homePlanItems).toEqual([
      expect.objectContaining({ exerciseId: planId, sets: 4, reps: null, holdSeconds: 20, timesPerDay: 2 }),
    ]);

    // Cash went to the therapist, who now owes Khutwa the commission.
    const fee = created.body.fee as number;
    const earnings = await http().get('/api/earnings').set(therapist.auth).expect(200);
    expect(earnings.body.find((c: { appointment: { id: string } }) => c.appointment.id === id)).toMatchObject({
      status: 'PENDING',
      pct: 22,
      amount: Math.round((fee * 22) / 100),
      appointment: { fee, transportFee: 3, patient: { name: expect.any(String) } },
    });
    const summary = await http().get('/api/earnings/summary').set(therapist.auth).expect(200);
    expect(summary.body).toMatchObject({
      sessionsThisMonth: 1,
      collectedThisMonth: fee + 3,
      commissionThisMonth: Math.round((fee * 22) / 100),
      netThisMonth: fee + 3 - Math.round((fee * 22) / 100),
    });
    // A past month has none of it, but the owed balance is still current.
    const past = await http().get('/api/earnings/summary?month=2020-01').set(therapist.auth).expect(200);
    expect(past.body).toMatchObject({ month: '2020-01', sessionsThisMonth: 0, owedToPlatform: summary.body.owedToPlatform });
    expect((await http().get('/api/earnings?month=2020-01').set(therapist.auth).expect(200)).body).toHaveLength(0);
    expect((await http().get(`/api/earnings?month=${summary.body.month}`).set(therapist.auth).expect(200)).body).toHaveLength(1);
    await http().get('/api/earnings/summary?month=soon').set(therapist.auth).expect(400);

    await http().post(`/api/appointments/${id}/review`).set(patient.auth).send({ stars: 5, textAr: 'ممتاز', textEn: 'Great' }).expect(201);
    await http().post(`/api/appointments/${id}/review`).set(patient.auth).send({ stars: 5, textAr: 'x', textEn: 'x' }).expect(400);

    const titles = (await http().get('/api/notifications').set(patient.auth).expect(200)).body.map((n: { titleEn: string }) => n.titleEn);
    expect(titles).toEqual(expect.arrayContaining(['Booking confirmed', 'Your therapist is on the way', 'Your therapist has arrived']));
  });

  it('only takes cash for now', async () => {
    const res = await book(at(2, 15), { paymentMethod: 'CARD' }).expect(400);
    expect(JSON.stringify(res.body.message)).toContain('Only cash');
    const { body } = await book(at(2, 15), { paymentMethod: 'CASH' }).expect(201);
    await http().patch(`/api/appointments/${body.id}/accept`).set(therapist.auth).expect(200);
    await http().patch(`/api/appointments/${body.id}/arrived`).set(therapist.auth).expect(200);
    await http().patch(`/api/appointments/${body.id}/start-session`).set(therapist.auth).expect(200);
    await http()
      .patch(`/api/appointments/${body.id}/wrap-up`)
      .set(therapist.auth)
      .send({ homePlanSelected: [planId], paymentCollection: 'APP' })
      .expect(400);
    await http()
      .patch(`/api/appointments/${body.id}/wrap-up`)
      .set(therapist.auth)
      .send({ homePlanSelected: [planId], paymentCollection: 'CASH' })
      .expect(200);
  });

  it('requires a home plan to close a visit while the setting is on', async () => {
    const { body } = await book(at(11, 9)).expect(201);
    const res = await completeVisit(body.id, []);
    expect(res.status).toBe(400);
    await setSetting({ require_home_plan: 'false' });
    await http()
      .patch(`/api/appointments/${body.id}/wrap-up`)
      .set(therapist.auth)
      .send({ homePlanSelected: [], paymentCollection: 'CASH' })
      .expect(200);
    await setSetting({ require_home_plan: 'true' });
  });

  it('charges a late-cancellation fee and collects it on the next visit', async () => {
    await setSetting({ late_cancel_fee_jod: '7' });
    // Confirmed and starting within 3 hours -> late.
    const soon = new Date(Date.now() + 2 * 60 * 60 * 1000);
    soon.setUTCMinutes(0, 0, 0);
    const late = await book(soon.toISOString()).expect(201);
    await http().patch(`/api/appointments/${late.body.id}/accept`).set(therapist.auth).expect(200);
    const cancelled = await http().patch(`/api/appointments/${late.body.id}/cancel`).set(patient.auth).expect(200);
    expect(cancelled.body.lateCancelFee).toBe(7);

    // Withdrawing an unanswered request is free.
    const free = await book(at(12, 7)).expect(201);
    expect((await http().patch(`/api/appointments/${free.body.id}/cancel`).set(patient.auth).expect(200)).body.lateCancelFee).toBe(0);

    expect((await http().get('/api/appointments/late-fees').set(patient.auth).expect(200)).body.amount).toBe(7);

    // The next booking carries it; if that one is declined it moves on again.
    const declined = await book(at(12, 9)).expect(201);
    expect(declined.body.carriedLateFees).toBe(7);
    const other = await book(at(12, 11)).expect(201);
    expect(other.body.carriedLateFees).toBe(0); // reserved on one booking only
    await http().patch(`/api/appointments/${declined.body.id}/decline`).set(therapist.auth).expect(200);
    await http().patch(`/api/appointments/${other.body.id}/cancel`).set(patient.auth).expect(200);

    const next = await book(at(12, 13)).expect(201);
    expect(next.body.carriedLateFees).toBe(7);
    expect((await completeVisit(next.body.id)).status).toBe(200);
    const row = (await http().get('/api/earnings').set(therapist.auth).expect(200)).body.find(
      (c: { appointment: { id: string } }) => c.appointment.id === next.body.id,
    );
    expect(row.lateFees).toBe(7);
    expect(row.amount).toBe(Math.round((next.body.fee * 22) / 100) + 7);
    expect((await http().get('/api/appointments/late-fees').set(patient.auth).expect(200)).body.amount).toBe(0);
    await setSetting({ late_cancel_fee_jod: '5' });
  });

  it('re-routes declined requests when auto-assign is on', async () => {
    const mine = await prisma.therapistProfile.findUniqueOrThrow({ where: { userId: therapist.userId } });
    const other = await prisma.therapistProfile.findFirstOrThrow({
      where: { userId: { not: therapist.userId }, verificationStage: 'APPROVED' },
    });
    const saved = { category: other.category, categories: other.categories, price: other.price };
    await prisma.therapistProfile.update({ where: { userId: other.userId }, data: { category: mine.category, categories: [mine.category], price: mine.price } });
    try {
      // Off: a decline just ends the request.
      const first = await book(at(13, 9)).expect(201);
      await http().patch(`/api/appointments/${first.body.id}/decline`).set(therapist.auth).expect(200);
      expect(await prisma.appointment.count({ where: { reassignedFromId: first.body.id } })).toBe(0);

      await setSetting({ auto_assign_requests: 'true' });
      const second = await book(at(13, 11)).expect(201);
      await http().patch(`/api/appointments/${second.body.id}/decline`).set(therapist.auth).expect(200);
      const moved = await prisma.appointment.findFirstOrThrow({ where: { reassignedFromId: second.body.id } });
      expect(moved).toMatchObject({ therapistId: other.userId, status: 'PENDING', scheduledAt: new Date(second.body.scheduledAt) });
      const titles = (await http().get('/api/notifications').set(patient.auth).expect(200)).body.map((n: { titleEn: string }) => n.titleEn);
      expect(titles).toContain('We passed your request to another therapist');
    } finally {
      await setSetting({ auto_assign_requests: 'false' });
      await prisma.therapistProfile.update({ where: { userId: other.userId }, data: saved });
    }
  });

  it('hides therapists in switched-off service zones', async () => {
    const own = await prisma.therapistProfile.findUniqueOrThrow({ where: { userId: therapist.userId } });
    const zone = await prisma.serviceZone.upsert({
      where: { nameAr: own.areaAr },
      create: { nameAr: own.areaAr, nameEn: own.areaEn },
      update: {},
    });
    await http().patch(`/api/admin/zones/${zone.id}`).set(admin.auth).send({ active: false }).expect(200);
    try {
      const list = await http().get('/api/therapists').expect(200);
      expect(list.body.map((t: { userId: string }) => t.userId)).not.toContain(therapist.userId);
      await http().get(`/api/therapists/${therapist.userId}`).expect(404);
      await book(at(14, 9)).expect(400);
    } finally {
      await http().patch(`/api/admin/zones/${zone.id}`).set(admin.auth).send({ active: true }).expect(200);
    }
    await book(at(14, 9)).expect(201);
    await http().post('/api/admin/zones').set(admin.auth).send({ nameAr: own.areaAr, nameEn: 'dup' }).expect(409);
  });

  it('lets a therapist upload verification documents that only admins can open', async () => {
    const applicant = await login(app, PHONES.unapprovedTherapist, 'THERAPIST');
    await prisma.therapistProfile.update({ where: { userId: applicant.userId }, data: { verificationStage: 'DOCS_MISSING' } });
    const pdf = Buffer.from('%PDF-1.4\n%licence\n');

    const doc = await http()
      .post('/api/therapists/me/documents')
      .set(applicant.auth)
      .field('kind', 'LICENSE')
      .attach('file', pdf, { filename: 'رخصة.pdf', contentType: 'application/pdf' })
      .expect(201);
    expect(doc.body).toMatchObject({ kind: 'LICENSE', name: 'رخصة.pdf', sizeBytes: pdf.length });
    expect(doc.body).not.toHaveProperty('data');
    await http().post('/api/therapists/me/documents').set(applicant.auth).field('kind', 'PASSPORT')
      .attach('file', pdf, { filename: 'x.pdf', contentType: 'application/pdf' }).expect(400);
    await http().post('/api/therapists/me/documents').set(patient.auth).field('kind', 'ID')
      .attach('file', pdf, { filename: 'x.pdf', contentType: 'application/pdf' }).expect(403);

    // Uploading alone doesn't resend the application; the therapist does that.
    const queue = await http().get('/api/admin/verification-queue').set(admin.auth).expect(200);
    const app1 = queue.body.find((a: { userId: string }) => a.userId === applicant.userId);
    expect(app1.verificationStage).toBe('DOCS_MISSING');
    expect(app1.documents).toEqual([expect.objectContaining({ id: doc.body.id, kind: 'LICENSE' })]);

    const link = await http().post(`/api/admin/documents/${doc.body.id}/link`).set(admin.auth).expect(201);
    const file = await http().get(link.body.url).expect(200);
    expect(Buffer.compare(file.body as Buffer, pdf)).toBe(0);
    await http().post(`/api/admin/documents/${doc.body.id}/link`).set(applicant.auth).expect(403);
    await http().post(`/api/therapists/me/documents/${doc.body.id}/link`).set(therapist.auth).expect(404);
    await http().post(`/api/therapists/me/documents/${doc.body.id}/link`).set(applicant.auth).expect(201);

    expect((await http().get('/api/therapists/me/documents').set(applicant.auth).expect(200)).body).toHaveLength(1);
    await http().delete(`/api/therapists/me/documents/${doc.body.id}`).set(therapist.auth).expect(404);
    await http().delete(`/api/therapists/me/documents/${doc.body.id}`).set(applicant.auth).expect(200);
    await prisma.therapistProfile.update({ where: { userId: applicant.userId }, data: { verificationStage: 'NEW' } });
  });

  it('lets admins set how far ahead patients can book', async () => {
    await setSetting({ booking_window_days: '7' });
    expect((await http().get('/api/config').expect(200)).body.bookingDays).toBe(7);
    // The support line defaults to Khutwa's number, as digits for wa.me.
    expect((await http().get('/api/config').expect(200)).body.supportWhatsapp).toBe('962770600234');
    await book(at(12, 9)).expect(400);

    await setSetting({ booking_window_days: '14' });
    expect((await http().get('/api/config').expect(200)).body.bookingDays).toBe(14);
    const far = await book(at(12, 9)).expect(201);
    await http().patch(`/api/appointments/${far.body.id}/reschedule`).set(patient.auth).send({ scheduledAt: at(20, 9) }).expect(400);

    await setSetting({ booking_window_days: '30' });
    await http().patch(`/api/appointments/${far.body.id}/cancel`).set(patient.auth).send({}).expect(200);
  });

  it('lets admins set when commission falls due, and flags what is overdue', async () => {
    const { body } = await book(at(11, 9)).expect(201);
    expect((await completeVisit(body.id)).status).toBe(200);
    const commission = await prisma.commission.findUniqueOrThrow({ where: { appointmentId: body.id } });

    await setSetting({ commission_due_days: '5' });
    let finance = (await http().get('/api/admin/finance').set(admin.auth).expect(200)).body;
    expect(finance.dueDays).toBe(5);
    let row = finance.therapists.find((t: { therapistId: string }) => t.therapistId === therapist.userId);
    expect(row.overdue).toBe(0);

    // Ten days later it is past a 5-day deadline.
    await prisma.commission.update({ where: { id: commission.id }, data: { createdAt: new Date(Date.now() - 10 * 86400000) } });
    finance = (await http().get('/api/admin/finance').set(admin.auth).expect(200)).body;
    row = finance.therapists.find((t: { therapistId: string }) => t.therapistId === therapist.userId);
    expect(row.overdue).toBeGreaterThanOrEqual(commission.amount);
    expect(finance.totals.overdueAmount).toBeGreaterThanOrEqual(commission.amount);
    const summary = (await http().get('/api/earnings/summary').set(therapist.auth).expect(200)).body;
    expect(summary).toMatchObject({ dueDays: 5 });
    expect(summary.overdueAmount).toBeGreaterThanOrEqual(commission.amount);
    expect(new Date(summary.nextDueAt).getTime()).toBeLessThan(Date.now());

    // A longer deadline makes it current again.
    await setSetting({ commission_due_days: '30' });
    row = (await http().get('/api/admin/finance').set(admin.auth).expect(200)).body.therapists.find(
      (t: { therapistId: string }) => t.therapistId === therapist.userId,
    );
    expect(row.overdue).toBe(0);
    await http().post(`/api/admin/commissions/entry/${commission.id}/settle`).set(admin.auth).expect(201);
    await setSetting({ commission_due_days: '14' });
  });

  it('manages the dashboard team and revokes access at once', async () => {
    const phone = '+962791112233';
    await prisma.user.deleteMany({ where: { phone } });
    const added = await http()
      .post('/api/admin/team')
      .set(admin.auth)
      .send({ name: 'موظف العمليات', nameEn: 'Ops Person', phone: '0791112233' })
      .expect(201);
    expect(added.body.nameEn).toBe('Ops Person');
    await http().post('/api/admin/team').set(admin.auth).send({ name: 'Patient', phone: PHONES.patient }).expect(409);

    const member = await login(app, phone);
    await http().get('/api/admin/team').set(member.auth).expect(200);
    await http().delete(`/api/admin/team/${admin.userId}`).set(admin.auth).expect(400); // not yourself

    await http().delete(`/api/admin/team/${member.userId}`).set(admin.auth).expect(200);
    // Their still-unexpired token no longer opens admin routes.
    await http().get('/api/admin/team').set(member.auth).expect(403);
    await prisma.refreshToken.deleteMany({ where: { userId: member.userId } });
    await prisma.user.delete({ where: { id: member.userId } });
  });

  it('reports each therapist\u2019s next free slot in the patient\u2019s time zone', async () => {
    const find = async () =>
      (await http().get('/api/therapists?utcOffset=180').expect(200)).body.find(
        (t: { userId: string }) => t.userId === therapist.userId,
      ).nextAvailable as string;
    const config = (await http().get('/api/config').expect(200)).body;
    const first = await find();
    // It lands on the slot grid, in Amman time (UTC+3).
    const local = new Date(new Date(first).getTime() + 180 * 60_000);
    const hm = `${String(local.getUTCHours()).padStart(2, '0')}:${String(local.getUTCMinutes()).padStart(2, '0')}`;
    expect(config.slotTimes).toContain(hm);
    expect(new Date(first).getTime()).toBeGreaterThan(Date.now());

    // Booking it moves "next available" on.
    await book(first).expect(201);
    expect(new Date(await find()).getTime()).toBeGreaterThan(new Date(first).getTime());

    // Without an offset the field isn't computed.
    const plain = (await http().get('/api/therapists').expect(200)).body[0];
    expect(plain).not.toHaveProperty('nextAvailable');
  });

  it('lets the patient attach files the therapist can open via signed links', async () => {
    const { body } = await book(at(15, 9)).expect(201);
    const png = Buffer.from('89504e470d0a1a0a0000000d49484452000000010000000108060000001f15c4890000000d4944415478da63f8ffff3f0005fe02fe0dc7b2d40000000049454e44ae426082', 'hex');

    const uploaded = await http()
      .post(`/api/appointments/${body.id}/files`)
      .set(patient.auth)
      .field('title', 'X-ray')
      .attach('file', png, { filename: 'xray.png', contentType: 'image/png' })
      .expect(201);
    expect(uploaded.body).toMatchObject({ titleEn: 'X-ray', kind: 'IMAGE', sizeBytes: png.length });
    expect(uploaded.body).not.toHaveProperty('data');

    // Wrong type, too big, and the therapist can't upload before accepting.
    await http().post(`/api/appointments/${body.id}/files`).set(patient.auth)
      .attach('file', Buffer.from('<svg/>'), { filename: 'x.svg', contentType: 'image/svg+xml' }).expect(400);
    await http().post(`/api/appointments/${body.id}/files`).set(patient.auth)
      .attach('file', Buffer.alloc(5 * 1024 * 1024 + 10), { filename: 'big.pdf', contentType: 'application/pdf' }).expect(413);
    await http().post(`/api/appointments/${body.id}/files`).set(therapist.auth)
      .attach('file', png, { filename: 'a.png', contentType: 'image/png' }).expect(403);

    // The therapist sees it on the appointment and opens it through a link.
    const appt = await http().get(`/api/appointments/${body.id}`).set(therapist.auth).expect(200);
    expect(appt.body.files).toHaveLength(1);
    expect(appt.body.files[0]).not.toHaveProperty('data');
    const link = await http().post(`/api/appointments/${body.id}/files/${uploaded.body.id}/link`).set(therapist.auth).expect(201);
    const file = await http().get(link.body.url).expect(200);
    expect(file.headers['content-type']).toBe('image/png');
    expect(Buffer.compare(file.body as Buffer, png)).toBe(0);

    // A bad token is refused, and a file link can't be used as a login.
    await http().get(`/api/appointments/${body.id}/files/${uploaded.body.id}?token=nope`).expect(403);
    const token = decodeURIComponent(link.body.url.split('token=')[1]);
    await http().get('/api/notifications').set({ Authorization: `Bearer ${token}` }).expect(401);

    await http().delete(`/api/appointments/${body.id}/files/${uploaded.body.id}`).set(therapist.auth).expect(404);
    await http().delete(`/api/appointments/${body.id}/files/${uploaded.body.id}`).set(patient.auth).expect(200);

    // Once accepted, the therapist can attach a report the patient can open.
    await http().patch(`/api/appointments/${body.id}/accept`).set(therapist.auth).expect(200);
    const report = await http()
      .post(`/api/appointments/${body.id}/files`)
      .set(therapist.auth)
      .attach('file', Buffer.from('%PDF-1.4\n'), { filename: 'report.pdf', contentType: 'application/pdf' })
      .expect(201);
    expect(report.body).toMatchObject({ kind: 'PDF', uploadedById: therapist.userId });
    await http().post(`/api/appointments/${body.id}/files/${report.body.id}/link`).set(patient.auth).expect(201);
    await http().delete(`/api/appointments/${body.id}/files/${report.body.id}`).set(patient.auth).expect(404);
    await http().delete(`/api/appointments/${body.id}/files/${report.body.id}`).set(therapist.auth).expect(200);
  });

  it('never double-books a slot, even under concurrent requests', async () => {
    const slot = at(3, 10);
    const results = await Promise.all(Array.from({ length: 5 }, () => book(slot)));
    expect(results.filter((r) => r.status === 201)).toHaveLength(1);
    expect(results.filter((r) => r.status === 409)).toHaveLength(4);

    // Overlapping (not identical) times are refused too.
    await book(at(3, 10, 30)).expect(409);
    await book(at(3, 11)).expect(201);
  });

  it('rejects past times and other patients’ addresses', async () => {
    await book(at(-1, 10)).expect(400);
    await book(at(4, 10), { addressId: 'not-mine' }).expect(404);
  });

  it('respects blocked time and lets either side reschedule', async () => {
    const block = await http()
      .post('/api/therapists/me/blocks')
      .set(therapist.auth)
      .send({ start: at(5, 8), end: at(5, 12) })
      .expect(201);
    await book(at(5, 9)).expect(409);

    const busy = await http().get(`/api/therapists/${therapist.userId}/busy?from=${at(5, 0)}&to=${at(6, 0)}`).expect(200);
    expect(busy.body).toHaveLength(1);

    const created = await book(at(5, 13)).expect(201);
    const id = created.body.id;
    // Blocking over an existing booking is refused.
    await http().post('/api/therapists/me/blocks').set(therapist.auth).send({ start: at(5, 12), end: at(5, 15) }).expect(409);

    // Patient can't move into the block; can move elsewhere.
    await http().patch(`/api/appointments/${id}/reschedule`).set(patient.auth).send({ scheduledAt: at(5, 9) }).expect(409);
    await http().patch(`/api/appointments/${id}/accept`).set(therapist.auth).expect(200);
    const moved = await http().patch(`/api/appointments/${id}/reschedule`).set(patient.auth).send({ scheduledAt: at(5, 15) }).expect(200);
    expect(moved.body.status).toBe('PENDING'); // needs the therapist again

    const byTherapist = await http().patch(`/api/appointments/${id}/reschedule`).set(therapist.auth).send({ scheduledAt: at(5, 16) }).expect(200);
    expect(byTherapist.body.status).toBe('CONFIRMED');

    await http().delete(`/api/therapists/me/blocks/${block.body.id}`).set(therapist.auth).expect(200);
    await book(at(5, 9)).expect(201);
  });

  it('lets the patient cancel before the visit starts', async () => {
    const { body } = await book(at(6, 9)).expect(201);
    await http().patch(`/api/appointments/${body.id}/cancel`).set(therapist.auth).expect(403);
    await http().patch(`/api/appointments/${body.id}/cancel`).set(patient.auth).expect(200);
    await http().patch(`/api/appointments/${body.id}/cancel`).set(patient.auth).expect(400);
  });

  it('expires requests the therapist never answered', async () => {
    const { body } = await book(at(7, 9)).expect(201);
    await prisma.appointment.update({ where: { id: body.id }, data: { requestExpiresAt: new Date(Date.now() - 60_000) } });

    await http().patch(`/api/appointments/${body.id}/accept`).set(therapist.auth).expect(400);
    await http().get('/api/appointments/mine').set(patient.auth).expect(200); // runs the sweep
    const after = await http().get(`/api/appointments/${body.id}`).set(patient.auth).expect(200);
    expect(after.body.status).toBe('DECLINED');
  });

  it('auto-accepts when the therapist opted in', async () => {
    await http().patch('/api/therapists/me').set(therapist.auth).send({ autoAcceptRequests: true }).expect(200);
    const { body } = await book(at(8, 9)).expect(201);
    expect(body.status).toBe('CONFIRMED');
    expect(body.requestExpiresAt).toBeNull();
    await http().patch('/api/therapists/me').set(therapist.auth).send({ autoAcceptRequests: false }).expect(200);
  });

  it('keeps therapists’ private data off public endpoints', async () => {
    const list = await http().get('/api/therapists').expect(200);
    expect(list.body.length).toBeGreaterThan(0);
    for (const t of list.body) {
      expect(t.verificationStage).toBe('APPROVED');
      expect(t.user.phone).toBeUndefined();
      expect(t).not.toHaveProperty('bankAccountLast4');
      expect(t).not.toHaveProperty('licenseNumber');
    }
    const own = await http().get('/api/therapists/me').set(therapist.auth).expect(200);
    expect(own.body.user.phone).toBe(PHONES.therapist);

    const unapproved = await prisma.user.findUniqueOrThrow({ where: { phone: PHONES.unapprovedTherapist } });
    await http().get(`/api/therapists/${unapproved.id}`).expect(404);
    await http()
      .post('/api/appointments')
      .set(patient.auth)
      .send({ therapistId: unapproved.id, scheduledAt: at(9, 9), conditionAr: 'x', conditionEn: 'x' })
      .expect(404);
  });

  it('uses the commission rate in effect when the booking was made', async () => {
    const before = await book(at(10, 9)).expect(201);
    expect(before.body.commissionPct).toBe(22);

    await http().patch('/api/admin/settings').set(admin.auth).send({ commission_home_pct: '10' }).expect(200);
    const after = await book(at(10, 11)).expect(201);
    expect(after.body.commissionPct).toBe(10);
    const online = await book(at(10, 13), { mode: 'ONLINE' }).expect(201);
    expect(online.body.commissionPct).toBe(15);

    // Closing the older booking still charges its original 22%.
    for (const step of ['accept', 'arrived', 'start-session']) {
      await http().patch(`/api/appointments/${before.body.id}/${step}`).set(therapist.auth).expect(200);
    }
    await http()
      .patch(`/api/appointments/${before.body.id}/wrap-up`)
      .set(therapist.auth)
      .send({ homePlanSelected: [planId], paymentCollection: 'CASH' })
      .expect(200);
    const row = (await http().get('/api/earnings').set(therapist.auth).expect(200)).body.find(
      (c: { appointment: { id: string } }) => c.appointment.id === before.body.id,
    );
    expect(row.pct).toBe(22);

    await http().patch('/api/admin/settings').set(admin.auth).send({ commission_home_pct: '22' }).expect(200);
  });

  it('reports admin insights and records commission received', async () => {
    await http().get('/api/admin/insights').set(patient.auth).expect(403);
    const insights = await http().get('/api/admin/insights?range=month').set(admin.auth).expect(200);
    const gmv = insights.body.kpis.find((k: { key: string }) => k.key === 'gmv');
    expect(gmv.value).toBeGreaterThan(0);
    // One bar per day for the month.
    expect(insights.body.chart).toHaveLength(30);
    expect(insights.body.quality.reviewCount).toBeGreaterThanOrEqual(1);
    const done = insights.body.kpis.find((k: { key: string }) => k.key === 'done');
    expect(done.value).toBeGreaterThan(0);
    const commission = insights.body.kpis.find((k: { key: string }) => k.key === 'commission');
    expect(commission.value).toBe(insights.body.takeRate.revenue);

    expect(insights.body.takeRate.revenue).toBeGreaterThan(0);

    const finance = await http().get('/api/admin/finance').set(admin.auth).expect(200);
    const owedBefore = finance.body.therapists.find((t: { therapistId: string }) => t.therapistId === therapist.userId);
    expect(owedBefore.owed).toBeGreaterThan(0);
    expect(owedBefore.oldestOwedAt).toBeTruthy();

    // Month view: the ledger and period figures cover that month only.
    const now = new Date(Date.now() + 3 * 3600_000); // Amman
    const month = `${now.getUTCFullYear()}-${String(now.getUTCMonth() + 1).padStart(2, '0')}`;
    const monthly = await http().get(`/api/admin/finance?month=${month}`).set(admin.auth).expect(200);
    expect(monthly.body.period.sessions).toBeGreaterThan(0);
    expect(monthly.body.period.commission).toBeGreaterThan(0);
    expect(monthly.body.period.collected).toBeGreaterThan(monthly.body.period.commission);
    const empty = await http().get('/api/admin/finance?month=2020-01').set(admin.auth).expect(200);
    expect(empty.body.recent).toHaveLength(0);
    expect(empty.body.period.sessions).toBe(0);
    await http().get('/api/admin/finance?month=2026-13').set(admin.auth).expect(400);

    // A single session can be marked received on its own.
    const one = finance.body.recent.find((c: { status: string; therapist: { userId: string } }) => c.status === 'PENDING' && c.therapist.userId === therapist.userId);
    await http().post(`/api/admin/commissions/entry/${one.id}/settle`).set(therapist.auth).expect(403);
    const single = await http().post(`/api/admin/commissions/entry/${one.id}/settle`).set(admin.auth).expect(201);
    expect(single.body.status).toBe('SETTLED');
    const afterOne = (await http().get('/api/admin/finance').set(admin.auth).expect(200)).body.therapists.find(
      (t: { therapistId: string }) => t.therapistId === therapist.userId,
    );
    expect(afterOne.owed).toBe(owedBefore.owed - one.amount);

    await http().post(`/api/admin/commissions/${therapist.userId}/settle`).set(therapist.auth).expect(403);
    const settled = await http().post(`/api/admin/commissions/${therapist.userId}/settle`).set(admin.auth).expect(201);
    expect(settled.body.settledAmount).toBe(afterOne.owed);
    const again = await http().post(`/api/admin/commissions/${therapist.userId}/settle`).set(admin.auth).expect(201);
    expect(again.body.settledCount).toBe(0);

    const summary = await http().get('/api/earnings/summary').set(therapist.auth).expect(200);
    expect(summary.body.owedToPlatform).toBe(0);
    const note = (await http().get('/api/notifications').set(therapist.auth).expect(200)).body[0];
    expect(note.titleEn).toBe('Commission received');
  });
});
