-- Therapist applications: submitted/reviewed timestamps and the reviewer's note.
ALTER TABLE "TherapistProfile" ADD COLUMN "submittedAt" TIMESTAMP(3),
ADD COLUMN "reviewedAt" TIMESTAMP(3),
ADD COLUMN "reviewNote" TEXT;

-- Applications already in the queue (or approved) count as submitted; a
-- NEW profile with no specialty is a sign-up that never filled anything in.
UPDATE "TherapistProfile" p SET "submittedAt" = u."createdAt"
FROM "User" u
WHERE u.id = p."userId"
  AND (p."verificationStage" <> 'NEW' OR p."specialtyAr" <> '');
