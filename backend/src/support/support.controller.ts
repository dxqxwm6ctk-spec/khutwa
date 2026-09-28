import { Body, Controller, Get, Param, Patch, Post, Query, UseGuards } from '@nestjs/common';
import { Role, SupportThreadStatus } from '@prisma/client';
import { IsNotEmpty, IsOptional, IsString, MaxLength } from 'class-validator';
import { CurrentUser, JwtAuthGuard, Roles, type AuthUser } from '../auth/jwt-auth.guard';
import { SupportService } from './support.service';

class SendMessageDto {
  @IsString() @IsNotEmpty() @MaxLength(2000) text!: string;
}

@Controller('support')
@UseGuards(JwtAuthGuard)
export class SupportController {
  constructor(private support: SupportService) {}

  /** The caller's current or most recent conversation, or null if they've
   * never started one. */
  @Get('thread')
  myThread(@CurrentUser() user: AuthUser) {
    return this.support.myThread(user);
  }

  @Post('thread')
  startThread(@CurrentUser() user: AuthUser) {
    return this.support.startThread(user);
  }

  @Post('thread/:id/messages')
  sendMessage(@CurrentUser() user: AuthUser, @Param('id') id: string, @Body() dto: SendMessageDto) {
    return this.support.sendMessage(user, id, dto.text);
  }

  // ----- admin -----

  @Get('threads')
  @Roles(Role.ADMIN)
  listThreads(@Query('status') status?: string) {
    const parsed = status === 'PENDING' || status === 'ACTIVE' || status === 'CLOSED' ? (status as SupportThreadStatus) : undefined;
    return this.support.listThreads(parsed);
  }

  @Get('threads/:id')
  @Roles(Role.ADMIN)
  getThread(@Param('id') id: string) {
    return this.support.getThread(id);
  }

  @Patch('threads/:id/accept')
  @Roles(Role.ADMIN)
  accept(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.support.accept(id, user.id);
  }

  @Post('threads/:id/messages')
  @Roles(Role.ADMIN)
  sendAdminMessage(@CurrentUser() user: AuthUser, @Param('id') id: string, @Body() dto: SendMessageDto) {
    return this.support.sendAdminMessage(id, user.id, dto.text);
  }

  @Patch('threads/:id/close')
  @Roles(Role.ADMIN)
  close(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.support.close(id, user.id);
  }
}
