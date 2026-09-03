import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

/// Normalises a date (or "today" when absent) to midnight UTC, matching the
/// `@db.Date` column so the unique [patientId, exerciseId, date] constraint
/// collapses every toggle within a day onto one row.
function dayOf(date?: string): Date {
  const d = date ? new Date(date) : new Date();
  return new Date(Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate()));
}

@Injectable()
export class ExercisesService {
  constructor(private prisma: PrismaService) {}

  list(kind?: string) {
    return this.prisma.exercise.findMany({
      where: kind ? { kind } : undefined,
    });
  }

  async dayLog(patientId: string, date?: string) {
    const day = dayOf(date);
    const rows = await this.prisma.patientExerciseLog.findMany({
      where: { patientId, date: day, done: true },
      select: { exerciseId: true },
    });
    return {
      date: day.toISOString().slice(0, 10),
      doneExerciseIds: rows.map((r) => r.exerciseId),
    };
  }

  async toggleLog(patientId: string, exerciseId: string, done: boolean) {
    const day = dayOf();
    await this.prisma.patientExerciseLog.upsert({
      where: {
        patientId_exerciseId_date: { patientId, exerciseId, date: day },
      },
      create: { patientId, exerciseId, date: day, done },
      update: { done },
    });
    return this.dayLog(patientId);
  }
}
