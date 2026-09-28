import { Controller, Get, Param, Patch, UseGuards } from '@nestjs/common';
import { Role } from '@prisma/client';
import { JwtAuthGuard, Roles } from '../auth/jwt-auth.guard';
import { AdminNotificationsService } from './admin-notifications.service';

@Controller('admin/notifications')
@UseGuards(JwtAuthGuard)
@Roles(Role.ADMIN)
export class AdminNotificationsController {
  constructor(private notifications: AdminNotificationsService) {}

  @Get()
  list() {
    return this.notifications.list();
  }

  @Get('unread-count')
  unreadCount() {
    return this.notifications.unreadCount();
  }

  @Patch(':id/read')
  markRead(@Param('id') id: string) {
    return this.notifications.markRead(id);
  }

  @Patch('read-all')
  markAllRead() {
    return this.notifications.markAllRead();
  }
}
