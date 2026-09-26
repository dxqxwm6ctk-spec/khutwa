-- AlterTable
ALTER TABLE "Appointment" ADD COLUMN     "therapistLat" DOUBLE PRECISION,
ADD COLUMN     "therapistLng" DOUBLE PRECISION,
ADD COLUMN     "therapistLocatedAt" TIMESTAMP(3);
