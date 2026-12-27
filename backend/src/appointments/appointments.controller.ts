import {
  Body,
  Controller,
  Get,
  Param,
  Patch,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common';
import { PaymentCollection, PaymentMethodType, Role, SessionMode } from '@prisma/client';
import { Type } from 'class-transformer';
import {
  ArrayMaxSize,
  IsArray,
  IsBoolean,
  IsEnum,
  IsIn,
  IsInt,
  IsISO8601,
  IsLatitude,
  IsLongitude,
  IsNotEmpty,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
  ValidateNested,
} from 'class-validator';
import {
  CurrentUser,
  JwtAuthGuard,
  Roles,
  type AuthUser,
} from '../auth/jwt-auth.guard';
import { AppointmentsService } from './appointments.service';

// Patients pay the therapist in cash after the session; there is no payment
// gateway yet. Add CARD/CLIQ (and APP collection) here once one is wired up.
const ACCEPTED_PAYMENT_METHODS: PaymentMethodType[] = [PaymentMethodType.CASH];
const ACCEPTED_COLLECTIONS: PaymentCollection[] = [PaymentCollection.CASH];

class CreateAppointmentDto {
  @IsString() @MaxLength(100) @IsNotEmpty() therapistId!: string;
  @IsOptional() @IsString() @MaxLength(100) familyMemberId?: string;
  @IsOptional() @IsString() @MaxLength(100) addressId?: string;
  @IsOptional() @IsEnum(SessionMode) mode?: SessionMode;
  @IsISO8601() scheduledAt!: string;
  @IsOptional() @IsInt() @Min(15) @Max(180) @Type(() => Number) durationMinutes?: number;
  @IsString() @MaxLength(1000) @IsNotEmpty() conditionAr!: string;
  @IsString() @MaxLength(1000) @IsNotEmpty() conditionEn!: string;
  @IsOptional() @IsString() @MaxLength(2000) patientNoteAr?: string;
  @IsOptional() @IsString() @MaxLength(2000) patientNoteEn?: string;
  @IsOptional()
  @IsIn(ACCEPTED_PAYMENT_METHODS, { message: 'Only cash payment is available for now' })
  paymentMethod?: PaymentMethodType;
  /** Required (true) when booking a practitioner not licensed by the
   * Ministry of Health — see AppointmentsService.create. */
  @IsOptional() @IsBoolean() acceptedUnlicensedDisclaimer?: boolean;
}

class ExerciseCheckDto {
  @IsString() @MaxLength(100) @IsNotEmpty() exerciseId!: string;
  @IsBoolean() done!: boolean;
}

class SessionUpdateDto {
  @IsOptional()
  @IsArray()
  @ArrayMaxSize(100)
  @ValidateNested({ each: true })
  @Type(() => ExerciseCheckDto)
  exerciseChecks?: ExerciseCheckDto[];

  @IsOptional() @IsInt() @Min(0) @Max(10) @Type(() => Number) painScore?: number;
  @IsOptional() @IsString() @MaxLength(5000) sessionNoteAr?: string;
  @IsOptional() @IsString() @MaxLength(5000) sessionNoteEn?: string;
  @IsOptional() @IsInt() @Min(0) @Max(86400) @Type(() => Number) elapsedSeconds?: number;
}

/** The therapist's dose for one home-plan exercise. */
class HomePlanDoseDto {
  @IsString() @MaxLength(100) @IsNotEmpty() exerciseId!: string;
  @IsOptional() @IsInt() @Min(1) @Max(10) sets?: number;
  @IsOptional() @IsInt() @Min(1) @Max(50) reps?: number;
  @IsOptional() @IsInt() @Min(5) @Max(600) holdSeconds?: number;
  @IsOptional() @IsInt() @Min(1) @Max(5) timesPerDay?: number;
}

class WrapUpDto {
  // May be empty: a therapist can close a visit without assigning homework.
  @IsArray()
  @ArrayMaxSize(100)
  @IsString({ each: true })
  @MaxLength(100, { each: true })
  homePlanSelected!: string[];

  /** Optional per-exercise doses; exercises without one keep the library default. */
  @IsOptional()
  @IsArray()
  @ArrayMaxSize(100)
  @ValidateNested({ each: true })
  @Type(() => HomePlanDoseDto)
  homePlanDoses?: HomePlanDoseDto[];

  @IsIn(ACCEPTED_COLLECTIONS, { message: 'Only cash collection is available for now' })
  paymentCollection!: PaymentCollection;
}

class RescheduleDto {
  @IsISO8601() scheduledAt!: string;
}

class LocationDto {
  @Type(() => Number) @IsLatitude() lat!: number;
  @Type(() => Number) @IsLongitude() lng!: number;
}

class ReviewDto {
  @IsInt() @Min(1) @Max(5) @Type(() => Number) stars!: number;
  @IsString() @MaxLength(2000) @IsNotEmpty() textAr!: string;
  @IsString() @MaxLength(2000) @IsNotEmpty() textEn!: string;
}

@Controller('appointments')
@UseGuards(JwtAuthGuard)
export class AppointmentsController {
  constructor(private appointments: AppointmentsService) {}

  @Post()
  @Roles(Role.PATIENT)
  create(@CurrentUser() user: AuthUser, @Body() dto: CreateAppointmentDto) {
    return this.appointments.create(user.id, dto);
  }

  /** Unpaid late-cancellation fees that the patient's next visit will
   * include (shown on the booking summary before they confirm). */
  @Get('late-fees')
  @Roles(Role.PATIENT)
  lateFees(@CurrentUser() user: AuthUser) {
    return this.appointments.outstandingLateFees(user.id);
  }

  @Get('mine')
  @Roles(Role.PATIENT)
  mine(@CurrentUser() user: AuthUser, @Query('tab') tab?: 'upcoming' | 'past') {
    return this.appointments.myAppointments(user.id, tab === 'past' ? 'past' : 'upcoming');
  }

  @Get('therapist/today')
  @Roles(Role.THERAPIST)
  therapistToday(
    @CurrentUser() user: AuthUser,
    @Query('from') from?: string,
    @Query('to') to?: string,
  ) {
    return this.appointments.therapistToday(user.id, { from, to });
  }

  @Get('therapist/agenda')
  @Roles(Role.THERAPIST)
  therapistAgenda(
    @CurrentUser() user: AuthUser,
    @Query('date') date?: string,
    @Query('from') from?: string,
    @Query('to') to?: string,
  ) {
    return this.appointments.therapistAgenda(user.id, { date, from, to });
  }

  @Get(':id')
  one(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.appointments.getForUser(id, user);
  }

  @Patch(':id/accept')
  @Roles(Role.THERAPIST)
  accept(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.appointments.accept(id, user.id);
  }

  @Patch(':id/decline')
  @Roles(Role.THERAPIST)
  decline(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.appointments.decline(id, user.id);
  }

  @Patch(':id/en-route')
  @Roles(Role.THERAPIST)
  enRoute(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.appointments.markEnRoute(id, user.id);
  }

  @Post(':id/location')
  @Roles(Role.THERAPIST)
  location(@CurrentUser() user: AuthUser, @Param('id') id: string, @Body() dto: LocationDto) {
    return this.appointments.reportLocation(id, user.id, dto.lat, dto.lng);
  }

  @Patch(':id/arrived')
  @Roles(Role.THERAPIST)
  arrived(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.appointments.markArrived(id, user.id);
  }

  @Patch(':id/start-session')
  @Roles(Role.THERAPIST)
  startSession(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.appointments.startSession(id, user.id);
  }

  @Patch(':id/session')
  @Roles(Role.THERAPIST)
  updateSession(
    @CurrentUser() user: AuthUser,
    @Param('id') id: string,
    @Body() dto: SessionUpdateDto,
  ) {
    return this.appointments.updateSession(id, user.id, dto);
  }

  @Patch(':id/wrap-up')
  @Roles(Role.THERAPIST)
  wrapUp(@CurrentUser() user: AuthUser, @Param('id') id: string, @Body() dto: WrapUpDto) {
    return this.appointments.wrapUp(id, user.id, dto);
  }

  @Patch(':id/reschedule')
  reschedule(@CurrentUser() user: AuthUser, @Param('id') id: string, @Body() dto: RescheduleDto) {
    return this.appointments.reschedule(id, user, dto.scheduledAt);
  }

  @Patch(':id/cancel')
  @Roles(Role.PATIENT)
  cancel(@CurrentUser() user: AuthUser, @Param('id') id: string) {
    return this.appointments.cancel(id, user.id);
  }

  @Post(':id/review')
  @Roles(Role.PATIENT)
  review(@CurrentUser() user: AuthUser, @Param('id') id: string, @Body() dto: ReviewDto) {
    return this.appointments.addReview(id, user.id, dto.stars, dto.textAr, dto.textEn);
  }
}
