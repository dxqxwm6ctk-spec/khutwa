import { ValidationPipe } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import cookieParser from 'cookie-parser';
import { AppModule } from './app.module';

/**
 * Allowed CORS origins: a comma-separated list in CORS_ORIGINS (e.g.
 * "https://khutwa-admin.example.com,https://app.khutwa.example.com"). No
 * default origin — production without CORS_ORIGINS fails fast at boot
 * instead of silently opening '*'. Outside production we allow any origin
 * so local development works without extra config.
 */
function corsOrigins(): string[] | true {
  const raw = process.env.CORS_ORIGINS?.trim();
  const origins = raw ? raw.split(',').map((o) => o.trim()).filter(Boolean) : [];
  if (origins.length) return origins;
  if (process.env.NODE_ENV === 'production') {
    throw new Error(
      'CORS_ORIGINS is not set — define allowed frontend origins before running in production',
    );
  }
  return true; // local development only
}

async function bootstrap() {
  const app = await NestFactory.create(AppModule);
  app.use(cookieParser());
  app.enableCors({ origin: corsOrigins() });
  app.setGlobalPrefix('api');
  app.useGlobalPipes(
    new ValidationPipe({ whitelist: true, transform: true }),
  );
  const port = process.env.PORT ? Number(process.env.PORT) : 3000;
  await app.listen(port, '0.0.0.0');
  console.log(`Khutwa API running on http://localhost:${port}/api`);
}
bootstrap();
