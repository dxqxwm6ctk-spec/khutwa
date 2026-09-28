import { Module } from '@nestjs/common';
import { NotificationsController } from './notifications.controller';
import { NotificationsService } from './notifications.service';
import { PushOutboxService } from './push-outbox.service';
import { PushService } from './push.service';
import { WhatsappOutboxService } from './whatsapp-outbox.service';

@Module({
  controllers: [NotificationsController],
  providers: [NotificationsService, WhatsappOutboxService, PushService, PushOutboxService],
  exports: [WhatsappOutboxService, PushService, NotificationsService],
})
export class NotificationsModule {}
