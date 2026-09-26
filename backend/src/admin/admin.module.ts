import { Module } from '@nestjs/common';
import { AdminController } from './admin.controller';
import { AdminService } from './admin.service';
import { InsightsService } from './insights.service';

@Module({
  controllers: [AdminController],
  providers: [AdminService, InsightsService],
})
export class AdminModule {}
