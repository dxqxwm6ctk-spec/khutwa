-- CreateTable
CREATE TABLE "ServiceZone" (
    "id" TEXT NOT NULL,
    "nameAr" TEXT NOT NULL,
    "nameEn" TEXT NOT NULL,
    "active" BOOLEAN NOT NULL DEFAULT true,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "ServiceZone_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "ServiceZone_nameAr_key" ON "ServiceZone"("nameAr");


-- Start with the districts the dashboard listed; the first six active.
INSERT INTO "ServiceZone" ("id", "nameAr", "nameEn", "active", "sortOrder") VALUES
  ('zone_khalda', 'خلدا', 'Khalda', true, 0),
  ('zone_abdoun', 'عبدون', 'Abdoun', true, 1),
  ('zone_jubeiha', 'الجبيهة', 'Jubeiha', true, 2),
  ('zone_rabieh', 'الرابية', 'Rabieh', true, 3),
  ('zone_tlaa', 'تلاع العلي', 'Tla'' Al-Ali', true, 4),
  ('zone_marka', 'ماركا', 'Marka', true, 5),
  ('zone_tabarbour', 'طبربور', 'Tabarbour', false, 6),
  ('zone_sahab', 'سحاب', 'Sahab', false, 7)
ON CONFLICT ("nameAr") DO NOTHING;
