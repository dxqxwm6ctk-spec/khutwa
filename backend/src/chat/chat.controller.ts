import { Body, Controller, Get, Param, Post, Query, Res, UploadedFile, UseGuards, UseInterceptors } from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { IsNotEmpty, IsOptional, IsString, MaxLength } from 'class-validator';
import type { Response } from 'express';
import { memoryStorage } from 'multer';
import { MAX_FILE_BYTES } from '../appointments/files.service';
import { CurrentUser, JwtAuthGuard, type AuthUser } from '../auth/jwt-auth.guard';
import { ChatService } from './chat.service';

class SendMessageDto {
  @IsString() @IsNotEmpty() @MaxLength(2000) text!: string;
}

class SendFileDto {
  @IsOptional() @IsString() @MaxLength(2000) text?: string;
}

@Controller('chat')
export class ChatController {
  constructor(private chat: ChatService) {}

  @Get('thread/:otherUserId')
  @UseGuards(JwtAuthGuard)
  getThread(@CurrentUser() user: AuthUser, @Param('otherUserId') otherUserId: string) {
    return this.chat.getOrCreateThread(user, otherUserId);
  }

  @Get('presence/:otherUserId')
  @UseGuards(JwtAuthGuard)
  presence(@CurrentUser() user: AuthUser, @Param('otherUserId') otherUserId: string) {
    return this.chat.presence(user, otherUserId);
  }

  @Post('thread/:otherUserId/messages')
  @UseGuards(JwtAuthGuard)
  sendMessage(
    @CurrentUser() user: AuthUser,
    @Param('otherUserId') otherUserId: string,
    @Body() dto: SendMessageDto,
  ) {
    return this.chat.sendMessage(user, otherUserId, dto.text);
  }

  /** A photo or PDF (multipart "file"), with an optional caption. */
  @Post('thread/:otherUserId/files')
  @UseGuards(JwtAuthGuard)
  @UseInterceptors(FileInterceptor('file', { storage: memoryStorage(), limits: { fileSize: MAX_FILE_BYTES, files: 1 } }))
  sendFile(
    @CurrentUser() user: AuthUser,
    @Param('otherUserId') otherUserId: string,
    @UploadedFile() file: Express.Multer.File | undefined,
    @Body() dto: SendFileDto,
  ) {
    return this.chat.sendMessage(user, otherUserId, dto.text ?? '', file);
  }

  @Post('thread/:otherUserId/read')
  @UseGuards(JwtAuthGuard)
  markRead(@CurrentUser() user: AuthUser, @Param('otherUserId') otherUserId: string) {
    return this.chat.markRead(user, otherUserId);
  }

  @Post('attachments/:id/link')
  @UseGuards(JwtAuthGuard)
  link(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.chat.attachmentLink(user, id);
  }

  /** Public, but only with a signed token from POST .../link. */
  @Get('attachments/:id')
  async download(@Param('id') id: string, @Query('token') token: string | undefined, @Res() res: Response) {
    const file = await this.chat.downloadAttachment(id, token);
    res.setHeader('Content-Type', file.mimeType);
    res.setHeader('Content-Length', String(file.data.length));
    res.setHeader('Content-Disposition', `inline; filename="${encodeURIComponent(file.name)}"`);
    res.setHeader('Cache-Control', 'private, max-age=600');
    res.setHeader('X-Content-Type-Options', 'nosniff');
    res.end(file.data);
  }
}
