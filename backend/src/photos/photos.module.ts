import { Module } from '@nestjs/common';
import { AdminNotificationsModule } from '../admin/admin-notifications.module';
import { AdminPhotosController, MyPhotoController, PhotoLinkController, PublicPhotoController } from './photos.controller';
import { PhotosService } from './photos.service';

@Module({
  imports: [AdminNotificationsModule],
  controllers: [MyPhotoController, PublicPhotoController, AdminPhotosController, PhotoLinkController],
  providers: [PhotosService],
})
export class PhotosModule {}
