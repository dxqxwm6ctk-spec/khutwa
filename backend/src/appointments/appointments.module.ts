import { Module } from '@nestjs/common';
import { AppointmentsController } from './appointments.controller';
import { AppointmentsService } from './appointments.service';
import { FilesController } from './files.controller';
import { FilesService } from './files.service';

@Module({
  controllers: [AppointmentsController, FilesController],
  providers: [AppointmentsService, FilesService],
})
export class AppointmentsModule {}
