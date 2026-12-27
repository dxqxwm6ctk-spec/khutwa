import { Body, Controller, Get, Patch, Query, UseGuards } from '@nestjs/common';
import { Role } from '@prisma/client';
import { IsBoolean, IsNotEmpty, IsString, MaxLength } from 'class-validator';
import {
  AuthUser,
  CurrentUser,
  JwtAuthGuard,
  Roles,
} from '../auth/jwt-auth.guard';
import { ExercisesService } from './exercises.service';

class ToggleLogDto {
  @IsString() @MaxLength(100) @IsNotEmpty() exerciseId!: string;
  @IsBoolean() done!: boolean;
}

@Controller('exercises')
@UseGuards(JwtAuthGuard)
export class ExercisesController {
  constructor(private exercises: ExercisesService) {}

  @Get()
  list(@Query('kind') kind?: string) {
    return this.exercises.list(kind);
  }

  /// The current patient's completion log for a single day (defaults to
  /// today). Returns the exercise ids marked done, so the client can render
  /// its checklist without a second lookup.
  @Get('log')
  @Roles(Role.PATIENT)
  log(@CurrentUser() user: AuthUser, @Query('date') date?: string) {
    return this.exercises.dayLog(user.id, date);
  }

  @Patch('log')
  @Roles(Role.PATIENT)
  toggleLog(@CurrentUser() user: AuthUser, @Body() dto: ToggleLogDto) {
    return this.exercises.toggleLog(user.id, dto.exerciseId, dto.done);
  }
}
