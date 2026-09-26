-- Clear any addressId that doesn't point at a real address, so the new
-- foreign key can be added to an existing database.
UPDATE "Appointment" SET "addressId" = NULL
WHERE "addressId" IS NOT NULL
  AND "addressId" NOT IN (SELECT "id" FROM "Address");

-- AddForeignKey
ALTER TABLE "Appointment" ADD CONSTRAINT "Appointment_addressId_fkey" FOREIGN KEY ("addressId") REFERENCES "Address"("id") ON DELETE SET NULL ON UPDATE CASCADE;
