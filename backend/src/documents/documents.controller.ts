import { Body, Controller, Delete, Get, Param, Post, Query, Res, UploadedFile, UseGuards, UseInterceptors } from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { Role } from '@prisma/client';
import type { Response } from 'express';
import { memoryStorage } from 'multer';
import { MAX_FILE_BYTES } from '../appointments/files.service';
import { CurrentUser, JwtAuthGuard, Roles, type AuthUser } from '../auth/jwt-auth.guard';
import { DocumentsService } from './documents.service';

/** The signed-in therapist's own verification documents. */
@Controller('therapists/me/documents')
@UseGuards(JwtAuthGuard)
@Roles(Role.THERAPIST)
export class MyDocumentsController {
  constructor(private docs: DocumentsService) {}

  @Get()
  list(@CurrentUser() user: AuthUser) {
    return this.docs.list(user.id);
  }

  /** Multipart: "file" plus "kind" (LICENSE, ID, DEGREE, CLEARANCE, OTHER). */
  @Post()
  @UseInterceptors(FileInterceptor('file', { storage: memoryStorage(), limits: { fileSize: MAX_FILE_BYTES, files: 1 } }))
  upload(@CurrentUser() user: AuthUser, @UploadedFile() file: Express.Multer.File | undefined, @Body('kind') kind?: string) {
    return this.docs.upload(user.id, kind, file);
  }

  @Delete(':id')
  remove(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.docs.remove(user.id, id);
  }

  @Post(':id/link')
  link(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.docs.link(id, user.id);
  }
}

/** Admins open any therapist's documents from the verification page. */
@Controller('admin/documents')
@UseGuards(JwtAuthGuard)
@Roles(Role.ADMIN)
export class AdminDocumentsController {
  constructor(private docs: DocumentsService) {}

  @Post(':id/link')
  link(@Param('id') id: string) {
    return this.docs.link(id, null);
  }
}

@Controller('documents')
export class DocumentDownloadController {
  constructor(private docs: DocumentsService) {}

  /** Public, but only with a signed token from a .../link call. */
  @Get(':id')
  async download(@Param('id') id: string, @Query('token') token: string | undefined, @Res() res: Response) {
    const doc = await this.docs.download(id, token);
    res.setHeader('Content-Type', doc.mimeType);
    res.setHeader('Content-Length', String(doc.data.length));
    res.setHeader('Content-Disposition', `inline; filename="${encodeURIComponent(doc.name)}"`);
    res.setHeader('Cache-Control', 'private, max-age=600');
    res.setHeader('X-Content-Type-Options', 'nosniff');
    res.end(doc.data);
  }
}
