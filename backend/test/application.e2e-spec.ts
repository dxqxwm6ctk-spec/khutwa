import { INestApplication } from '@nestjs/common';
import { PrismaClient } from '@prisma/client';
import request from 'supertest';
import { assertTestDatabase, createApp, login, PHONES, resetBookings } from './helpers';

/** A new therapist signs up, applies, and waits for an admin's decision. */
describe('Therapist application (e2e)', () => {
  let app: INestApplication;
  const prisma = new PrismaClient();
  const http = () => request(app.getHttpServer());
  const phone = '+962790000077';

  const removeApplicant = async () => {
    const user = await prisma.user.findUnique({ where: { phone } });
    if (!user) return;
    await prisma.notification.deleteMany({ where: { userId: user.id } });
    await prisma.refreshToken.deleteMany({ where: { userId: user.id } });
    await prisma.therapistProfile.deleteMany({ where: { userId: user.id } });
    await prisma.user.delete({ where: { id: user.id } });
  };

  beforeAll(async () => {
    assertTestDatabase();
    await resetBookings(prisma);
    await removeApplicant();
    app = await createApp();
  });

  afterAll(async () => {
    await removeApplicant();
    await app.close();
    await prisma.$disconnect();
  });

  it('keeps a new therapist out of search until an admin approves them', async () => {
    const admin = await login(app, PHONES.admin);
    const applicant = await login(app, phone, 'THERAPIST');
    const zone = (await http().get('/api/admin/zones').set(admin.auth).expect(200)).body.find((z: { active: boolean }) => z.active);

    // A fresh sign-up has an empty application and isn't in the admin queue yet.
    let status = (await http().get('/api/therapists/me/application').set(applicant.auth).expect(200)).body;
    expect(status).toMatchObject({ stage: 'NEW', editable: true, profileComplete: false, submittedAt: null });
    expect(status.missingDocuments).toEqual(['LICENSE', 'ID', 'DEGREE', 'CLEARANCE']);
    expect(status.zones.length).toBeGreaterThan(0);
    const queued = async () =>
      (await http().get('/api/admin/verification-queue').set(admin.auth).expect(200)).body.find((a: { userId: string }) => a.userId === applicant.userId);
    expect(await queued()).toBeUndefined();
    await http().post('/api/therapists/me/application/submit').set(applicant.auth).expect(400);

    const details = {
      name: 'د. ليان حداد',
      gender: 'FEMALE',
      category: 'sports',
      specialtyAr: 'إصابات رياضية',
      bioAr: 'أخصائية علاج طبيعي بخبرة في إصابات الركبة والكتف لدى الرياضيين.',
      experienceYears: 4,
      price: 25,
      area: zone.nameAr,
      licenseNumber: 'JPT-7788',
      licenseValidUntil: new Date(Date.now() + 200 * 86400000).toISOString(),
    };
    await http().put('/api/therapists/me/application').set(applicant.auth).send({ ...details, area: 'نيويورك' }).expect(400);
    await http()
      .put('/api/therapists/me/application')
      .set(applicant.auth)
      .send({ ...details, licenseValidUntil: new Date(Date.now() - 86400000).toISOString() })
      .expect(400);
    status = (await http().put('/api/therapists/me/application').set(applicant.auth).send(details).expect(200)).body;
    expect(status.profileComplete).toBe(true);

    // Still needs its papers.
    await http().post('/api/therapists/me/application/submit').set(applicant.auth).expect(400);
    const pdf = Buffer.from('%PDF-1.4\n');
    for (const kind of ['LICENSE', 'ID', 'DEGREE', 'CLEARANCE']) {
      await http()
        .post('/api/therapists/me/documents')
        .set(applicant.auth)
        .field('kind', kind)
        .attach('file', pdf, { filename: `${kind}.pdf`, contentType: 'application/pdf' })
        .expect(201);
    }
    status = (await http().post('/api/therapists/me/application/submit').set(applicant.auth).expect(201)).body;
    expect(status).toMatchObject({ stage: 'NEW', editable: false });
    expect(status.submittedAt).not.toBeNull();
    // Locked while under review; admins hear about it.
    await http().put('/api/therapists/me/application').set(applicant.auth).send(details).expect(409);
    expect(await prisma.notification.count({ where: { userId: admin.userId, titleEn: 'New therapist application' } })).toBe(1);
    expect(await queued()).toMatchObject({ verificationStage: 'NEW', specialtyAr: 'إصابات رياضية', areaAr: zone.nameAr });

    const listed = async () => (await http().get('/api/therapists').expect(200)).body.some((t: { userId: string }) => t.userId === applicant.userId);
    expect(await listed()).toBe(false);

    // Asking for documents needs a reason, which the therapist sees.
    const decide = (stage: string, note?: string) =>
      http().patch(`/api/admin/verification-queue/${applicant.userId}`).set(admin.auth).send({ stage, note });
    await decide('DOCS_MISSING').expect(400);
    await decide('DOCS_MISSING', 'صورة الرخصة غير واضحة').expect(200);
    status = (await http().get('/api/therapists/me/application').set(applicant.auth).expect(200)).body;
    expect(status).toMatchObject({ stage: 'DOCS_MISSING', editable: true, reviewNote: 'صورة الرخصة غير واضحة' });
    const notes = (await http().get('/api/notifications').set(applicant.auth).expect(200)).body;
    expect(JSON.stringify(notes)).toContain('صورة الرخصة غير واضحة');

    // Sent again, then approved: now listed and bookable.
    status = (await http().post('/api/therapists/me/application/submit').set(applicant.auth).expect(201)).body;
    expect(status).toMatchObject({ stage: 'REVIEW', editable: false });
    expect(await prisma.notification.count({ where: { userId: admin.userId, titleEn: 'Application sent again' } })).toBe(1);
    await decide('APPROVED').expect(200);
    status = (await http().get('/api/therapists/me/application').set(applicant.auth).expect(200)).body;
    expect(status).toMatchObject({ stage: 'APPROVED', editable: false, reviewNote: null });
    expect(await queued()).toBeUndefined();
    expect(await listed()).toBe(true);
    await http().post('/api/therapists/me/application/submit').set(applicant.auth).expect(409);

    // Only admins decide.
    await http().patch(`/api/admin/verification-queue/${applicant.userId}`).set(applicant.auth).send({ stage: 'APPROVED' }).expect(403);
  });
});
