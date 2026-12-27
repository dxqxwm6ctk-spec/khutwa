import { ArgumentsHost, BadRequestException, Catch, INestApplication, Logger, ValidationPipe } from '@nestjs/common';
import { BaseExceptionFilter } from '@nestjs/core';
import { Prisma } from '@prisma/client';
import type { NextFunction, Request, Response } from 'express';

/**
 * Input the DTOs can't see (query strings, path ids) that the database
 * refuses — a bad enum or date, a NUL byte, an over-long value — is the
 * caller's mistake: answer 400, not 500. Still logged, since it may be ours.
 */
@Catch()
export class DatabaseInputFilter extends BaseExceptionFilter {
  private readonly logger = new Logger(DatabaseInputFilter.name);

  catch(exception: unknown, host: ArgumentsHost) {
    const badInput =
      exception instanceof Prisma.PrismaClientValidationError ||
      (exception instanceof Prisma.PrismaClientKnownRequestError && ['P2000', 'P2006', 'P2007', 'P2020', 'P2023'].includes(exception.code)) ||
      (exception instanceof Error && /invalid byte sequence|22021|unsupported Unicode escape/i.test(exception.message));
    if (badInput) {
      this.logger.warn(`Rejected input: ${(exception as Error).message.trim().split('\n').pop()}`);
      return super.catch(new BadRequestException('Invalid request'), host);
    }
    return super.catch(exception, host);
  }
}

const WINDOW_MS = 15 * 60 * 1000;
// Generous, because mobile carriers put many people behind one address.
// Per-number limits live in AuthService; these stop one machine from
// working through many numbers.
const IP_LIMITS: [prefix: string, max: number][] = [
  ['/api/auth/otp/request', 30],
  ['/api/auth/phone/request', 30],
  ['/api/auth/otp/verify', 60],
  ['/api/auth/phone/verify', 60],
  ['/api/auth/social', 60],
];

/** The caller's address. Render sits behind Cloudflare, which always sets
 * CF-Connecting-IP itself, so callers can't forge it there. */
function clientIp(req: Request): string {
  const cf = process.env.RENDER ? req.headers['cf-connecting-ip'] : undefined;
  return (typeof cf === 'string' && cf) || req.ip || 'unknown';
}

/** In memory, so per API instance — like the per-number limits. */
function ipLimiter() {
  const buckets = new Map<string, { count: number; resetAt: number }>();
  return (req: Request, res: Response, next: NextFunction) => {
    const path = req.path.toLowerCase().replace(/\/+$/, '');
    const limit = req.method === 'POST' ? IP_LIMITS.find(([p]) => path === p) : undefined;
    if (!limit) return next();
    const now = Date.now();
    if (buckets.size > 10_000) for (const [k, b] of buckets) if (b.resetAt <= now) buckets.delete(k);
    const key = `${limit[0]}|${clientIp(req)}`;
    let bucket = buckets.get(key);
    if (!bucket || bucket.resetAt <= now) buckets.set(key, (bucket = { count: 0, resetAt: now + WINDOW_MS }));
    bucket.count += 1;
    if (bucket.count > limit[1]) {
      res.setHeader('Retry-After', String(Math.ceil((bucket.resetAt - now) / 1000)));
      return res.status(429).json({ statusCode: 429, message: 'Too many attempts — try again in a few minutes' });
    }
    next();
  };
}

function securityHeaders(_req: Request, res: Response, next: NextFunction) {
  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.setHeader('X-Frame-Options', 'DENY');
  res.setHeader('Content-Security-Policy', "frame-ancestors 'none'");
  // File links carry a short-lived token in the URL.
  res.setHeader('Referrer-Policy', 'no-referrer');
  res.setHeader('Strict-Transport-Security', 'max-age=31536000');
  next();
}

/** Global setup shared by main.ts and the e2e suite. */
export function configureApp(app: INestApplication) {
  app.getHttpAdapter().getInstance().disable('x-powered-by');
  app.use(securityHeaders);
  app.use(ipLimiter());
  app.setGlobalPrefix('api');
  app.useGlobalPipes(new ValidationPipe({ whitelist: true, transform: true }));
  app.useGlobalFilters(new DatabaseInputFilter(app.getHttpAdapter()));
}
