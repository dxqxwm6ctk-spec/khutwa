import { Body, Controller, Get, Param, Post, UseGuards } from '@nestjs/common';
import { IsNotEmpty, IsString, MaxLength } from 'class-validator';
import { CurrentUser, JwtAuthGuard, type AuthUser } from '../auth/jwt-auth.guard';
import { ChatService } from './chat.service';

class SendMessageDto {
  @IsString() @IsNotEmpty() @MaxLength(2000) text!: string;
}

@Controller('chat')
@UseGuards(JwtAuthGuard)
export class ChatController {
  constructor(private chat: ChatService) {}

  @Get('thread/:otherUserId')
  getThread(@CurrentUser() user: AuthUser, @Param('otherUserId') otherUserId: string) {
    return this.chat.getOrCreateThread(user, otherUserId);
  }

  @Get('presence/:otherUserId')
  presence(@CurrentUser() user: AuthUser, @Param('otherUserId') otherUserId: string) {
    return this.chat.presence(user, otherUserId);
  }

  @Post('thread/:otherUserId/messages')
  sendMessage(
    @CurrentUser() user: AuthUser,
    @Param('otherUserId') otherUserId: string,
    @Body() dto: SendMessageDto,
  ) {
    return this.chat.sendMessage(user, otherUserId, dto.text);
  }
}
