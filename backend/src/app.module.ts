import { Module } from '@nestjs/common';
import { AdminModule } from './admin/admin.module';
import { AppointmentsModule } from './appointments/appointments.module';
import { AuthModule } from './auth/auth.module';
import { ChatModule } from './chat/chat.module';
import { PlatformConfigModule } from './config/config.module';
import { ExercisesModule } from './exercises/exercises.module';
import { NotificationsModule } from './notifications/notifications.module';
import { PatientsModule } from './patients/patients.module';
import { PayoutsModule } from './payouts/payouts.module';
import { PrismaModule } from './prisma/prisma.module';
import { TherapistsModule } from './therapists/therapists.module';

@Module({
  imports: [
    PrismaModule,
    PlatformConfigModule,
    AuthModule,
    PatientsModule,
    TherapistsModule,
    AppointmentsModule,
    ChatModule,
    NotificationsModule,
    PayoutsModule,
    ExercisesModule,
    AdminModule,
  ],
})
export class AppModule {}
