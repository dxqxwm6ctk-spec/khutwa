import { Controller, Get, Post, UseGuards } from '@nestjs/common';
import { Role } from '@prisma/client';
import { CurrentUser, JwtAuthGuard, Roles, type AuthUser } from '../auth/jwt-auth.guard';
import { PayoutsService } from './payouts.service';

@Controller('payouts')
@UseGuards(JwtAuthGuard)
@Roles(Role.THERAPIST)
export class PayoutsController {
  constructor(private payouts: PayoutsService) {}

  @Get('summary')
  summary(@CurrentUser() user: AuthUser) {
    return this.payouts.summary(user.id);
  }

  @Get()
  list(@CurrentUser() user: AuthUser) {
    return this.payouts.list(user.id);
  }

  @Post('request')
  request(@CurrentUser() user: AuthUser) {
    return this.payouts.requestPayout(user.id);
  }
}
