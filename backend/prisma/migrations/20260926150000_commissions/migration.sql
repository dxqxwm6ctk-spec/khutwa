-- AlterTable
ALTER TABLE "Appointment" ADD COLUMN     "commissionPct" INTEGER;

-- CreateTable
CREATE TABLE "Commission" (
    "id" TEXT NOT NULL,
    "therapistId" TEXT NOT NULL,
    "appointmentId" TEXT NOT NULL,
    "baseAmount" INTEGER NOT NULL,
    "pct" INTEGER NOT NULL,
    "amount" INTEGER NOT NULL,
    "status" "PayoutStatus" NOT NULL DEFAULT 'PENDING',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "settledAt" TIMESTAMP(3),

    CONSTRAINT "Commission_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "Commission_appointmentId_key" ON "Commission"("appointmentId");

-- CreateIndex
CREATE INDEX "Commission_therapistId_status_idx" ON "Commission"("therapistId", "status");

-- AddForeignKey
ALTER TABLE "Commission" ADD CONSTRAINT "Commission_therapistId_fkey" FOREIGN KEY ("therapistId") REFERENCES "TherapistProfile"("userId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Commission" ADD CONSTRAINT "Commission_appointmentId_fkey" FOREIGN KEY ("appointmentId") REFERENCES "Appointment"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

