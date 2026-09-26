-- AlterTable
ALTER TABLE "Appointment" ADD COLUMN     "carriedLateFees" INTEGER NOT NULL DEFAULT 0,
ADD COLUMN     "lateCancelFee" INTEGER NOT NULL DEFAULT 0,
ADD COLUMN     "lateFeeSettledById" TEXT,
ADD COLUMN     "reassignedFromId" TEXT;

-- AlterTable
ALTER TABLE "Commission" ADD COLUMN     "lateFees" INTEGER NOT NULL DEFAULT 0;

