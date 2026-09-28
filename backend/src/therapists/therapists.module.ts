import { Module } from '@nestjs/common';
import { AdminNotificationsModule } from '../admin/admin-notifications.module';
import { ApplicationService } from './application.service';
import { TherapistsController } from './therapists.controller';
import { TherapistsService } from './therapists.service';

@Module({
  imports: [AdminNotificationsModule],
  controllers: [TherapistsController],
  providers: [TherapistsService, ApplicationService],
  exports: [TherapistsService, ApplicationService],
})
export class TherapistsModule {}
