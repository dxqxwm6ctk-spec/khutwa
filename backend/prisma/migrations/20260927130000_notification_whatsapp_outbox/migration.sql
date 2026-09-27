-- AlterTable
ALTER TABLE "Notification" ADD COLUMN     "whatsappAttempts" INTEGER NOT NULL DEFAULT 0,
ADD COLUMN     "whatsappSentAt" TIMESTAMP(3);

-- CreateIndex
CREATE INDEX "Notification_whatsappSentAt_createdAt_idx" ON "Notification"("whatsappSentAt", "createdAt");

