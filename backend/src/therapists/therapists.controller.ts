import { Body, Controller, Get, Param, Patch, Query, UseGuards } from '@nestjs/common';
import { Gender, Role } from '@prisma/client';
import { IsBoolean, IsOptional } from 'class-validator';
import { CurrentUser, AuthUser, JwtAuthGuard, Roles } from '../auth/jwt-auth.guard';
import { TherapistsService } from './therapists.service';

class UpdateSelfDto {
  @IsOptional() @IsBoolean() isAvailable?: boolean;
  @IsOptional() @IsBoolean() autoAcceptRequests?: boolean;
}

@Controller('therapists')
export class TherapistsController {
  constructor(private therapists: TherapistsService) {}

  @Get()
  list(
    @Query('category') category?: string,
    @Query('gender') gender?: Gender,
    @Query('q') q?: string,
  ) {
    return this.therapists.list({ category, gender, q });
  }

  @Get('me')
  @UseGuards(JwtAuthGuard)
  @Roles(Role.THERAPIST)
  me(@CurrentUser() user: AuthUser) {
    return this.therapists.me(user.id);
  }

  @Patch('me')
  @UseGuards(JwtAuthGuard)
  @Roles(Role.THERAPIST)
  updateSelf(@CurrentUser() user: AuthUser, @Body() dto: UpdateSelfDto) {
    return this.therapists.updateSelf(user.id, dto);
  }

  @Get(':id/busy')
  busy(@Param('id') id: string, @Query('from') from?: string, @Query('to') to?: string) {
    return this.therapists.busy(id, from, to);
  }

  @Get(':id')
  detail(@Param('id') id: string) {
    return this.therapists.detail(id);
  }
}
