import { BadRequestException, ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { VerificationStage } from '@prisma/client';
import { ALLOWED_TYPES, LINK_TTL, MAX_FILE_BYTES, uploadName } from '../appointments/files.service';
import { PrismaService } from '../prisma/prisma.service';

export const DOCUMENT_KINDS = ['LICENSE', 'ID', 'DEGREE', 'CLEARANCE', 'OTHER'] as const;
export type DocumentKind = (typeof DOCUMENT_KINDS)[number];
const MAX_DOCUMENTS = 12;

/** Metadata only — never the bytes. */
export const DOCUMENT_META_SELECT = { id: true, kind: true, name: true, mimeType: true, sizeBytes: true, createdAt: true } as const;

type UploadedFile = { buffer: Buffer; mimetype: string; size: number; originalname: string };

/**
 * Verification papers a therapist uploads (licence, ID, degree, clearance).
 * Only the therapist and admins can see them, through 10-minute signed links.
 */
@Injectable()
export class DocumentsService {
  constructor(
    private prisma: PrismaService,
    private jwt: JwtService,
  ) {}

  list(therapistId: string) {
    return this.prisma.therapistDocument.findMany({
      where: { therapistId },
      select: DOCUMENT_META_SELECT,
      orderBy: { createdAt: 'asc' },
    });
  }

  /** Adds a document. An application marked "documents missing" goes back
   * to review once the therapist uploads something new. */
  async upload(therapistId: string, kind: string | undefined, file: UploadedFile | undefined) {
    if (!DOCUMENT_KINDS.includes(kind as DocumentKind)) throw new BadRequestException(`kind must be one of ${DOCUMENT_KINDS.join(', ')}`);
    if (!file) throw new BadRequestException('Attach a file');
    if (!ALLOWED_TYPES[file.mimetype]) throw new BadRequestException('Only images (JPG, PNG, WEBP, HEIC) and PDF files are allowed');
    if (file.size > MAX_FILE_BYTES) throw new BadRequestException('Files must be 5 MB or smaller');
    const profile = await this.prisma.therapistProfile.findUnique({ where: { userId: therapistId }, select: { verificationStage: true } });
    if (!profile) throw new NotFoundException('Therapist profile not found');
    if ((await this.prisma.therapistDocument.count({ where: { therapistId } })) >= MAX_DOCUMENTS) {
      throw new BadRequestException(`Up to ${MAX_DOCUMENTS} documents`);
    }
    const doc = await this.prisma.therapistDocument.create({
      data: {
        therapistId,
        kind: kind as DocumentKind,
        name: (uploadName(file.originalname) || kind!.toLowerCase()).slice(0, 80),
        mimeType: file.mimetype,
        sizeBytes: file.size,
        data: file.buffer,
      },
      select: DOCUMENT_META_SELECT,
    });
    if (profile.verificationStage === VerificationStage.DOCS_MISSING) {
      await this.prisma.therapistProfile.update({ where: { userId: therapistId }, data: { verificationStage: VerificationStage.REVIEW } });
    }
    return doc;
  }

  async remove(therapistId: string, id: string) {
    const { count } = await this.prisma.therapistDocument.deleteMany({ where: { id, therapistId } });
    if (count === 0) throw new NotFoundException('Document not found');
    return { ok: true };
  }

  /** A signed link for [id]; [therapistId] limits it to the owner (null for admins). */
  async link(id: string, therapistId: string | null) {
    const doc = await this.prisma.therapistDocument.findFirst({
      where: { id, ...(therapistId ? { therapistId } : {}) },
      select: { id: true },
    });
    if (!doc) throw new NotFoundException('Document not found');
    const token = await this.jwt.signAsync({ typ: 'doc', fid: doc.id }, { expiresIn: LINK_TTL });
    return { url: `/api/documents/${doc.id}?token=${encodeURIComponent(token)}` };
  }

  async download(id: string, token: string | undefined) {
    try {
      const payload = await this.jwt.verifyAsync(token ?? '');
      if (payload.typ !== 'doc' || payload.fid !== id) throw new Error('wrong file');
    } catch {
      throw new ForbiddenException('This link has expired — open the document again');
    }
    const doc = await this.prisma.therapistDocument.findUnique({ where: { id } });
    if (!doc) throw new NotFoundException('Document not found');
    return doc;
  }
}
