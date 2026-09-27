-- AlterTable
ALTER TABLE "AppointmentHomePlanItem" ADD COLUMN     "holdSeconds" INTEGER,
ADD COLUMN     "reps" INTEGER,
ADD COLUMN     "sets" INTEGER,
ADD COLUMN     "timesPerDay" INTEGER;

-- AlterTable
ALTER TABLE "Exercise" ADD COLUMN     "category" TEXT NOT NULL DEFAULT 'GENERAL',
ADD COLUMN     "holdSeconds" INTEGER,
ADD COLUMN     "reps" INTEGER,
ADD COLUMN     "sets" INTEGER,
ADD COLUMN     "timesPerDay" INTEGER;


-- Body areas and structured default doses for the seeded exercises.
UPDATE "Exercise" SET "category" = 'KNEE', "sets" = 3, "holdSeconds" = 30 WHERE "titleEn" = 'Hamstring stretch';
UPDATE "Exercise" SET "category" = 'KNEE', "sets" = 3, "reps" = 10 WHERE "titleEn" = 'Knee mobilization';
UPDATE "Exercise" SET "category" = 'BACK', "sets" = 3, "reps" = 12 WHERE "titleEn" = 'Lower back strengthening';
UPDATE "Exercise" SET "category" = 'BALANCE', "sets" = 3, "holdSeconds" = 45 WHERE "titleEn" = 'Balance exercises';
UPDATE "Exercise" SET "category" = 'SHOULDER', "sets" = 2, "holdSeconds" = 30 WHERE "titleEn" = 'Shoulder stretch';
UPDATE "Exercise" SET "category" = 'GENERAL' WHERE "titleEn" = 'Deep breathing exercises';
UPDATE "Exercise" SET "category" = 'GENERAL', "timesPerDay" = 1 WHERE "titleEn" = 'Daily light walking';
UPDATE "Exercise" SET "category" = 'BACK', "sets" = 2, "holdSeconds" = 30, "timesPerDay" = 2 WHERE "titleEn" = 'Lower back stretch';
UPDATE "Exercise" SET "category" = 'KNEE', "sets" = 3, "reps" = 10, "timesPerDay" = 2 WHERE "titleEn" = 'Straight leg raise';
UPDATE "Exercise" SET "category" = 'BALANCE', "sets" = 2, "holdSeconds" = 60, "timesPerDay" = 1 WHERE "titleEn" = 'Chair balance exercises';

-- A fuller home-plan library, so each body area has a few to choose from.
INSERT INTO "Exercise" ("id", "titleAr", "titleEn", "metaAr", "metaEn", "kind", "category", "sets", "reps", "holdSeconds", "timesPerDay")
SELECT v.* FROM (VALUES
  ('ex_hp_quad_sets', 'شدّ عضلة الفخذ الأمامية', 'Quad sets', '3 × 10 تكرار · مرتين يومياً', '3 × 10 reps · twice a day', 'HOME_PLAN', 'KNEE', 3, 10, NULL::int, 2),
  ('ex_hp_knee_ext', 'فرد الركبة جلوساً', 'Seated knee extension', '3 × 12 تكرار · مرتين يومياً', '3 × 12 reps · twice a day', 'HOME_PLAN', 'KNEE', 3, 12, NULL::int, 2),
  ('ex_hp_bridge', 'تمرين الجسر', 'Glute bridge', '3 × 10 تكرار · مرة يومياً', '3 × 10 reps · once a day', 'HOME_PLAN', 'BACK', 3, 10, NULL::int, 1),
  ('ex_hp_cat_camel', 'تمرين القطة والجمل', 'Cat-camel', '2 × 10 تكرار · مرتين يومياً', '2 × 10 reps · twice a day', 'HOME_PLAN', 'BACK', 2, 10, NULL::int, 2),
  ('ex_hp_pendulum', 'تمرين البندول للكتف', 'Shoulder pendulum', '2 × 30 ثانية · 3 مرات يومياً', '2 × 30 s · 3 times a day', 'HOME_PLAN', 'SHOULDER', 2, NULL::int, 30, 3),
  ('ex_hp_wall_slide', 'انزلاق الذراع على الحائط', 'Wall slide', '3 × 10 تكرار · مرة يومياً', '3 × 10 reps · once a day', 'HOME_PLAN', 'SHOULDER', 3, 10, NULL::int, 1),
  ('ex_hp_chin_tuck', 'سحب الذقن للخلف', 'Chin tucks', '3 × 10 تكرار · مرتين يومياً', '3 × 10 reps · twice a day', 'HOME_PLAN', 'NECK', 3, 10, NULL::int, 2),
  ('ex_hp_neck_side', 'تمدد جانبي للرقبة', 'Neck side stretch', '2 × 20 ثانية · مرتين يومياً', '2 × 20 s · twice a day', 'HOME_PLAN', 'NECK', 2, NULL::int, 20, 2),
  ('ex_hp_single_leg', 'الوقوف على قدم واحدة', 'Single-leg stand', '3 × 30 ثانية · مرة يومياً', '3 × 30 s · once a day', 'HOME_PLAN', 'BALANCE', 3, NULL::int, 30, 1)
) AS v("id", "titleAr", "titleEn", "metaAr", "metaEn", "kind", "category", "sets", "reps", "holdSeconds", "timesPerDay")
WHERE NOT EXISTS (SELECT 1 FROM "Exercise" e WHERE e."titleEn" = v."titleEn");
