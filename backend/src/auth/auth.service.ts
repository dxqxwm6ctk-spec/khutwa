import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  Logger,
  ServiceUnavailableException,
  UnauthorizedException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { Gender, Role, VerificationStage } from '@prisma/client';
import * as crypto from 'crypto';
import { getAuth, type DecodedIdToken } from 'firebase-admin/auth';
import { AdminNotificationsService } from '../admin/admin-notifications.service';
import { firebaseSignInApp, firebaseSignInConfigured } from '../firebase/firebase-admin';
import { PrismaService } from '../prisma/prisma.service';
import { SmsService } from './sms.service';
import { WhatsappService } from './whatsapp.service';

const OTP_TTL_MS = 5 * 60 * 1000;
const ACCESS_TOKEN_TTL = '2h';
const REFRESH_TOKEN_TTL_MS = 30 * 24 * 60 * 60 * 1000; // 30 days

// OTP flood limits. The reference project backs this with Redis so it works
// across multiple instances; Redis isn't available in this setup, so this is
// a simple in-memory Map scoped to this single process. Good enough for dev
// / a single-instance deployment — move to Redis (INCR + EXPIRE, same shape
// as the reference's assertNotFlooded) before running more than one API
// instance in production.
const OTP_REQUEST_MAX = 5;
const OTP_REQUEST_WINDOW_MS = 15 * 60 * 1000;
const OTP_VERIFY_MAX = 8;
const OTP_VERIFY_WINDOW_MS = 15 * 60 * 1000;

interface FloodBucket {
  count: number;
  resetAt: number;
}

const isProduction = () => process.env.NODE_ENV === 'production';

/** Canonical +9627XXXXXXXX form of a Jordanian mobile number. */
export function normalizeJordanPhone(raw: string): string {
  let p = raw.replace(/[\s-]/g, '');
  if (p.startsWith('00962')) p = '+962' + p.slice(5);
  if (p.startsWith('962')) p = '+' + p;
  if (p.startsWith('07')) p = '+962' + p.slice(1);
  if (p.startsWith('7') && p.length === 9) p = '+962' + p;
  if (!/^\+9627\d{8}$/.test(p)) {
    throw new BadRequestException('Invalid Jordanian phone number');
  }
  return p;
}

@Injectable()
export class AuthService {
  private readonly logger = new Logger(AuthService.name);
  private floodBuckets = new Map<string, FloodBucket>();

  constructor(
    private prisma: PrismaService,
    private jwt: JwtService,
    private sms: SmsService,
    private whatsapp: WhatsappService,
    private adminNotifications: AdminNotificationsService,
  ) {}

  /** Blocks flooding a phone number with OTP requests or code guesses — the
   * key is shared between the two actions under different limits/windows. */
  private assertNotFlooded(
    scope: 'request' | 'verify',
    phone: string,
    max: number,
    windowMs: number,
  ) {
    const key = `${scope}:${phone}`;
    const now = Date.now();
    const bucket = this.floodBuckets.get(key);
    if (!bucket || bucket.resetAt <= now) {
      this.floodBuckets.set(key, { count: 1, resetAt: now + windowMs });
      return;
    }
    bucket.count += 1;
    if (bucket.count > max) {
      throw new ForbiddenException('Too many attempts — try again in a few minutes');
    }
  }

  private normalizePhone(raw: string): string {
    return normalizeJordanPhone(raw);
  }

  private generateOtp(): string {
    // crypto.randomInt is a CSPRNG — unlike Math.random(), its output can't
    // be predicted from observed values, which matters for anything gating
    // account access.
    return String(crypto.randomInt(100000, 1000000));
  }

  private hashToken(token: string): string {
    return crypto.createHash('sha256').update(token).digest('hex');
  }

  private async issueTokenPair(user: { id: string; role: Role; phone: string | null }) {
    const accessToken = await this.jwt.signAsync(
      { sub: user.id, role: user.role, phone: user.phone },
      { expiresIn: ACCESS_TOKEN_TTL },
    );
    const refreshToken = crypto.randomBytes(32).toString('hex');
    await this.prisma.refreshToken.create({
      data: {
        userId: user.id,
        tokenHash: this.hashToken(refreshToken),
        expiresAt: new Date(Date.now() + REFRESH_TOKEN_TTL_MS),
      },
    });
    return { accessToken, refreshToken };
  }

