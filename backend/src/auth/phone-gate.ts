import { HttpException, HttpStatus } from '@nestjs/common';
import type { PrismaService } from '../prisma/prisma.service';

/**
 * Google sign-in accounts start without a phone number; booking and
 * submitting a therapist application need a verified one. 428 (not 403) so
 * the app doesn't read it as a revoked session — it opens its "verify your
 * number" sheet on the PHONE_REQUIRED code instead.
 */
export async function assertPhoneVerified(prisma: PrismaService, userId: string) {
  const user = await prisma.user.findUnique({ where: { id: userId }, select: { phoneVerifiedAt: true } });
  if (!user?.phoneVerifiedAt) {
    throw new HttpException(
      { message: 'Verify your phone number to continue', code: 'PHONE_REQUIRED' },
      HttpStatus.PRECONDITION_REQUIRED,
    );
  }
}
