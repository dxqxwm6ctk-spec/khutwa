-- CreateTable
CREATE TABLE "TherapistDocument" (
    "id" TEXT NOT NULL,
    "therapistId" TEXT NOT NULL,
    "kind" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "mimeType" TEXT NOT NULL,
    "sizeBytes" INTEGER NOT NULL,
    "data" BYTEA NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "TherapistDocument_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "TherapistDocument_therapistId_idx" ON "TherapistDocument"("therapistId");

-- AddForeignKey
ALTER TABLE "TherapistDocument" ADD CONSTRAINT "TherapistDocument_therapistId_fkey" FOREIGN KEY ("therapistId") REFERENCES "TherapistProfile"("userId") ON DELETE CASCADE ON UPDATE CASCADE;

