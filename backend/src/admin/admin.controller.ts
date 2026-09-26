import { Body, Controller, Get, Param, Patch, Post, Query, UseGuards } from '@nestjs/common';
import { AppointmentStatus, Role, VerificationStage } from '@prisma/client';
import { IsEnum } from 'class-validator';
import { JwtAuthGuard, Roles } from '../auth/jwt-auth.guard';
import { AdminService } from './admin.service';
import { InsightsService, type InsightsRange } from './insights.service';

class UpdateVerificationStageDto {
  @IsEnum(VerificationStage) stage!: VerificationStage;
}

@Controller('admin')
@UseGuards(JwtAuthGuard)
@Roles(Role.ADMIN)
export class AdminController {
  constructor(
    private admin: AdminService,
    private insights: InsightsService,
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
    return this.admin.updateVerificationStage(therapistId, dto.stage);
  }

  @Get('finance')
  finance() {
    return this.admin.finance();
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
