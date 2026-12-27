import {
  AppointmentStatus,
  Gender,
  PaymentCollection,
  PrismaClient,
  Role,
  VerificationStage,
} from '@prisma/client';

const prisma = new PrismaClient();

async function seedExercises() {
  const protocolExercisesData = [
    { titleAr: 'تمدد أوتار الركبة', titleEn: 'Hamstring stretch', metaAr: '3 مجموعات × 30 ثانية', metaEn: '3 sets x 30s', kind: 'PROTOCOL', category: 'KNEE', sets: 3, holdSeconds: 30 },
    { titleAr: 'تحريك مفصل الركبة', titleEn: 'Knee mobilization', metaAr: '3 مجموعات × 10 تكرار', metaEn: '3 sets x 10 reps', kind: 'PROTOCOL', category: 'KNEE', sets: 3, reps: 10 },
    { titleAr: 'تقوية عضلات أسفل الظهر', titleEn: 'Lower back strengthening', metaAr: '3 مجموعات × 12 تكرار', metaEn: '3 sets x 12 reps', kind: 'PROTOCOL', category: 'BACK', sets: 3, reps: 12 },
    { titleAr: 'تمارين توازن', titleEn: 'Balance exercises', metaAr: '3 مجموعات × 45 ثانية', metaEn: '3 sets x 45s', kind: 'PROTOCOL', category: 'BALANCE', sets: 3, holdSeconds: 45 },
    { titleAr: 'تمدد عضلات الكتف', titleEn: 'Shoulder stretch', metaAr: '2 مجموعة × 30 ثانية', metaEn: '2 sets x 30s', kind: 'PROTOCOL', category: 'SHOULDER', sets: 2, holdSeconds: 30 },
    { titleAr: 'تمارين التنفس العميق', titleEn: 'Deep breathing exercises', metaAr: '5 دقائق', metaEn: '5 minutes', kind: 'PROTOCOL', category: 'GENERAL' },
  ];
  const homePlanExercisesData = [
    { titleAr: 'مشي يومي خفيف', titleEn: 'Daily light walking', metaAr: '15-20 دقيقة يومياً', metaEn: '15-20 min daily', kind: 'HOME_PLAN', category: 'GENERAL', timesPerDay: 1 },
    { titleAr: 'تمدد الظهر السفلي', titleEn: 'Lower back stretch', metaAr: '2 مجموعة × 30 ثانية', metaEn: '2 sets x 30s', kind: 'HOME_PLAN', category: 'BACK', sets: 2, holdSeconds: 30, timesPerDay: 2 },
    { titleAr: 'رفع الساق المستقيمة', titleEn: 'Straight leg raise', metaAr: '3 مجموعات × 10 تكرار', metaEn: '3 sets x 10 reps', kind: 'HOME_PLAN', category: 'KNEE', sets: 3, reps: 10, timesPerDay: 2 },
    { titleAr: 'تمارين كرسي للتوازن', titleEn: 'Chair balance exercises', metaAr: '2 مجموعة × 1 دقيقة', metaEn: '2 sets x 1 min', kind: 'HOME_PLAN', category: 'BALANCE', sets: 2, holdSeconds: 60, timesPerDay: 1 },
  ];
  // (The fuller home-plan library is inserted by the
  // 20260927120000_home_plan_dose_and_categories migration.)
  const exercises: { id: string }[] = [];
  for (const e of [...protocolExercisesData, ...homePlanExercisesData]) {
    const created = await prisma.exercise.create({ data: e });
    exercises.push(created);
  }

  return exercises;
}

/** "0791234567" / "+962791234567" / "791234567" -> "+962791234567". */
function jordanPhone(raw: string): string | null {
  let d = raw.replace(/\D/g, '');
  if (d.startsWith('962')) d = d.slice(3);
  if (d.startsWith('0')) d = d.slice(1);
  return /^7\d{8}$/.test(d) ? `+962${d}` : null;
}

