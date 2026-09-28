import { Module } from '@nestjs/common';
import { TherapistsModule } from '../therapists/therapists.module';
import { AdminController } from './admin.controller';
import { AdminService } from './admin.service';
import { InsightsService } from './insights.service';

@Module({
  imports: [TherapistsModule],
  controllers: [AdminController],
  providers: [AdminService, InsightsService],
})
export class AdminModule {}
