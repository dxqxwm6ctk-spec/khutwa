import { Global, Module } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import { AdminNotificationsModule } from '../admin/admin-notifications.module';
import { AccountDeletionService } from './account-deletion.service';
import { AuthController } from './auth.controller';
import { AuthService } from './auth.service';
import { JwtAuthGuard } from './jwt-auth.guard';
import { SmsService } from './sms.service';
import { WhatsappService } from './whatsapp.service';

function jwtSecret(): string {
  const secret = process.env.JWT_SECRET;
  if (secret && secret !== 'khutwa-dev-secret-change-in-production') {
    return secret;
  }
  // The default secret is only acceptable in development — production must
  // fail fast instead of running with a publicly known secret.
  if (process.env.NODE_ENV === 'production') {
    throw new Error(
      'JWT_SECRET is not set (or is still the default) — define it in .env before running in production',
    );
  }
  return secret || 'khutwa-dev-secret';
}

@Global()
@Module({
  imports: [
    AdminNotificationsModule,
    JwtModule.register({
      global: true,
      secret: jwtSecret(),
      // Default sign options; issueTokenPair() in AuthService overrides
      // expiresIn per-call (2h for access tokens) — this is just a
      // conservative fallback for any signAsync call that doesn't specify one.
      signOptions: { expiresIn: '2h' },
    }),
  ],
  controllers: [AuthController],
  providers: [AuthService, AccountDeletionService, SmsService, WhatsappService, JwtAuthGuard],
  exports: [AuthService, JwtAuthGuard, WhatsappService],
})
export class AuthModule {}