  async requestOtp(rawPhone: string) {
    const phone = this.normalizePhone(rawPhone);
    this.assertNotFlooded('request', phone, OTP_REQUEST_MAX, OTP_REQUEST_WINDOW_MS);
    const code = this.generateOtp();
    await this.prisma.otpCode.create({
      data: { phone, code, expiresAt: new Date(Date.now() + OTP_TTL_MS) },
    });
    const text = `Your Khutwa verification code: ${code}`;

    // WhatsApp is preferred when a gateway is configured, falling back to SMS
    // if the send fails — a gateway whose session has dropped must not lock
    // everyone out of logging in.
    let delivered = false;
    if (this.whatsapp.isRealProvider) {
      this.whatsapp.cancelRetry(phone); // an older code is no longer valid
      try {
        await this.whatsapp.send(phone, text);
        delivered = true;
      } catch {
        this.logger.warn(
          `WhatsApp delivery failed for ${phone}; falling back to SMS.`,
        );
        // Without a real SMS provider WhatsApp is the only way to reach the
        // user: keep trying while the code still has a useful life left.
        if (!this.sms.isRealProvider) {
          this.whatsapp.retryInBackground(phone, text, Date.now() + OTP_TTL_MS - 60_000);
        }
      }
    }
    if (!delivered) await this.sms.send(phone, text);

    // The code is only echoed back outside production, and only when no real
    // provider is configured on either channel.
    const exposeCode =
      !isProduction() &&
      !this.sms.isRealProvider &&
      !this.whatsapp.isRealProvider;
    return {
      phone,
      message: 'Verification code sent',
      ...(exposeCode ? { devCode: code } : {}),
    };
  }

  /** Checks [code] against the latest unused OTP for [phone] and consumes it. */
  private async consumeOtp(phone: string, code: string) {
    this.assertNotFlooded('verify', phone, OTP_VERIFY_MAX, OTP_VERIFY_WINDOW_MS);
    const otp = await this.prisma.otpCode.findFirst({
      where: { phone, used: false, expiresAt: { gt: new Date() } },
      orderBy: { createdAt: 'desc' },
    });
    // Master code is a dev/test convenience only — never honored in production.
    const masterCode = isProduction() ? undefined : process.env.OTP_MASTER_CODE || '123456';
    const masterOk = masterCode !== undefined && code === masterCode;
    if (!masterOk && (!otp || otp.code !== code)) {
      throw new UnauthorizedException('Verification code is incorrect or expired');
    }
    // Only consume a real OTP row when we actually matched it — the master
    // code path leaves the stored OTP untouched so a real code can still be
    // used afterward.
    if (otp && otp.code === code) {
      // Conditional, so a code can't be spent twice by simultaneous requests.
      const { count } = await this.prisma.otpCode.updateMany({ where: { id: otp.id, used: false }, data: { used: true } });
      if (count === 0) throw new UnauthorizedException('Verification code is incorrect or expired');
    }
  }

  /** Shared checks for an account found at sign-in: still active, and the
   * role picked on the role screen matches. The picked role only applies to
   * a brand-new account — reject rather than silently log the caller in as
   * something they didn't ask for (e.g. a therapist's number picking "patient"). */
  private assertCanSignIn(user: { role: Role; bannedAt: Date | null; deletedAt: Date | null }, role?: Role) {
    if (user.bannedAt || user.deletedAt) {
      throw new ForbiddenException('This account no longer has access');
    }
    if (role && role !== Role.ADMIN && user.role !== role) {
      throw new ConflictException({
        message: 'This account is already registered with a different role',
        code: 'ROLE_MISMATCH',
        actualRole: user.role,
      });
    }
  }

  async verifyOtp(rawPhone: string, code: string, name?: string, role?: Role) {
    const phone = this.normalizePhone(rawPhone);
    await this.consumeOtp(phone, code);

    let user = await this.prisma.user.findUnique({
      where: { phone },
      include: { therapistProfile: true },
    });
    if (user) {
      this.assertCanSignIn(user, role);
      if (!user.phoneVerifiedAt) {
        user = await this.prisma.user.update({
          where: { id: user.id },
          data: { phoneVerifiedAt: new Date() },
          include: { therapistProfile: true },
        });
      }
    } else {
      user = await this.createAccount(
        { phone, phoneVerifiedAt: new Date(), name: name?.trim() || 'Khutwa User' },
        role ?? Role.PATIENT,
      );
    }
    const { accessToken, refreshToken } = await this.issueTokenPair(user);
    return { accessToken, refreshToken, user };
  }

  /**
   * Signs in with a Firebase ID token from a Google or Apple sign-in on the
   * app. The account is keyed on the Firebase uid; a new one starts without
   * a phone number, which is verified later (see [requestPhoneLink]) before
   * the first booking or therapist application.
   */
  async socialSignIn(idToken: string, role?: Role) {
    if (!firebaseSignInConfigured()) {
      throw new ServiceUnavailableException('This sign-in method is not available right now');
    }
    let decoded: DecodedIdToken;
    try {
      decoded = await getAuth(firebaseSignInApp()).verifyIdToken(idToken);
    } catch (e) {
      this.logger.warn(`Sign-in token rejected: ${(e as { code?: string }).code ?? 'unknown'}`);
      throw new UnauthorizedException('Sign-in failed — try again');
    }
    if (!['google.com', 'apple.com'].includes(decoded.firebase.sign_in_provider)) {
      throw new UnauthorizedException('Unsupported sign-in method');
    }
    let user = await this.prisma.user.findUnique({
      where: { firebaseUid: decoded.uid },
      include: { therapistProfile: true },
    });
    if (user) {
      this.assertCanSignIn(user, role);
    } else {
      const name = typeof decoded.name === 'string' && decoded.name.trim() ? decoded.name.trim() : 'Khutwa User';
      user = await this.createAccount(
        { firebaseUid: decoded.uid, email: decoded.email ?? null, name },
        role ?? Role.PATIENT,
      );
    }
    const { accessToken, refreshToken } = await this.issueTokenPair(user);
    return { accessToken, refreshToken, user };
  }

