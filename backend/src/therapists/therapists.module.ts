import { Module } from '@nestjs/common';
import { ApplicationService } from './application.service';
import { TherapistsController } from './therapists.controller';
import { TherapistsService } from './therapists.service';

@Module({
  controllers: [TherapistsController],
  providers: [TherapistsService, ApplicationService],
  exports: [TherapistsService, ApplicationService],
})
export class TherapistsModule {}
