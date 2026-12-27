import { Body, Controller, Delete, Get, Param, Patch, Post, Query, UseGuards } from '@nestjs/common';
import { DevicePlatform } from '@prisma/client';
import { IsEnum, IsNotEmpty, IsString, MaxLength } from 'class-validator';
import { CurrentUser, JwtAuthGuard, type AuthUser } from '../auth/jwt-auth.guard';
import { NotificationsService } from './notifications.service';

class RegisterDeviceDto {
  @IsString() @MaxLength(4096) @IsNotEmpty() token!: string;
  @IsEnum(DevicePlatform) platform!: DevicePlatform;
}

@Controller('notifications')
@UseGuards(JwtAuthGuard)
export class NotificationsController {
  constructor(private notifications: NotificationsService) {}

  @Get()
  list(@CurrentUser() user: AuthUser) {
    return this.notifications.list(user.id);
  }

  @Patch(':id/read')
  markRead(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.notifications.markRead(user.id, id);
  }

  @Patch('read-all')
  markAllRead(@CurrentUser() user: AuthUser) {
    return this.notifications.markAllRead(user.id);
  }

  /** Called once the app has an FCM token (on login, and again whenever
   * Firebase rotates it) so push has somewhere to deliver to. */
  @Post('device-token')
  registerDevice(@CurrentUser() user: AuthUser, @Body() dto: RegisterDeviceDto) {
    return this.notifications.registerDevice(user.id, dto.token, dto.platform);
  }

  /** Called on logout so a shared/reset device stops receiving this
   * account's push after signing out. */
  @Delete('device-token')
  unregisterDevice(@CurrentUser() user: AuthUser, @Query('token') token: string) {
    return this.notifications.unregisterDevice(user.id, token);
  }
}
