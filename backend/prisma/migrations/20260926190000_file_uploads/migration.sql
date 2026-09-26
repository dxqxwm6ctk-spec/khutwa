-- AlterTable
ALTER TABLE "AppointmentFile" ADD COLUMN     "data" BYTEA,
ADD COLUMN     "mimeType" TEXT NOT NULL DEFAULT '',
ADD COLUMN     "sizeBytes" INTEGER NOT NULL DEFAULT 0,
ADD COLUMN     "uploadedById" TEXT,
ALTER COLUMN "url" SET DEFAULT '';

