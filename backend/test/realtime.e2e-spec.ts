import { INestApplication } from '@nestjs/common';
import { PrismaClient } from '@prisma/client';
import { AddressInfo } from 'net';
import { io, Socket } from 'socket.io-client';
import request from 'supertest';
import { at, assertTestDatabase, createApp, login, PHONES, resetBookings } from './helpers';

describe('Realtime chat (e2e)', () => {
  let app: INestApplication;
  let url: string;
  const prisma = new PrismaClient();
  const sockets: Socket[] = [];

  beforeAll(async () => {
    assertTestDatabase();
    await resetBookings(prisma);
    app = await createApp();
    await app.listen(0);
    const { port } = app.getHttpServer().address() as AddressInfo;
    url = `http://127.0.0.1:${port}/realtime`;
  });

  afterAll(async () => {
    sockets.forEach((s) => s.disconnect());
    await app.close();
    await prisma.$disconnect();
  });

  function connect(token: string) {
    const s = io(url, { auth: { token }, transports: ['websocket'], forceNew: true });
    sockets.push(s);
    return s;
  }

  const bearer = (auth: { Authorization: string }) => auth.Authorization.replace('Bearer ', '');

  it('rejects a connection without a valid session token', async () => {
    const s = connect('not-a-token');
    const msg = await new Promise((resolve) => s.on('auth_error', resolve));
    expect(msg).toMatchObject({ message: expect.any(String) });
  });

  it('only opens chat between people who share a booking', async () => {
    const patient = await login(app, PHONES.patient, 'PATIENT');
    const therapist = await login(app, PHONES.therapist, 'THERAPIST');
    const server = app.getHttpServer();
    await request(server)
      .post(`/api/chat/thread/${patient.userId}/messages`)
      .set(therapist.auth)
      .send({ text: 'Hello' })
      .expect(403);

    await request(server)
      .post('/api/appointments')
      .set(patient.auth)
      .send({ therapistId: therapist.userId, scheduledAt: at(2, 9), conditionAr: 'ألم', conditionEn: 'Pain' })
      .expect(201);
    await request(server).get(`/api/chat/thread/${therapist.userId}`).set(patient.auth).expect(200);
  });

  it('pushes a new message to the other party and reports presence', async () => {
    const patient = await login(app, PHONES.patient, 'PATIENT');
    const therapist = await login(app, PHONES.therapist, 'THERAPIST');
    const server = app.getHttpServer();

    const s = connect(bearer(patient.auth));
    await new Promise<void>((resolve) => s.on('connect', () => resolve()));
    // The join happens right after the handshake; give it a tick.
    await new Promise((r) => setTimeout(r, 100));

    const received = new Promise<any>((resolve) => s.on('chat:message', resolve));
    await request(server)
      .post(`/api/chat/thread/${patient.userId}/messages`)
      .set(therapist.auth)
      .send({ text: 'On my way' })
      .expect(201);
    const event = await received;
    expect(event).toMatchObject({
      text: 'On my way',
      senderId: therapist.userId,
      patientId: patient.userId,
      therapistId: therapist.userId,
    });

    const online = await request(server).get(`/api/chat/presence/${patient.userId}`).set(therapist.auth);
    expect(online.body).toEqual({ online: true });

    s.disconnect();
    await new Promise((r) => setTimeout(r, 100));
    const offline = await request(server).get(`/api/chat/presence/${patient.userId}`).set(therapist.auth);
    expect(offline.body).toEqual({ online: false });
  });

  it('tells the sender when their messages are read', async () => {
    const patient = await login(app, PHONES.patient, 'PATIENT');
    const therapist = await login(app, PHONES.therapist, 'THERAPIST');
    const server = app.getHttpServer();

    const sent = await request(server)
      .post(`/api/chat/thread/${therapist.userId}/messages`)
      .set(patient.auth)
      .send({ text: 'Is 5pm fine?' })
      .expect(201);
    expect(sent.body.readAt).toBeNull();

    const s = connect(bearer(patient.auth));
    await new Promise<void>((resolve) => s.on('connect', () => resolve()));
    await new Promise((r) => setTimeout(r, 100));
    const readEvent = new Promise<any>((resolve) => s.on('chat:read', resolve));

    const read = await request(server).post(`/api/chat/thread/${patient.userId}/read`).set(therapist.auth).expect(201);
    expect(read.body.count).toBeGreaterThanOrEqual(1);
    expect(await readEvent).toMatchObject({ readerId: therapist.userId, patientId: patient.userId });

    const thread = await request(server).get(`/api/chat/thread/${therapist.userId}`).set(patient.auth).expect(200);
    const mine = thread.body.messages.find((m: { id: string }) => m.id === sent.body.id);
    expect(mine.readAt).toBeTruthy();
    // Reading again changes nothing; the reader's own messages are untouched.
    expect((await request(server).post(`/api/chat/thread/${patient.userId}/read`).set(therapist.auth).expect(201)).body.count).toBe(0);
    s.disconnect();
  });

  it('sends photos and PDFs in chat through signed links', async () => {
    const patient = await login(app, PHONES.patient, 'PATIENT');
    const therapist = await login(app, PHONES.therapist, 'THERAPIST');
    const server = app.getHttpServer();
    const pdf = Buffer.from('%PDF-1.4\n%khutwa\n');

    const sent = await request(server)
      .post(`/api/chat/thread/${therapist.userId}/files`)
      .set(patient.auth)
      .field('text', 'My report')
      .attach('file', pdf, { filename: 'report.pdf', contentType: 'application/pdf' })
      .expect(201);
    expect(sent.body).toMatchObject({ text: 'My report', attachment: { name: 'report.pdf', mimeType: 'application/pdf', sizeBytes: pdf.length } });
    expect(sent.body.attachment).not.toHaveProperty('data');

    // Arabic file names survive the multipart upload.
    const arabic = await request(server)
      .post(`/api/chat/thread/${therapist.userId}/files`)
      .set(patient.auth)
      .attach('file', pdf, { filename: 'تقرير.pdf', contentType: 'application/pdf' })
      .expect(201);
    expect(arabic.body.attachment.name).toBe('تقرير.pdf');

    await request(server)
      .post(`/api/chat/thread/${therapist.userId}/files`)
      .set(patient.auth)
      .attach('file', Buffer.from('<svg/>'), { filename: 'x.svg', contentType: 'image/svg+xml' })
      .expect(400);
    await request(server).post(`/api/chat/thread/${therapist.userId}/files`).set(patient.auth).field('text', '').expect(400);

    const link = await request(server).post(`/api/chat/attachments/${sent.body.attachment.id}/link`).set(therapist.auth).expect(201);
    const file = await request(server).get(link.body.url).expect(200);
    expect(file.headers['content-type']).toBe('application/pdf');
    expect(Buffer.compare(file.body as Buffer, pdf)).toBe(0);
    await request(server).get(`/api/chat/attachments/${sent.body.attachment.id}?token=nope`).expect(403);

    // Someone outside the thread can't get a link.
    const other = await login(app, PHONES.unapprovedTherapist);
    await request(server).post(`/api/chat/attachments/${sent.body.attachment.id}/link`).set(other.auth).expect(404);
  });
});
