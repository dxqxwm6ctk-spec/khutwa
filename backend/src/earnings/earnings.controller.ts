import { Controller, Get, UseGuards } from '@nestjs/common';
import { Role } from '@prisma/client';
import { CurrentUser, JwtAuthGuard, Roles, type AuthUser } from '../auth/jwt-auth.guard';
import { EarningsService } from './earnings.service';

@Controller('earnings')
@UseGuards(JwtAuthGuard)
@Roles(Role.THERAPIST)
export class EarningsController {
  constructor(private earnings: EarningsService) {}

  @Get('summary')
  summary(@CurrentUser() user: AuthUser) {
    return this.earnings.summary(user.id);
  }

  @Get()
  list(@CurrentUser() user: AuthUser) {
    return this.earnings.list(user.id);
  }
}
