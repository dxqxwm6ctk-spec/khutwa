import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Patch,
  Post,
  UseGuards,
} from '@nestjs/common';
import { Type } from 'class-transformer';
import {
  IsBoolean,
  IsInt,
  IsLatitude,
  IsLongitude,
  IsNotEmpty,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
} from 'class-validator';
import { Role } from '@prisma/client';
import {
  CurrentUser,
  JwtAuthGuard,
  Roles,
  type AuthUser,
} from '../auth/jwt-auth.guard';
import { PatientsService } from './patients.service';

class CreateAddressDto {
  @IsString() @MaxLength(100) @IsNotEmpty() titleAr!: string;
  @IsString() @MaxLength(100) @IsNotEmpty() titleEn!: string;
  @IsString() @MaxLength(500) @IsNotEmpty() detailAr!: string;
  @IsString() @MaxLength(500) @IsNotEmpty() detailEn!: string;
  @IsOptional() @Type(() => Number) @IsLatitude() lat?: number;
  @IsOptional() @Type(() => Number) @IsLongitude() lng?: number;
  @IsOptional() @IsBoolean() isDefault?: boolean;
}

class UpdateAddressDto {
  @IsOptional() @IsString() @MaxLength(100) titleAr?: string;
  @IsOptional() @IsString() @MaxLength(100) titleEn?: string;
  @IsOptional() @IsString() @MaxLength(500) detailAr?: string;
  @IsOptional() @IsString() @MaxLength(500) detailEn?: string;
  @IsOptional() @Type(() => Number) @IsLatitude() lat?: number;
  @IsOptional() @Type(() => Number) @IsLongitude() lng?: number;
  @IsOptional() @IsBoolean() isDefault?: boolean;
}

class CreateFamilyMemberDto {
  @IsString() @MaxLength(100) @IsNotEmpty() nameAr!: string;
  @IsString() @MaxLength(100) @IsNotEmpty() nameEn!: string;
  @IsString() @MaxLength(100) @IsNotEmpty() relationAr!: string;
  @IsString() @MaxLength(100) @IsNotEmpty() relationEn!: string;
  @IsInt() @Min(0) @Max(120) @Type(() => Number) age!: number;
  @IsString() @MaxLength(10) @IsNotEmpty() initials!: string;
}

class UpdateFamilyMemberDto {
  @IsOptional() @IsString() @MaxLength(100) nameAr?: string;
  @IsOptional() @IsString() @MaxLength(100) nameEn?: string;
  @IsOptional() @IsString() @MaxLength(100) relationAr?: string;
  @IsOptional() @IsString() @MaxLength(100) relationEn?: string;
  @IsOptional() @IsInt() @Min(0) @Max(120) @Type(() => Number) age?: number;
  @IsOptional() @IsString() @MaxLength(10) initials?: string;
}

class CreateBookmarkDto {
  @IsString() @MaxLength(100) @IsNotEmpty() therapistId!: string;
}

@Controller('patients')
@UseGuards(JwtAuthGuard)
@Roles(Role.PATIENT)
export class PatientsController {
  constructor(private patients: PatientsService) {}

  // ============== Addresses ==============

  @Get('addresses')
  listAddresses(@CurrentUser() user: AuthUser) {
    return this.patients.listAddresses(user.id);
  }

  @Post('addresses')
  createAddress(@CurrentUser() user: AuthUser, @Body() dto: CreateAddressDto) {
    return this.patients.createAddress(user.id, dto);
  }

  @Patch('addresses/:id')
  updateAddress(
    @CurrentUser() user: AuthUser,
    @Param('id') id: string,
    @Body() dto: UpdateAddressDto,
  ) {
    return this.patients.updateAddress(user.id, id, dto);
  }

  @Delete('addresses/:id')
  deleteAddress(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.patients.deleteAddress(user.id, id);
  }

  // ============== Family members ==============

  @Get('family')
  listFamilyMembers(@CurrentUser() user: AuthUser) {
    return this.patients.listFamilyMembers(user.id);
  }

  @Post('family')
  createFamilyMember(@CurrentUser() user: AuthUser, @Body() dto: CreateFamilyMemberDto) {
    return this.patients.createFamilyMember(user.id, dto);
  }

  @Patch('family/:id')
  updateFamilyMember(
    @CurrentUser() user: AuthUser,
    @Param('id') id: string,
    @Body() dto: UpdateFamilyMemberDto,
  ) {
    return this.patients.updateFamilyMember(user.id, id, dto);
  }

  @Delete('family/:id')
  deleteFamilyMember(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.patients.deleteFamilyMember(user.id, id);
  }

  // ============== Bookmarks ==============

  @Get('bookmarks')
  listBookmarks(@CurrentUser() user: AuthUser) {
    return this.patients.listBookmarks(user.id);
  }

  @Post('bookmarks')
  addBookmark(@CurrentUser() user: AuthUser, @Body() dto: CreateBookmarkDto) {
    return this.patients.addBookmark(user.id, dto.therapistId);
  }

  @Delete('bookmarks/:therapistId')
  removeBookmark(@CurrentUser() user: AuthUser, @Param('therapistId') therapistId: string) {
    return this.patients.removeBookmark(user.id, therapistId);
  }
}
