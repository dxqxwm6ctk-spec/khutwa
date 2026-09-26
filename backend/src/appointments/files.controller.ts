import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Post,
  Query,
  Res,
  UploadedFile,
  UseGuards,
  UseInterceptors,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import type { Response } from 'express';
import { memoryStorage } from 'multer';
import { CurrentUser, JwtAuthGuard, type AuthUser } from '../auth/jwt-auth.guard';
import { FilesService, MAX_FILE_BYTES } from './files.service';

@Controller('appointments/:id/files')
export class FilesController {
  constructor(private files: FilesService) {}

  @Get()
  @UseGuards(JwtAuthGuard)
  list(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.files.list(id, user);
  }

  @Post()
  @UseGuards(JwtAuthGuard)
  // multer stops reading past the limit (413), so oversized uploads never
  // sit in memory.
  @UseInterceptors(FileInterceptor('file', { storage: memoryStorage(), limits: { fileSize: MAX_FILE_BYTES, files: 1 } }))
  upload(
    @CurrentUser() user: AuthUser,
    @Param('id') id: string,
    @UploadedFile() file: Express.Multer.File | undefined,
    @Body('title') title?: string,
  ) {
    return this.files.upload(id, user, file, title);
  }

  @Post(':fileId/link')
  @UseGuards(JwtAuthGuard)
  link(@CurrentUser() user: AuthUser, @Param('id') id: string, @Param('fileId') fileId: string) {
    return this.files.link(id, fileId, user);
  }

  @Delete(':fileId')
  @UseGuards(JwtAuthGuard)
  remove(@CurrentUser() user: AuthUser, @Param('id') id: string, @Param('fileId') fileId: string) {
    return this.files.remove(id, fileId, user);
  }

  /** Public, but only with a signed token from POST .../link. */
  @Get(':fileId')
  async download(
    @Param('id') id: string,
    @Param('fileId') fileId: string,
    @Query('token') token: string | undefined,
    @Res() res: Response,
  ) {
    const file = await this.files.download(id, fileId, token);
    res.setHeader('Content-Type', file.mimeType);
    res.setHeader('Content-Length', String(file.data!.length));
    res.setHeader('Content-Disposition', `inline; filename="${encodeURIComponent(file.titleEn)}"`);
    res.setHeader('Cache-Control', 'private, max-age=600');
    res.setHeader('X-Content-Type-Options', 'nosniff');
    res.end(file.data);
  }
}
