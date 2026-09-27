import { Controller, Get, ServiceUnavailableException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { SettingsService } from './settings.service';

/** GET /api/health — for Railway/Heroku checks: up, and the database answers. */
@Controller('health')
export class HealthController {
  constructor(private prisma: PrismaService) {}

  @Get()
  async check() {
    try {
      await this.prisma.$queryRaw`SELECT 1`;
    } catch {
      throw new ServiceUnavailableException('Database unreachable');
    }
    return { ok: true };
  }
}

@Controller('config')
export class ConfigController {
  constructor(private settings: SettingsService) {}

  @Get()
  get() {
    return this.settings.publicConfig();
  }
}
