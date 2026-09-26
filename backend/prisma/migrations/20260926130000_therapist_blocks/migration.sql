-- CreateTable
CREATE TABLE "TherapistBlock" (
    "id" TEXT NOT NULL,
    "therapistId" TEXT NOT NULL,
    "start" TIMESTAMP(3) NOT NULL,
    "end" TIMESTAMP(3) NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "TherapistBlock_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "TherapistBlock_therapistId_start_idx" ON "TherapistBlock"("therapistId", "start");

-- AddForeignKey
ALTER TABLE "TherapistBlock" ADD CONSTRAINT "TherapistBlock_therapistId_fkey" FOREIGN KEY ("therapistId") REFERENCES "TherapistProfile"("userId") ON DELETE CASCADE ON UPDATE CASCADE;

