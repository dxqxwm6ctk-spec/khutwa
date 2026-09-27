import { Module } from '@nestjs/common';
import { NotificationsController } from './notifications.controller';
import { NotificationsService } from './notifications.service';
import { WhatsappOutboxService } from './whatsapp-outbox.service';

@Module({
  controllers: [NotificationsController],
  providers: [NotificationsService, WhatsappOutboxService],
  exports: [WhatsappOutboxService],
})
export class NotificationsModule {}
