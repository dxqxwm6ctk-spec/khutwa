-- AlterTable
ALTER TABLE "TherapistProfile" ADD COLUMN     "categories" TEXT[] DEFAULT ARRAY[]::TEXT[],
ADD COLUMN     "isStudent" BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN     "university" TEXT;


-- Existing therapists offer their one category.
UPDATE "TherapistProfile" SET "categories" = ARRAY["category"];
