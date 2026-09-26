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
  IsInt,
  IsLatitude,
  IsLongitude,
  IsNotEmpty,
  IsOptional,
  IsString,
  Max,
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
  @IsString() @IsNotEmpty() titleAr!: string;
  @IsString() @IsNotEmpty() titleEn!: string;
  @IsString() @IsNotEmpty() detailAr!: string;
  @IsString() @IsNotEmpty() detailEn!: string;
  @IsOptional() @Type(() => Number) @IsLatitude() lat?: number;
  @IsOptional() @Type(() => Number) @IsLongitude() lng?: number;
  @IsOptional() isDefault?: boolean;
}

class UpdateAddressDto {
  @IsOptional() @IsString() titleAr?: string;
  @IsOptional() @IsString() titleEn?: string;
  @IsOptional() @IsString() detailAr?: string;
  @IsOptional() @IsString() detailEn?: string;
  @IsOptional() @Type(() => Number) @IsLatitude() lat?: number;
  @IsOptional() @Type(() => Number) @IsLongitude() lng?: number;
  @IsOptional() isDefault?: boolean;
}

class CreateFamilyMemberDto {
  @IsString() @IsNotEmpty() nameAr!: string;
  @IsString() @IsNotEmpty() nameEn!: string;
  @IsString() @IsNotEmpty() relationAr!: string;
  @IsString() @IsNotEmpty() relationEn!: string;
  @IsInt() @Min(0) @Max(120) @Type(() => Number) age!: number;
  @IsString() @IsNotEmpty() initials!: string;
}

class UpdateFamilyMemberDto {
  @IsOptional() @IsString() nameAr?: string;
  @IsOptional() @IsString() nameEn?: string;
  @IsOptional() @IsString() relationAr?: string;
  @IsOptional() @IsString() relationEn?: string;
  @IsOptional() @IsInt() @Min(0) @Max(120) @Type(() => Number) age?: number;
  @IsOptional() @IsString() initials?: string;
}

class CreateBookmarkDto {
  @IsString() @IsNotEmpty() therapistId!: string;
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
