import { Module } from '@nestjs/common';
import { AdminModule } from './admin/admin.module';
import { AppointmentsModule } from './appointments/appointments.module';
import { AuthModule } from './auth/auth.module';
import { ChatModule } from './chat/chat.module';
import { DocumentsModule } from './documents/documents.module';
import { PhotosModule } from './photos/photos.module';
import { PlatformConfigModule } from './config/config.module';
import { ExercisesModule } from './exercises/exercises.module';
import { NotificationsModule } from './notifications/notifications.module';
import { PatientsModule } from './patients/patients.module';
import { EarningsModule } from './earnings/earnings.module';
import { PrismaModule } from './prisma/prisma.module';
import { RealtimeModule } from './realtime/realtime.module';
import { SupportModule } from './support/support.module';
import { TherapistsModule } from './therapists/therapists.module';

@Module({
  imports: [
    PrismaModule,
    RealtimeModule,
    PlatformConfigModule,
    AuthModule,
    PatientsModule,
    TherapistsModule,
    AppointmentsModule,
    ChatModule,
    DocumentsModule,
    PhotosModule,
    NotificationsModule,
    EarningsModule,
    ExercisesModule,
    AdminModule,
    SupportModule,
  ],
})
export class AppModule {}
