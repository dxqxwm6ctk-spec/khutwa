import { Body, Controller, Delete, Get, Patch, Post, UseGuards } from '@nestjs/common';
import { Role } from '@prisma/client';
import { IsEnum, IsNotEmpty, IsOptional, IsString, Length } from 'class-validator';
import { PrismaService } from '../prisma/prisma.service';
import { AccountDeletionService } from './account-deletion.service';
import { AuthService } from './auth.service';
import { CurrentUser, JwtAuthGuard, type AuthUser } from './jwt-auth.guard';

class RequestOtpDto {
  @IsString()
  @IsNotEmpty()
  phone!: string;
}

class VerifyOtpDto {
  @IsString()
  @IsNotEmpty()
  phone!: string;

  @IsString()
  @IsNotEmpty()
  code!: string;

  @IsOptional()
  @IsString()
  name?: string;

  @IsOptional()
  @IsEnum(Role)
  role?: Role;
}

class SocialSignInDto {
  @IsString()
  @IsNotEmpty()
  idToken!: string;

  @IsOptional()
  @IsEnum(Role)
  role?: Role;
}

class PhoneLinkRequestDto {
  @IsString()
  @IsNotEmpty()
  phone!: string;
}

class PhoneLinkVerifyDto {
  @IsString()
  @IsNotEmpty()
  phone!: string;

  @IsString()
  @IsNotEmpty()
  code!: string;
}

class RefreshDto {
  @IsString()
  @IsNotEmpty()
  refreshToken!: string;
}

class LogoutDto {
  @IsString()
  @IsNotEmpty()
  refreshToken!: string;
}

class UpdateMeDto {
  @IsString()
  @Length(2, 60)
  name!: string;
}

@Controller('auth')
export class AuthController {
  constructor(
    private auth: AuthService,
    private accountDeletion: AccountDeletionService,
    private prisma: PrismaService,
  ) {}

  @Post('otp/request')
  requestOtp(@Body() dto: RequestOtpDto) {
    return this.auth.requestOtp(dto.phone);
  }

  @Post('otp/verify')
  verifyOtp(@Body() dto: VerifyOtpDto) {
    return this.auth.verifyOtp(dto.phone, dto.code, dto.name, dto.role);
  }

  /** Google or Apple, via a Firebase ID token. */
  @Post('social')
  social(@Body() dto: SocialSignInDto) {
    return this.auth.socialSignIn(dto.idToken, dto.role);
  }

  @Post('phone/request')
  @UseGuards(JwtAuthGuard)
  requestPhoneLink(@CurrentUser() user: AuthUser, @Body() dto: PhoneLinkRequestDto) {
    return this.auth.requestPhoneLink(user.id, dto.phone);
  }

  @Post('phone/verify')
  @UseGuards(JwtAuthGuard)
  verifyPhoneLink(@CurrentUser() user: AuthUser, @Body() dto: PhoneLinkVerifyDto) {
    return this.auth.verifyPhoneLink(user.id, dto.phone, dto.code);
  }

  @Post('refresh')
  refresh(@Body() dto: RefreshDto) {
    return this.auth.refresh(dto.refreshToken);
  }

  @Post('logout')
  logout(@Body() dto: LogoutDto) {
    return this.auth.logout(dto.refreshToken);
  }

  @Patch('me')
  @UseGuards(JwtAuthGuard)
  async updateMe(@CurrentUser() user: AuthUser, @Body() dto: UpdateMeDto) {
    const name = dto.name.trim();
    const parts = name.split(/\s+/).filter(Boolean);
    const initials = (parts.length > 1 ? parts[0][0] + parts[parts.length - 1][0] : parts[0].slice(0, 2)).toUpperCase();
    return this.prisma.user.update({
      where: { id: user.id },
      data: { name, avatarInitials: initials },
      select: { id: true, name: true, phone: true, role: true, avatarInitials: true },
    });
  }

  @Delete('me')
  @UseGuards(JwtAuthGuard)
  deleteMe(@CurrentUser() user: AuthUser) {
    return this.accountDeletion.deleteAccount(user.id);
  }

  @Get('me')
  @UseGuards(JwtAuthGuard)
  me(@CurrentUser() user: AuthUser) {
    return this.prisma.user.findUnique({
      where: { id: user.id },
      include: { therapistProfile: true },
    });
  }
}
