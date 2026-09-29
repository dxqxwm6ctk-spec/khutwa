-- AlterEnum
ALTER TYPE "PayoutStatus" ADD VALUE 'WAIVED';

-- AlterTable
ALTER TABLE "TherapistProfile" ADD COLUMN     "commissionPctOverride" INTEGER,
ADD COLUMN     "suspendReason" TEXT,
ADD COLUMN     "suspendedAt" TIMESTAMP(3);

-- AlterTable
ALTER TABLE "Commission" ADD COLUMN     "note" TEXT;

