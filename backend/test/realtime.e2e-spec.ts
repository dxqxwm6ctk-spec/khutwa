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
});
