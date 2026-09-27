import { Controller, Get, Query, UseGuards } from '@nestjs/common';
import { Role } from '@prisma/client';
import { CurrentUser, JwtAuthGuard, Roles, type AuthUser } from '../auth/jwt-auth.guard';
import { EarningsService } from './earnings.service';

@Controller('earnings')
@UseGuards(JwtAuthGuard)
@Roles(Role.THERAPIST)
export class EarningsController {
  constructor(private earnings: EarningsService) {}

  @Get('summary')
  summary(@CurrentUser() user: AuthUser, @Query('month') month?: string) {
    return this.earnings.summary(user.id, month || undefined);
  }

  @Get()
  list(@CurrentUser() user: AuthUser, @Query('month') month?: string) {
    return this.earnings.list(user.id, month || undefined);
  }
}