  /** Sends an OTP to the number the signed-in user wants to verify, after
   * checking no other account already owns it. */
  async requestPhoneLink(userId: string, rawPhone: string) {
    const phone = this.normalizePhone(rawPhone);
    await this.assertPhoneFree(userId, phone);
    return this.requestOtp(phone);
  }

  /** Verifies the OTP and attaches the number to the signed-in account. */
  async verifyPhoneLink(userId: string, rawPhone: string, code: string) {
    const phone = this.normalizePhone(rawPhone);
    await this.assertPhoneFree(userId, phone);
    await this.consumeOtp(phone, code);
    return this.prisma.user.update({
      where: { id: userId },
      data: { phone, phoneVerifiedAt: new Date() },
      include: { therapistProfile: true },
    });
  }

  private async assertPhoneFree(userId: string, phone: string) {
    const owner = await this.prisma.user.findUnique({ where: { phone }, select: { id: true } });
    if (owner && owner.id !== userId) {
      throw new ConflictException({
        message: 'This number belongs to another Khutwa account',
        code: 'PHONE_TAKEN',
      });
    }
  }

  private async createAccount(
    data: { phone?: string; phoneVerifiedAt?: Date; firebaseUid?: string; email?: string | null; name: string },
    requestedRole: Role,
  ) {
    // Second line of defence behind the DTO: signing up never makes an admin.
    if (requestedRole === Role.ADMIN) {
      throw new ForbiddenException('This role cannot be chosen at sign-up');
    }
    const parts = data.name.split(/\s+/).filter(Boolean);
    const initials = data.name === 'Khutwa User' ? null : (parts.length > 1 ? parts[0][0] + parts[parts.length - 1][0] : data.name.slice(0, 2)).toUpperCase();
    const user = await this.prisma.$transaction(async (tx) => {
        const created = await tx.user.create({
          data: { ...data, role: requestedRole, avatarInitials: initials },
        });
        if (requestedRole === Role.THERAPIST) {
          // TherapistProfile.gender is a required enum column with no
          // schema default — a self-registered therapist hasn't told us
          // their gender yet at this point, so MALE is used as an arbitrary
          // placeholder with no domain significance, to be corrected via
          // the (future) profile-edit endpoint.
          await tx.therapistProfile.create({
            data: {
              userId: created.id,
              category: '',
              gender: Gender.MALE,
              bioAr: '',
              bioEn: '',
              specialtyAr: '',
              specialtyEn: '',
              price: 0,
              experienceYears: 0,
              areaAr: '',
              areaEn: '',
              verificationStage: VerificationStage.NEW,
            },
          });
        }
        return tx.user.findUniqueOrThrow({
          where: { id: created.id },
          include: { therapistProfile: true },
        });
      });
    await this.adminNotifications.create({
      kind: 'NEW_USER',
      titleAr: 'مستخدم جديد',
      titleEn: 'New user',
      bodyAr: `${user.name} سجّل كـ ${requestedRole === Role.THERAPIST ? 'معالج' : 'مريض'}`,
      bodyEn: `${user.name} signed up as a ${requestedRole === Role.THERAPIST ? 'therapist' : 'patient'}`,
      link: '/users',
    });
    return user;
  }

  async refresh(rawToken: string) {
    if (!rawToken) throw new UnauthorizedException('Refresh token required');
    const tokenHash = this.hashToken(rawToken);
    const stored = await this.prisma.refreshToken.findUnique({
      where: { tokenHash },
      include: { user: true },
    });
    if (!stored || stored.revokedAt || stored.expiresAt <= new Date()) {
      throw new UnauthorizedException('Refresh token is invalid or expired');
    }
    if (stored.user.bannedAt || stored.user.deletedAt) {
      throw new ForbiddenException('This account no longer has access');
    }
    // Rotation: the presented token is dead the moment it's used, whether or
    // not the new pair below succeeds — a leaked, already-used token cannot
    // be replayed.
    // Conditional, so of several simultaneous uses only one gets a new pair.
    const { count } = await this.prisma.refreshToken.updateMany({
      where: { id: stored.id, revokedAt: null },
      data: { revokedAt: new Date() },
    });
    if (count === 0) throw new UnauthorizedException('Refresh token is invalid or expired');
    return this.issueTokenPair(stored.user);
  }

  async logout(rawToken: string) {
    if (!rawToken) return { ok: true };
    const tokenHash = this.hashToken(rawToken);
    // Idempotent — no error if the token is already gone/unknown.
    await this.prisma.refreshToken.updateMany({
      where: { tokenHash, revokedAt: null },
      data: { revokedAt: new Date() },
    });
    return { ok: true };
  }
}