/**
 * Runs once, on an empty database (no users yet).
 *
 * Production (NODE_ENV=production) gets only what a real launch needs: the
 * exercise library and the first admin, from ADMIN_PHONE / ADMIN_NAME. The
 * demo accounts, therapists and bookings below are for development, or for
 * a staging deploy with SEED_DEMO=true. (Service districts and the fuller
 * home-plan library come from migrations.)
 */
async function main() {
  const existing = await prisma.user.count();
  if (existing > 0) {
    console.log('Seed already applied, skipping.');
    return;
  }

  const demo = process.env.SEED_DEMO === 'true' || process.env.NODE_ENV !== 'production';
  if (!demo) {
    const phone = jordanPhone(process.env.ADMIN_PHONE ?? '');
    if (!phone) {
      // Nothing is written, so the next deploy tries again once it is set.
      console.warn('ADMIN_PHONE is not set (or not a Jordanian mobile) — set it to create the first dashboard admin.');
      return;
    }
    await seedExercises();
    await prisma.user.create({ data: { phone, name: process.env.ADMIN_NAME?.trim() || 'Admin', role: Role.ADMIN } });
    console.log(`Seed completed: admin ${phone} can sign in to the dashboard with a WhatsApp/SMS code.`);
    return;
  }

  await seedExercises();

  // ============== Admin + test patient ==============
  const admin = await prisma.user.create({
    data: { phone: '+962790000001', name: 'Admin', role: Role.ADMIN },
  });

  const patient = await prisma.user.create({
    data: { phone: '+962790000002', name: 'Patient Test', role: Role.PATIENT },
  });

  const patientAddress = await prisma.address.create({
    data: {
      userId: patient.id,
      titleAr: 'المنزل',
      titleEn: 'Home',
      detailAr: 'خلدا، شارع الجامعة الأردنية، عمارة 12',
      detailEn: 'Khalda, University of Jordan St, Building 12',
      lat: 32.0089,
      lng: 35.8531,
      isDefault: true,
    },
  });

  // ============== Therapists ==============
  const therapistsData = [
    {
      phone: '+962790000010',
      name: 'د. عمر الشريف',
      category: 'sports',
      gender: Gender.MALE,
      bioAr: 'أخصائي علاج طبيعي رياضي بخبرة 8 سنوات في إصابات الرباط الصليبي والكتف.',
      bioEn: 'Sports physiotherapist with 8 years of experience in ACL and shoulder injuries.',
      specialtyAr: 'إصابات رياضية',
      specialtyEn: 'Sports injuries',
      price: 25,
      experienceYears: 8,
      areaAr: 'خلدا',
      areaEn: 'Khalda',
      lat: 32.0089,
      lng: 35.8531,
      rating: 4.8,
      ratingCount: 62,
      sessionsCount: 340,
      verificationStage: VerificationStage.APPROVED,
      availabilityHoursAr: '9 ص - 6 م',
      availabilityHoursEn: '9 AM - 6 PM',
    },
    {
      phone: '+962790000011',
      name: 'د. رنا الحوراني',
      category: 'postop',
      gender: Gender.FEMALE,
      bioAr: 'متخصصة في إعادة التأهيل بعد العمليات الجراحية العظمية والمفاصل.',
      bioEn: 'Specialist in post-operative rehabilitation for orthopedic and joint surgeries.',
      specialtyAr: 'ما بعد الجراحة',
      specialtyEn: 'Post-operative rehab',
      price: 30,
      experienceYears: 11,
      areaAr: 'عبدون',
      areaEn: 'Abdoun',
      lat: 31.9515,
      lng: 35.8777,
      rating: 4.9,
      ratingCount: 88,
      sessionsCount: 510,
      verificationStage: VerificationStage.APPROVED,
      availabilityHoursAr: '10 ص - 7 م',
      availabilityHoursEn: '10 AM - 7 PM',
    },
    {
      phone: '+962790000012',
      name: 'د. خالد العبادي',
      category: 'neuro',
      gender: Gender.MALE,
      bioAr: 'أخصائي علاج طبيعي عصبي، يعمل مع مرضى السكتة الدماغية وإصابات الحبل الشوكي.',
      bioEn: 'Neurological physiotherapist working with stroke and spinal cord injury patients.',
      specialtyAr: 'علاج طبيعي عصبي',
      specialtyEn: 'Neurological rehab',
      price: 35,
      experienceYears: 14,
      areaAr: 'الجبيهة',
      areaEn: 'Jubeiha',
      lat: 32.0203,
      lng: 35.8722,
      rating: 5.0,
      ratingCount: 41,
      sessionsCount: 265,
      verificationStage: VerificationStage.APPROVED,
      availabilityHoursAr: '8 ص - 4 م',
      availabilityHoursEn: '8 AM - 4 PM',
    },
    {
      phone: '+962790000013',
      name: 'د. لينا قاسم',
      category: 'back',
      gender: Gender.FEMALE,
      bioAr: 'متخصصة في علاج آلام الظهر والرقبة المزمنة وتحسين وضعية الجسم.',
      bioEn: 'Specializes in chronic back and neck pain treatment and posture correction.',
      specialtyAr: 'آلام الظهر',
      specialtyEn: 'Back pain',
      price: 22,
      experienceYears: 6,
      areaAr: 'تلاع العلي',
      areaEn: 'Tla al-Ali',
      lat: 31.9899,
      lng: 35.8555,
      rating: 4.6,
      ratingCount: 29,
      sessionsCount: 150,
      verificationStage: VerificationStage.APPROVED,
      availabilityHoursAr: '11 ص - 8 م',
      availabilityHoursEn: '11 AM - 8 PM',
    },
    {
      phone: '+962790000014',
      name: 'د. مالك النجار',
      category: 'peds',
      gender: Gender.MALE,
      bioAr: 'أخصائي علاج طبيعي للأطفال، حديث التخرج ومتحمس لبناء قاعدة مرضى.',
      bioEn: 'Pediatric physiotherapist, recent graduate building a patient base.',
      specialtyAr: 'علاج طبيعي للأطفال',
      specialtyEn: 'Pediatric physiotherapy',
      price: 20,
      experienceYears: 2,
      areaAr: 'الجاردنز',
      areaEn: 'Gardens',
      lat: 31.9789,
      lng: 35.8706,
      rating: 4.5,
      ratingCount: 6,
      sessionsCount: 18,
      // Left unverified on purpose so the admin verification queue isn't empty.
      verificationStage: VerificationStage.NEW,
      availabilityHoursAr: '2 م - 9 م',
      availabilityHoursEn: '2 PM - 9 PM',
    },
  ];

  const therapists: { userId: string; name: string; price: number }[] = [];
  for (const t of therapistsData) {
    const user = await prisma.user.create({
      data: {
        phone: t.phone,
        name: t.name,
        role: Role.THERAPIST,
        therapistProfile: {
          create: {
            category: t.category,
            categories: [t.category],
            gender: t.gender,
            bioAr: t.bioAr,
            bioEn: t.bioEn,
            specialtyAr: t.specialtyAr,
            specialtyEn: t.specialtyEn,
            price: t.price,
            experienceYears: t.experienceYears,
            areaAr: t.areaAr,
            areaEn: t.areaEn,
            lat: t.lat,
            lng: t.lng,
            rating: t.rating,
            ratingCount: t.ratingCount,
            sessionsCount: t.sessionsCount,
            verificationStage: t.verificationStage,
            submittedAt: new Date(),
            availabilityHoursAr: t.availabilityHoursAr,
            availabilityHoursEn: t.availabilityHoursEn,
            licenseNumber: `JPT-${1000 + therapists.length}`,
            licenseValidUntil: new Date(Date.now() + 365 * 86400000),
            bankAccountLast4: String(1000 + therapists.length * 111).slice(-4),
            bankName: 'Arab Bank',
          },
        },
      },
    });
    therapists.push({ userId: user.id, name: t.name, price: t.price });
  }
  const approvedTherapist = therapists[0]; // د. عمر الشريف — APPROVED

  // ============== Sample appointments ==============
  // One PENDING request so the therapist's "new requests" list isn't empty.
  await prisma.appointment.create({
    data: {
      patientId: patient.id,
      therapistId: approvedTherapist.userId,
      addressId: patientAddress.id,
      scheduledAt: new Date(Date.now() + 2 * 86400000),
      fee: approvedTherapist.price,
      conditionAr: 'ألم أسفل الظهر بعد إصابة رياضية',
      conditionEn: 'Lower back pain after a sports injury',
      patientNoteAr: 'الألم يزداد عند الجلوس لفترات طويلة',
      patientNoteEn: 'Pain increases with prolonged sitting',
      requestExpiresAt: new Date(Date.now() + 15 * 60000),
      statusHistory: { create: { status: AppointmentStatus.PENDING } },
    },
  });

  // One DONE appointment with a review, so ratings/history aren't empty.
  const doneAppointment = await prisma.appointment.create({
    data: {
      patientId: patient.id,
      therapistId: approvedTherapist.userId,
      addressId: patientAddress.id,
      scheduledAt: new Date(Date.now() - 5 * 86400000),
      status: AppointmentStatus.DONE,
      fee: approvedTherapist.price,
      commissionPct: 22,
      conditionAr: 'تيبس في الرقبة',
      conditionEn: 'Neck stiffness',
      paymentCollection: PaymentCollection.CASH,
      paidAt: new Date(Date.now() - 5 * 86400000 + 3600000),
      startedAt: new Date(Date.now() - 5 * 86400000),
      elapsedSeconds: 2700,
      painScore: 3,
      sessionNoteAr: 'تحسن ملحوظ في مدى الحركة',
      sessionNoteEn: 'Noticeable improvement in range of motion',
      statusHistory: {
        create: [
          { status: AppointmentStatus.PENDING, createdAt: new Date(Date.now() - 6 * 86400000) },
          { status: AppointmentStatus.CONFIRMED, createdAt: new Date(Date.now() - 6 * 86400000 + 600000) },
          { status: AppointmentStatus.ARRIVED, createdAt: new Date(Date.now() - 5 * 86400000) },
          { status: AppointmentStatus.IN_SESSION, createdAt: new Date(Date.now() - 5 * 86400000 + 300000) },
          { status: AppointmentStatus.DONE, createdAt: new Date(Date.now() - 5 * 86400000 + 3900000) },
        ],
      },
    },
  });
  // Paid in cash to the therapist, who owes Khutwa the home-visit commission.
  await prisma.commission.create({
    data: {
      therapistId: approvedTherapist.userId,
      appointmentId: doneAppointment.id,
      baseAmount: approvedTherapist.price,
      pct: 22,
      amount: Math.round((approvedTherapist.price * 22) / 100),
    },
  });
  await prisma.review.create({
    data: {
      appointmentId: doneAppointment.id,
      therapistId: approvedTherapist.userId,
      authorId: patient.id,
      stars: 5,
      textAr: 'دكتور محترف جداً وملتزم بالمواعيد، شعرت بتحسن من أول جلسة.',
      textEn: 'Very professional and punctual, I felt better after the first session.',
    },
  });

  console.log('Seed completed.');
  console.log('');
  console.log('Login accounts (OTP flow — request an OTP for the phone, then verify with');
  console.log(`the devCode from the response, or the master code OTP_MASTER_CODE=123456):`);
  console.log(`  ADMIN:     ${admin.phone}  (${admin.name})`);
  console.log(`  PATIENT:   ${patient.phone}  (${patient.name})`);
  console.log('  THERAPISTS:');
  for (const t of therapistsData) {
    console.log(`    ${t.phone}  ${t.name}  [${t.category}, ${t.verificationStage}]`);
  }
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());
