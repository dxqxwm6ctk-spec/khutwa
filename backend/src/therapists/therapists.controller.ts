import { Body, Controller, Delete, Get, Param, Patch, Post, Query, UseGuards } from '@nestjs/common';
import { Gender, Role } from '@prisma/client';
import { Type } from 'class-transformer';
import { IsBoolean, IsISO8601, IsLatitude, IsLongitude, IsOptional } from 'class-validator';
import { CurrentUser, AuthUser, JwtAuthGuard, Roles } from '../auth/jwt-auth.guard';
import { TherapistsService } from './therapists.service';

class UpdateSelfDto {
  @IsOptional() @IsBoolean() isAvailable?: boolean;
  @IsOptional() @IsBoolean() autoAcceptRequests?: boolean;
  // Service base: where the therapist starts from (shown ~1 km-rounded to
  // patients, used for distance and the nearby map).
  @IsOptional() @Type(() => Number) @IsLatitude() lat?: number;
  @IsOptional() @Type(() => Number) @IsLongitude() lng?: number;
}

class BlockDto {
  @IsISO8601() start!: string;
  @IsISO8601() end!: string;
}

@Controller('therapists')
export class TherapistsController {
  constructor(private therapists: TherapistsService) {}

  @Get()
  list(
    @Query('category') category?: string,
    @Query('gender') gender?: Gender,
    @Query('q') q?: string,
    @Query('utcOffset') utcOffset?: string,
  ) {
    const offset = utcOffset === undefined ? undefined : Number(utcOffset);
    return this.therapists.list({
      category,
      gender,
      q,
      // Minutes the patient's local time is ahead of UTC (Amman: 180).
      utcOffsetMinutes: offset !== undefined && Number.isFinite(offset) && Math.abs(offset) <= 14 * 60 ? offset : undefined,
    });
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

  @Get('me/blocks')
  @UseGuards(JwtAuthGuard)
  @Roles(Role.THERAPIST)
  blocks(@CurrentUser() user: AuthUser, @Query('from') from?: string, @Query('to') to?: string) {
    return this.therapists.listBlocks(user.id, from, to);
  }

  @Post('me/blocks')
  @UseGuards(JwtAuthGuard)
  @Roles(Role.THERAPIST)
  addBlock(@CurrentUser() user: AuthUser, @Body() dto: BlockDto) {
    return this.therapists.addBlock(user.id, dto.start, dto.end);
  }

  @Delete('me/blocks/:blockId')
  @UseGuards(JwtAuthGuard)
  @Roles(Role.THERAPIST)
  removeBlock(@CurrentUser() user: AuthUser, @Param('blockId') blockId: string) {
    return this.therapists.removeBlock(user.id, blockId);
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
