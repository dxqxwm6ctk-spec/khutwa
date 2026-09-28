-- AlterEnum
ALTER TYPE "AdminNotificationKind" ADD VALUE 'PHOTO_PENDING';

-- AlterTable
ALTER TABLE "TherapistProfile" ADD COLUMN     "photoUpdatedAt" TIMESTAMP(3);

-- CreateTable
CREATE TABLE "TherapistPhoto" (
    "therapistId" TEXT NOT NULL,
    "approvedData" BYTEA,
    "approvedMime" TEXT,
    "pendingData" BYTEA,
    "pendingMime" TEXT,
    "pendingAt" TIMESTAMP(3),
    "rejectNote" TEXT,
    "rejectedAt" TIMESTAMP(3),

    CONSTRAINT "TherapistPhoto_pkey" PRIMARY KEY ("therapistId")
);

-- CreateIndex
CREATE INDEX "TherapistPhoto_pendingAt_idx" ON "TherapistPhoto"("pendingAt");

-- AddForeignKey
ALTER TABLE "TherapistPhoto" ADD CONSTRAINT "TherapistPhoto_therapistId_fkey" FOREIGN KEY ("therapistId") REFERENCES "TherapistProfile"("userId") ON DELETE CASCADE ON UPDATE CASCADE;

