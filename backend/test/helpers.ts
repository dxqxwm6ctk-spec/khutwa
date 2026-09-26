import { INestApplication, ValidationPipe } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { PrismaClient } from '@prisma/client';
import request from 'supertest';
import { AppModule } from '../src/app.module';

/**
 * The e2e suite runs against a real, migrated and seeded Postgres database
 * (see .github/workflows/ci.yml). It deletes booking data between suites,
 * so it refuses to run unless the database name contains "test".
 */
export function assertTestDatabase() {
  const url = process.env.DATABASE_URL ?? '';
  const dbName = new URL(url).pathname.replace('/', '');
  if (!dbName.includes('test')) {
    throw new Error(`Refusing to run e2e tests against "${dbName}" — use a database whose name contains "test"`);
  }
}

export async function createApp(): Promise<INestApplication> {
  const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
  const app = moduleRef.createNestApplication();
  // Same global setup as src/main.ts.
  app.setGlobalPrefix('api');
  app.useGlobalPipes(new ValidationPipe({ whitelist: true, transform: true }));
  await app.init();
  return app;
}

/** Clears everything a test run creates, keeping seeded users/therapists. */
export async function resetBookings(prisma: PrismaClient) {
  await prisma.$executeRawUnsafe(`
    TRUNCATE "AppointmentStatusEvent", "AppointmentExercise", "AppointmentHomePlanItem",
      "AppointmentFile", "Review", "Payout", "Commission", "Appointment", "TherapistBlock", "Notification"
    RESTART IDENTITY CASCADE`);
  await prisma.therapistProfile.updateMany({ data: { autoAcceptRequests: false, isAvailable: true } });
  await prisma.platformSetting.deleteMany({ where: { key: { startsWith: 'commission_' } } });
}

export const PHONES = {
  admin: '+962790000001',
  patient: '+962790000002',
  therapist: '+962790000010',
  unapprovedTherapist: '+962790000014',
};

/** Logs in with the dev master OTP (OTP_MASTER_CODE) and returns a bearer header. */
export async function login(app: INestApplication, phone: string, role?: 'PATIENT' | 'THERAPIST') {
  const server = app.getHttpServer();
  await request(server).post('/api/auth/otp/request').send({ phone }).expect(201);
  const res = await request(server)
    .post('/api/auth/otp/verify')
    .send({ phone, code: process.env.OTP_MASTER_CODE, role })
    .expect(201);
  return {
    auth: { Authorization: `Bearer ${res.body.accessToken}` },
    userId: res.body.user.id as string,
  };
}

/** An ISO instant [days] from now at [hour]:00 UTC. */
export function at(days: number, hour: number, minute = 0) {
  const d = new Date();
  d.setUTCDate(d.getUTCDate() + days);
  d.setUTCHours(hour, minute, 0, 0);
  return d.toISOString();
}
