import { Body, Controller, Delete, Get, Param, Patch, Post, Put, Query, UseGuards } from '@nestjs/common';
import { Gender, Role } from '@prisma/client';
import { Type } from 'class-transformer';
import { ArrayMaxSize, IsArray, IsBoolean, IsEnum, IsInt, IsISO8601, IsLatitude, IsLongitude, IsOptional, IsString, Length, Max, Min, MaxLength } from 'class-validator';
import { CurrentUser, AuthUser, JwtAuthGuard, Roles } from '../auth/jwt-auth.guard';
import { ApplicationService } from './application.service';
import { TherapistsService } from './therapists.service';

class UpdateSelfDto {
  @IsOptional() @IsBoolean() isAvailable?: boolean;
  @IsOptional() @IsBoolean() autoAcceptRequests?: boolean;
  // Service base: where the therapist starts from (shown ~1 km-rounded to
  // patients, used for distance and the nearby map).
  @IsOptional() @Type(() => Number) @IsLatitude() lat?: number;
  @IsOptional() @Type(() => Number) @IsLongitude() lng?: number;
  /** Session fee in JOD, for bookings made from now on (existing ones keep
   * the fee they were booked at). Same range as the application. */
  @IsOptional() @Type(() => Number) @IsInt() @Min(5) @Max(200) price?: number;
}

class ApplicationDto {
  @IsString() @Length(3, 60) name!: string;
  @IsEnum(Gender) gender!: Gender;
  /** Main category; older app builds send only this. */
  @IsOptional() @IsString() @MaxLength(100) category?: string;
  /** Every category offered, the main one first. */
  @IsOptional() @IsArray() @ArrayMaxSize(4) @IsString({ each: true }) categories?: string[];
  @IsOptional() @IsBoolean() isStudent?: boolean;
  @IsOptional() @IsString() @Length(2, 80) university?: string;
  /** Short title patients see under the name, e.g. "إصابات رياضية". */
  @IsString() @Length(3, 60) specialtyAr!: string;
  @IsOptional() @IsString() @Length(3, 60) specialtyEn?: string;
  @IsString() @Length(20, 600) bioAr!: string;
  @Type(() => Number) @IsInt() @Min(0) @Max(50) experienceYears!: number;
  /** Session fee in JOD. */
  @Type(() => Number) @IsInt() @Min(5) @Max(200) price!: number;
  /** A service zone's Arabic name. */
  @IsString() @MaxLength(100) area!: string;
  /** Not asked of students or dry-cupping-only practitioners (see ApplicationService). */
  @IsOptional() @IsString() @Length(3, 40) licenseNumber?: string;
  @IsOptional() @IsISO8601() licenseValidUntil?: string;
}

class BlockDto {
  @IsISO8601() start!: string;
  @IsISO8601() end!: string;
}

@Controller('therapists')
export class TherapistsController {
  constructor(
    private therapists: TherapistsService,
    private application: ApplicationService,
  ) {}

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

  /** The therapist's own application to join (stage, reviewer note, what is missing). */
  @Get('me/application')
  @UseGuards(JwtAuthGuard)
  @Roles(Role.THERAPIST)
  applicationStatus(@CurrentUser() user: AuthUser) {
    return this.application.status(user.id);
  }

  @Put('me/application')
  @UseGuards(JwtAuthGuard)
  @Roles(Role.THERAPIST)
  updateApplication(@CurrentUser() user: AuthUser, @Body() dto: ApplicationDto) {
    return this.application.update(user.id, dto);
  }

  @Post('me/application/submit')
  @UseGuards(JwtAuthGuard)
  @Roles(Role.THERAPIST)
  submitApplication(@CurrentUser() user: AuthUser) {
    return this.application.submit(user.id);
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
