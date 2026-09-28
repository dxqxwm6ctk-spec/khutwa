import { Module } from '@nestjs/common';
import { TherapistsModule } from '../therapists/therapists.module';
import { AdminNotificationsModule } from './admin-notifications.module';
import { AdminController } from './admin.controller';
import { AdminService } from './admin.service';
import { InsightsService } from './insights.service';

@Module({
  imports: [TherapistsModule, AdminNotificationsModule],
  controllers: [AdminController],
  providers: [AdminService, InsightsService],
})
export class AdminModule {}
