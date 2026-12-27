import { Body, Controller, Delete, Get, Param, Patch, Post, Query, UseGuards } from '@nestjs/common';
import { AppointmentStatus, Role, VerificationStage } from '@prisma/client';
import { IsBoolean, IsEnum, IsInt, IsNotEmpty, IsOptional, IsString, Length, Max, Min, ValidateIf, MaxLength } from 'class-validator';
import { CurrentUser, JwtAuthGuard, Roles, type AuthUser } from '../auth/jwt-auth.guard';
import { ApplicationService } from '../therapists/application.service';
import { AdminService } from './admin.service';
import { InsightsService, type InsightsRange } from './insights.service';

class ZoneDto {
  @IsString() @Length(2, 40) nameAr!: string;
  @IsString() @Length(2, 40) nameEn!: string;
}

class ZoneActiveDto {
  @IsBoolean() active!: boolean;
}

class InviteDto {
  @IsString() @MaxLength(30) @IsNotEmpty() phone!: string;
  /** Arabic name. */
  @IsString() @Length(2, 60) name!: string;
  @IsOptional() @IsString() @Length(2, 60) nameEn?: string;
}

class UpdateVerificationStageDto {
  @IsEnum(VerificationStage) stage!: VerificationStage;
  /** Shown to the therapist; required for DOCS_MISSING and REJECTED. */
  @IsOptional() @IsString() @Length(0, 500) note?: string;
}

class BanUserDto {
  @IsOptional() @IsString() @Length(0, 300) reason?: string;
}

class SuspendTherapistDto {
  /** Shown to the therapist. */
  @IsOptional() @IsString() @Length(0, 300) reason?: string;
}

class WaiveCommissionDto {
  @IsString() @Length(2, 300) note!: string;
}

class TherapistCommissionDto {
  /** Null goes back to the platform-wide rate. */
  @ValidateIf((_, v) => v !== null) @IsInt() @Min(0) @Max(100) pct!: number | null;
}

class UpdateUserDto {
  @IsOptional() @IsString() @Length(2, 60) name?: string;
  @IsOptional() @IsString() @Length(0, 60) nameEn?: string;
  @IsOptional() @IsString() @MaxLength(30) @IsNotEmpty() phone?: string;
}

@Controller('admin')
@UseGuards(JwtAuthGuard)
@Roles(Role.ADMIN)
export class AdminController {
  constructor(
    private admin: AdminService,
    private insights: InsightsService,
    private application: ApplicationService,
  ) {}

  @Get('overview')
  overview() {
    return this.admin.overview();
  }

  @Get('insights')
  getInsights(@Query('range') range?: string) {
    const r: InsightsRange = range === 'week' || range === 'quarter' ? range : 'month';
    return this.insights.insights(r);
  }

  @Post('commissions/:therapistId/settle')
  settleCommissions(@Param('therapistId') therapistId: string) {
    return this.admin.settleCommissions(therapistId);
  }

  @Post('commissions/entry/:id/settle')
  settleCommission(@Param('id') id: string) {
    return this.admin.settleCommission(id);
  }

  @Post('commissions/entry/:id/waive')
  waiveCommission(@Param('id') id: string, @Body() dto: WaiveCommissionDto) {
    return this.admin.waiveCommission(id, dto.note);
  }

  @Post('commissions/entry/:id/reopen')
  reopenCommission(@Param('id') id: string) {
    return this.admin.reopenCommission(id);
  }

  @Get('therapists/:id')
  therapist(@Param('id') id: string) {
    return this.admin.therapistDetail(id);
  }

  @Post('therapists/:id/suspend')
  suspendTherapist(@Param('id') id: string, @Body() dto: SuspendTherapistDto) {
    return this.admin.suspendTherapist(id, dto.reason);
  }

  @Post('therapists/:id/unsuspend')
  unsuspendTherapist(@Param('id') id: string) {
    return this.admin.unsuspendTherapist(id);
  }

  @Patch('therapists/:id/commission')
  setTherapistCommission(@Param('id') id: string, @Body() dto: TherapistCommissionDto) {
    return this.admin.setTherapistCommission(id, dto.pct);
  }

  @Get('appointments')
  opsBoard(@Query('status') status?: AppointmentStatus) {
    return this.admin.opsBoard({ status });
  }

  @Get('verification-queue')
  verificationQueue() {
    return this.admin.verificationQueue();
  }

  @Patch('verification-queue/:therapistId')
  updateVerificationStage(
    @Param('therapistId') therapistId: string,
    @Body() dto: UpdateVerificationStageDto,
  ) {
    return this.application.decide(therapistId, dto.stage, dto.note);
  }

  @Get('finance')
  finance(@Query('month') month?: string) {
    return this.admin.finance(month || undefined);
  }

  @Get('whatsapp')
  whatsapp() {
    return this.admin.whatsappStatus();
  }

  @Get('zones')
  zones() {
    return this.admin.listZones();
  }

  @Post('zones')
  addZone(@Body() dto: ZoneDto) {
    return this.admin.addZone(dto.nameAr, dto.nameEn);
  }

  @Patch('zones/:id')
  setZone(@Param('id') id: string, @Body() dto: ZoneActiveDto) {
    return this.admin.setZoneActive(id, dto.active);
  }

  @Get('users')
  users(@Query('role') role?: string, @Query('search') search?: string, @Query('page') page?: string, @Query('pageSize') pageSize?: string) {
    const parsedRole = role === 'PATIENT' || role === 'THERAPIST' || role === 'ADMIN' ? role : undefined;
    return this.admin.listUsers({
      role: parsedRole,
      search: search?.trim() || undefined,
      page: Math.max(0, Number(page) || 0),
      pageSize: Math.min(100, Math.max(1, Number(pageSize) || 20)),
    });
  }

  @Patch('users/:id')
  updateUser(@Param('id') id: string, @Body() dto: UpdateUserDto) {
    return this.admin.updateUser(id, dto);
  }

  @Post('users/:id/ban')
  banUser(@Param('id') id: string, @Body() dto: BanUserDto, @CurrentUser() user: AuthUser) {
    return this.admin.banUser(id, user.id, dto.reason);
  }

  @Post('users/:id/unban')
  unbanUser(@Param('id') id: string) {
    return this.admin.unbanUser(id);
  }

  @Delete('users/:id')
  deleteUser(@Param('id') id: string, @CurrentUser() user: AuthUser) {
    return this.admin.deleteUser(id, user.id);
  }

  @Get('team')
  team() {
    return this.admin.listTeam();
  }

  @Post('team')
  invite(@Body() dto: InviteDto) {
    return this.admin.inviteTeamMember(dto.phone, dto.name, dto.nameEn);
  }

  @Delete('team/:id')
  removeMember(@Param('id') id: string, @CurrentUser() user: AuthUser) {
    return this.admin.removeTeamMember(id, user.id);
  }

  @Get('settings')
  getSettings() {
    return this.admin.getSettings();
  }

  // Body is the flat { key: value, ... } object itself (not wrapped) — the
  // whole point of PlatformSetting being a plain key-value table. No DTO
  // class/class-validator here since the key set is open-ended by design;
  // ValidationPipe's global `whitelist` only strips unknown properties on
  // objects that DO have validation decorators, so a plain-object param is
  // untouched and passed through as-is.
  @Patch('settings')
  updateSettings(@Body() patch: Record<string, string>) {
    return this.admin.updateSettings(patch);
  }
}
