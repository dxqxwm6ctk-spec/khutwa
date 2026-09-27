import { BadRequestException, ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { AppointmentStatus, Role } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

export const MAX_FILE_BYTES = 5 * 1024 * 1024;
const MAX_FILES_PER_APPOINTMENT = 10;
export const ALLOWED_TYPES: Record<string, 'IMAGE' | 'PDF'> = {
  'image/jpeg': 'IMAGE',
  'image/png': 'IMAGE',
  'image/webp': 'IMAGE',
  'image/heic': 'IMAGE',
  'application/pdf': 'PDF',
};
export const LINK_TTL = '10m';

/** multer hands over multipart file names decoded as Latin-1, which garbles
 * Arabic names; re-read them as UTF-8 when that is what they are. */
export function uploadName(raw: string): string {
  const utf8 = Buffer.from(raw, 'latin1').toString('utf8');
  return utf8.includes('\uFFFD') ? raw : utf8;
}

/** Metadata only — never the bytes — for lists and appointment payloads. */
export const FILE_META_SELECT = {
  id: true,
  titleAr: true,
  titleEn: true,
  kind: true,
  mimeType: true,
  sizeBytes: true,
  uploadedById: true,
  createdAt: true,
} as const;

/**
 * Reports and images attached to a booking: the patient's (X-rays,
 * prescriptions) for the therapist to review, and the therapist's (a visit
 * report) once they have accepted the booking. Bytes are kept in Postgres; they're served
 * through short-lived signed links so they can open in an <img>, the browser
 * or a PDF viewer without an Authorization header.
 */
@Injectable()
export class FilesService {
  constructor(
    private prisma: PrismaService,
    private jwt: JwtService,
  ) {}

  private async appointmentFor(id: string, user: { id: string; role: Role }) {
    const a = await this.prisma.appointment.findUnique({ where: { id } });
    if (!a || (a.patientId !== user.id && a.therapistId !== user.id && user.role !== Role.ADMIN)) {
      throw new NotFoundException('Appointment not found');
    }
    return a;
  }

  async list(appointmentId: string, user: { id: string; role: Role }) {
    await this.appointmentFor(appointmentId, user);
    return this.prisma.appointmentFile.findMany({
      where: { appointmentId },
      select: FILE_META_SELECT,
      orderBy: { createdAt: 'asc' },
    });
  }

  async upload(
    appointmentId: string,
    user: { id: string; role: Role },
    file: { buffer: Buffer; mimetype: string; size: number; originalname: string } | undefined,
    title?: string,
  ) {
    const a = await this.appointmentFor(appointmentId, user);
    const isTherapist = a.therapistId === user.id;
    if (a.patientId !== user.id && !isTherapist) throw new ForbiddenException('Only the patient or the therapist can attach files');
    if (a.status === AppointmentStatus.CANCELLED || a.status === AppointmentStatus.DECLINED) {
      throw new BadRequestException('This booking is closed');
    }
    if (isTherapist && a.status === AppointmentStatus.PENDING) {
      throw new ForbiddenException('Accept the request before attaching files');
    }
    if (!file) throw new BadRequestException('Attach a file');
    const kind = ALLOWED_TYPES[file.mimetype];
    if (!kind) throw new BadRequestException('Only images (JPG, PNG, WEBP, HEIC) and PDF files are allowed');
    if (file.size > MAX_FILE_BYTES) throw new BadRequestException('Files must be 5 MB or smaller');
    const count = await this.prisma.appointmentFile.count({ where: { appointmentId } });
    if (count >= MAX_FILES_PER_APPOINTMENT) throw new BadRequestException('Up to 10 files per booking');

    const name = (title?.trim() || uploadName(file.originalname) || (kind === 'PDF' ? 'Report' : 'Photo')).slice(0, 80);
    return this.prisma.appointmentFile.create({
      data: {
        appointmentId,
        titleAr: name,
        titleEn: name,
        kind,
        data: file.buffer,
        mimeType: file.mimetype,
        sizeBytes: file.size,
        uploadedById: user.id,
      },
      select: FILE_META_SELECT,
    });
  }

  async remove(appointmentId: string, fileId: string, user: { id: string; role: Role }) {
    await this.appointmentFor(appointmentId, user);
    const { count } = await this.prisma.appointmentFile.deleteMany({
      where: { id: fileId, appointmentId, uploadedById: user.id },
    });
    if (count === 0) throw new NotFoundException('File not found');
    return { ok: true };
  }

  /** A link valid for 10 minutes that opens the file without logging in. */
  async link(appointmentId: string, fileId: string, user: { id: string; role: Role }) {
    await this.appointmentFor(appointmentId, user);
    const file = await this.prisma.appointmentFile.findFirst({
      where: { id: fileId, appointmentId, data: { not: null } },
      select: { id: true },
    });
    if (!file) throw new NotFoundException('File not found');
    const token = await this.jwt.signAsync({ typ: 'file', fid: file.id }, { expiresIn: LINK_TTL });
    return { url: `/api/appointments/${appointmentId}/files/${file.id}?token=${encodeURIComponent(token)}` };
  }

  async download(appointmentId: string, fileId: string, token: string | undefined) {
    try {
      const payload = await this.jwt.verifyAsync(token ?? '');
      if (payload.typ !== 'file' || payload.fid !== fileId) throw new Error('wrong file');
    } catch {
      throw new ForbiddenException('This link has expired — open the file again from the app');
    }
    const file = await this.prisma.appointmentFile.findFirst({ where: { id: fileId, appointmentId } });
    if (!file?.data) throw new NotFoundException('File not found');
    return file;
  }
}
