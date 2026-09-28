import { Body, Controller, Get, Param, Post, Query, Res, UploadedFile, UseGuards, UseInterceptors } from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { Role } from '@prisma/client';
import { IsString, Length } from 'class-validator';
import type { Response } from 'express';
import { memoryStorage } from 'multer';
import { CurrentUser, JwtAuthGuard, Roles, type AuthUser } from '../auth/jwt-auth.guard';
import { MAX_PHOTO_BYTES, PhotosService } from './photos.service';

class RejectPhotoDto {
  @IsString() @Length(3, 300) note!: string;
}

function sendImage(res: Response, img: { data: Uint8Array; mime: string }, cache: string) {
  res.setHeader('Content-Type', img.mime);
  res.setHeader('Cache-Control', cache);
  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.end(Buffer.from(img.data));
}

/** The signed-in therapist's own photo: upload, status, and the pending one. */
@Controller('therapists/me/photo')
@UseGuards(JwtAuthGuard)
@Roles(Role.THERAPIST)
export class MyPhotoController {
  constructor(private photos: PhotosService) {}

  /** Multipart "file" (JPG/PNG/WEBP, up to 5 MB). */
  @Post()
  @UseInterceptors(FileInterceptor('file', { storage: memoryStorage(), limits: { fileSize: MAX_PHOTO_BYTES, files: 1 } }))
  upload(@CurrentUser() user: AuthUser, @UploadedFile() file: Express.Multer.File | undefined) {
    return this.photos.upload(user.id, file);
  }

  @Get('status')
  status(@CurrentUser() user: AuthUser) {
    return this.photos.status(user.id);
  }

  @Get('pending')
  async pending(@CurrentUser() user: AuthUser, @Res() res: Response) {
    sendImage(res, await this.photos.pendingImage(user.id), 'private, no-store');
  }
}

/** Published photos, public like the rest of a therapist's profile. The URL
 * carries `?v=<photoUpdatedAt>`, so each version can be cached for good. */
@Controller('therapists')
export class PublicPhotoController {
  constructor(private photos: PhotosService) {}

  @Get(':id/photo')
  async photo(@Param('id') id: string, @Res() res: Response) {
    sendImage(res, await this.photos.approvedImage(id), 'public, max-age=31536000, immutable');
  }
}

@Controller('admin/photos')
@UseGuards(JwtAuthGuard)
@Roles(Role.ADMIN)
export class AdminPhotosController {
  constructor(private photos: PhotosService) {}

  @Get()
  pending() {
    return this.photos.listPending();
  }

  @Post(':therapistId/link')
  link(@Param('therapistId') therapistId: string) {
    return this.photos.link(therapistId);
  }

  @Post(':therapistId/approve')
  approve(@Param('therapistId') therapistId: string) {
    return this.photos.approve(therapistId);
  }

  @Post(':therapistId/reject')
  reject(@Param('therapistId') therapistId: string, @Body() dto: RejectPhotoDto) {
    return this.photos.reject(therapistId, dto.note);
  }
}

/** Opens a pending photo from a signed link (see PhotosService.link). */
@Controller('photos')
export class PhotoLinkController {
  constructor(private photos: PhotosService) {}

  @Get('pending/:therapistId')
  async pending(@Param('therapistId') therapistId: string, @Query('token') token: string | undefined, @Res() res: Response) {
    sendImage(res, await this.photos.pendingImageByLink(therapistId, token), 'private, no-store');
  }
}
