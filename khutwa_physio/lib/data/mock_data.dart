import '../models/address.dart';
import '../models/agenda_entry.dart';
import '../models/bi.dart';
import '../models/booking.dart';
import '../models/chat_message.dart';
import '../models/exercise.dart';
import '../models/family_member.dart';
import '../models/notification.dart';
import '../models/payment_method.dart';
import '../models/payment_record.dart';
import '../models/protocol_item.dart';
import '../models/provider.dart';
import '../models/provider_notification.dart';
import '../models/review.dart';
import '../models/visit.dart';
import '../models/visit_request.dart';

/// All mock/in-memory data for the app. Nothing here talks to a backend.
class MockData {
  MockData._();

  static const providers = <Provider>[
    Provider(
      id: '0',
      category: 'sports',
      gender: 'f',
      rating: 4.9,
      reviewCount: 214,
      price: 35,
      distanceKm: 1.8,
      experienceYears: 9,
      sessionsCount: 640,
      initials: Bi('لي', 'LH'),
      name: Bi('د. ليان الحداد', 'Dr. Lian Al-Haddad'),
      spec: Bi('أخصائية إصابات رياضية', 'Sports Injury Specialist'),
      area: Bi('عبدون', 'Abdoun'),
      next: Bi('اليوم', 'Today'),
      bio: Bi(
        'أخصائية علاج طبيعي بخبرة تسع سنوات في إصابات الرياضيين وإعادة التأهيل بعد إصابات الركبة والرباط الصليبي.',
        'Physiotherapist with 9 years of experience treating athletic injuries and post-ACL knee rehabilitation.',
      ),
      tags: [
        Bi('الركبة', 'Knee'),
        Bi('الرباط الصليبي', 'ACL'),
        Bi('إصابات رياضية', 'Sports injury'),
      ],
    ),
    Provider(
      id: '1',
      category: 'postop',
      gender: 'm',
      rating: 4.7,
      reviewCount: 158,
      price: 30,
      distanceKm: 3.4,
      experienceYears: 12,
      sessionsCount: 900,
      initials: Bi('عم', 'OM'),
      name: Bi('د. عمر مراد', 'Dr. Omar Murad'),
      spec: Bi('أخصائي تأهيل ما بعد الجراحة', 'Post-Op Rehab Specialist'),
      area: Bi('الصويفية', 'Sweifieh'),
      next: Bi('غدًا', 'Tomorrow'),
      bio: Bi(
        'متخصص في إعادة التأهيل بعد العمليات الجراحية للمفاصل والعمود الفقري بخبرة تمتد اثني عشر عامًا.',
        'Specialist in post-surgical rehabilitation for joint and spine procedures, with 12 years of experience.',
      ),
      tags: [
        Bi('ما بعد الجراحة', 'Post-surgical'),
        Bi('استبدال المفصل', 'Joint replacement'),
        Bi('العمود الفقري', 'Spine'),
      ],
    ),
    Provider(
      id: '2',
      category: 'neuro',
      gender: 'm',
      rating: 4.6,
      reviewCount: 96,
      price: 40,
      distanceKm: 5.1,
      experienceYears: 15,
      sessionsCount: 780,
      initials: Bi('يس', 'YS'),
      name: Bi('د. يوسف سالم', 'Dr. Yousef Salem'),
      spec: Bi('أخصائي أعصاب وعلاج السكتة الدماغية', 'Neuro & Stroke Rehab Specialist'),
      area: Bi('خلدا', 'Khalda'),
      next: Bi('الخميس', 'Thursday'),
      bio: Bi(
        'خبرة خمسة عشر عامًا في تأهيل مرضى السكتة الدماغية وإصابات الجهاز العصبي وآلام الظهر المزمنة.',
        '15 years of experience rehabilitating stroke patients, neurological conditions, and chronic back pain.',
      ),
      tags: [
        Bi('السكتة الدماغية', 'Stroke'),
        Bi('آلام الظهر', 'Back pain'),
        Bi('الأعصاب', 'Neurological'),
      ],
    ),
    Provider(
      id: '3',
      category: 'back',
      gender: 'f',
      rating: 4.8,
      reviewCount: 132,
      price: 28,
      distanceKm: 2.3,
      experienceYears: 6,
      sessionsCount: 410,
      initials: Bi('رط', 'RT'),
      name: Bi('د. رنا الطويل', 'Dr. Rana Al-Tawil'),
      spec: Bi('أخصائية آلام الظهر والرقبة', 'Back & Neck Pain Specialist'),
      area: Bi('دابوق', 'Dabouq'),
      next: Bi('السبت', 'Saturday'),
      bio: Bi(
        'أخصائية علاج طبيعي تركز على آلام أسفل الظهر والانزلاق الغضروفي والوضعية السليمة.',
        'Physiotherapist focused on lower back pain, herniated discs, and postural correction.',
      ),
      tags: [
        Bi('انزلاق غضروفي', 'Herniated disc'),
        Bi('آلام الرقبة', 'Neck pain'),
        Bi('الوضعية', 'Posture'),
      ],
    ),
    Provider(
      id: '4',
      category: 'peds',
      gender: 'f',
      rating: 4.9,
      reviewCount: 74,
      price: 32,
      distanceKm: 4.0,
      experienceYears: 5,
      sessionsCount: 260,
      initials: Bi('نق', 'NQ'),
      name: Bi('د. نور القرعان', 'Dr. Noor Al-Qur\'an'),
      spec: Bi('أخصائية علاج طبيعي للأطفال', 'Pediatric Physiotherapy Specialist'),
      area: Bi('جبل عمّان', 'Jabal Amman'),
      next: Bi('الأحد', 'Sunday'),
      bio: Bi(
        'متخصصة في تطور الحركة عند الأطفال والتأهيل بعد الإصابات الخفيفة لدى الفئة العمرية الصغيرة.',
        'Specializes in pediatric motor development and gentle rehabilitation for younger patients.',
      ),
      tags: [
        Bi('أطفال', 'Pediatric'),
        Bi('تطور الحركة', 'Motor development'),
      ],
    ),
  ];

  static Provider providerById(String id) => providers.firstWhere((p) => p.id == id);

  static const reviews = <Review>[
    Review(
      initials: 'HM',
      name: Bi('هبة مطر', 'Heba Matar'),
      stars: 5,
      when: Bi('قبل يومين', '2 days ago'),
      text: Bi(
        'د. ليان كانت دقيقة جدًا بالتشخيص وشرحت كل تمرين بالتفصيل. تحسّن ركبتي واضح بعد ثلاث جلسات فقط.',
        'Dr. Lian was extremely precise and explained every exercise in detail. Noticeable improvement in my knee after just three sessions.',
      ),
    ),
    Review(
      initials: 'KA',
      name: Bi('كريم عوض', 'Karim Awad'),
      stars: 4,
      when: Bi('قبل أسبوع', '1 week ago'),
      text: Bi(
        'وصلت في الموعد بالضبط ومعها كل الأدوات اللازمة. الجلسة كانت مريحة ومفيدة رغم أنني كنت متوتراً بالبداية.',
        'Arrived right on time with all the necessary equipment. The session was comfortable and helpful even though I was nervous at first.',
      ),
    ),
    Review(
      initials: 'SF',
      name: Bi('سارة فارس', 'Sara Fares'),
      stars: 5,
      when: Bi('قبل أسبوعين', '2 weeks ago'),
      text: Bi(
        'أفضل تجربة علاج طبيعي منزلي جربتها. متابعة ممتازة عبر الدردشة بين الجلسات أيضاً.',
        'Best home physiotherapy experience I have tried. Excellent follow-up over chat between sessions too.',
      ),
    ),
  ];

  static final chatSeed = <ChatMessage>[
    ChatMessage(
      key: 'c1',
      fromPatient: false,
      time: const Bi('9:02 ص', '9:02 AM'),
      text: const Bi(
        'صباح الخير! هل يمكنك إرسال صورة تقرير الرنين المغناطيسي للركبة قبل جلستنا غدًا؟',
        'Good morning! Could you send over the knee MRI report before our session tomorrow?',
      ),
    ),
    ChatMessage(
      key: 'c2',
      fromPatient: true,
      time: const Bi('9:15 ص', '9:15 AM'),
      text: const Bi(
        'أكيد، سأرسله اليوم مساءً. هل التمارين نفسها المرة الجاية؟',
        'Sure, I\'ll send it this evening. Will it be the same exercises next time?',
      ),
    ),
    ChatMessage(
      key: 'c3',
      fromPatient: false,
      time: const Bi('9:20 ص', '9:20 AM'),
      text: const Bi(
        'سنبدأ بنفس تمارين التقوية ثم نضيف تمارين توازن خفيفة حسب تحمّل الركبة.',
        'We\'ll start with the same strengthening exercises then add light balance work depending on how the knee tolerates it.',
      ),
    ),
  ];

  static final addresses = <Address>[
    Address(
      id: 'home',
      title: const Bi('المنزل', 'Home'),
      detail: const Bi('عبدون، شارع الشريف ناصر بن جميل، عمارة 14، طابق 2', 'Abdoun, Sharif Nasser Bin Jamil St, Bldg 14, Floor 2'),
    ),
    Address(
      id: 'mother',
      title: const Bi('بيت الوالدة', "Mother's house"),
      detail: const Bi('خلدا، شارع مكة، عمارة 7، طابق أرضي', 'Khalda, Mecca St, Bldg 7, Ground Floor'),
    ),
  ];

  static final paymentMethods = <PaymentMethod>[
    PaymentMethod(
      id: 'cash',
      title: const Bi('الدفع عند الوصول', 'Cash on arrival'),
      meta: const Bi('الأكثر استخدامًا', 'Most used'),
      mostUsed: true,
    ),
    PaymentMethod(
      id: 'card',
      title: const Bi('بطاقة ائتمان', 'Credit / debit card'),
      meta: const Bi('فيزا وماستركارد', 'Visa & Mastercard'),
    ),
    PaymentMethod(
      id: 'cliq',
      title: const Bi('كليك', 'CliQ'),
      meta: const Bi('khutwa@arabbank', 'khutwa@arabbank'),
    ),
    PaymentMethod(
      id: 'wallet',
      title: const Bi('محفظة خطوة', 'Khutwa wallet'),
      meta: const Bi('الرصيد: 12.500 د.أ', 'Balance: 12.500 JOD'),
    ),
  ];

  static final bookings = <Booking>[
    Booking(
      id: 'BK-1',
      tab: BookingTab.upcoming,
      providerId: '0',
      detail: const Bi('اليوم، 4:00 م — جلسة منزلية', 'Today, 4:00 PM — Home session'),
      status: BookingStatus.confirmed,
    ),
    Booking(
      id: 'BK-2',
      tab: BookingTab.upcoming,
      providerId: '3',
      detail: const Bi('الجمعة، 10:30 ص — جلسة منزلية', 'Friday, 10:30 AM — Home session'),
      status: BookingStatus.pending,
    ),
    Booking(
      id: 'BK-3',
      tab: BookingTab.past,
      providerId: '1',
      detail: const Bi('12 أغسطس، 2:00 م — جلسة منزلية', 'Aug 12, 2:00 PM — Home session'),
      status: BookingStatus.done,
    ),
    Booking(
      id: 'BK-4',
      tab: BookingTab.past,
      providerId: '2',
      detail: const Bi('2 أغسطس، 9:00 ص — جلسة منزلية', 'Aug 2, 9:00 AM — Home session'),
      status: BookingStatus.cancelled,
    ),
  ];

  static final notifications = <AppNotification>[
    AppNotification(
      id: 'n1',
      kind: NotificationKind.reminder,
      title: const Bi('تذكير بالجلسة', 'Session reminder'),
      body: const Bi('جلستك مع د. ليان الحداد الساعة 4:00 م اليوم.', 'Your session with Dr. Lian Al-Haddad is at 4:00 PM today.'),
      time: const Bi('الآن', 'now'),
      isRead: false,
    ),
    AppNotification(
      id: 'n2',
      kind: NotificationKind.message,
      title: const Bi('رسالة جديدة', 'New message'),
      body: const Bi('د. ليان الحداد أرسلت لك رسالة.', 'Dr. Lian Al-Haddad sent you a message.'),
      time: const Bi('قبل ساعتين', '2 hrs ago'),
      isRead: false,
    ),
    AppNotification(
      id: 'n3',
      kind: NotificationKind.review,
      title: const Bi('قيّم جلستك الأخيرة', 'Rate your last session'),
      body: const Bi('كيف كانت جلستك مع د. عمر مراد؟', 'How was your session with Dr. Omar Murad?'),
      time: const Bi('أمس', 'yesterday'),
      isRead: true,
    ),
    AppNotification(
      id: 'n4',
      kind: NotificationKind.promo,
      title: const Bi('تغطية التأمين متاحة الآن', 'Insurance coverage now available'),
      body: const Bi('تحقق من مزودي التأمين المتوافقين مع خطوة.', 'Check which insurance providers now work with Khutwa.'),
      time: const Bi('قبل 3 أيام', '3 days ago'),
      isRead: true,
    ),
  ];

  static final familyMembers = <FamilyMember>[
    FamilyMember(
      id: 'self',
      initials: 'أنا',
      name: const Bi('أنت', 'You'),
      relation: const Bi('أنت', 'Self'),
      age: 34,
      hasActivePlan: true,
    ),
    FamilyMember(
      id: 'mother',
      initials: 'أم',
      name: const Bi('الوالدة', 'Mother'),
      relation: const Bi('الوالدة', 'Mother'),
      age: 67,
      hasActivePlan: true,
    ),
    FamilyMember(
      id: 'son',
      initials: 'ول',
      name: const Bi('الابن', 'Son'),
      relation: const Bi('الابن', 'Son'),
      age: 11,
      hasActivePlan: false,
    ),
  ];

  static final exercises = <Exercise>[
    Exercise(
      id: 'e1',
      title: const Bi('تقلّص الفخذ الرباعي', 'Quad sets'),
      meta: const Bi('3 مجموعات × 15 تكرار', '3x15 reps'),
    ),
    Exercise(
      id: 'e2',
      title: const Bi('انزلاق الكعب', 'Heel slides'),
      meta: const Bi('مجموعتان × 10 تكرار', '2x10 reps'),
    ),
    Exercise(
      id: 'e3',
      title: const Bi('رفع الساق المستقيمة', 'Straight leg raise'),
      meta: const Bi('3 مجموعات × 12 تكرار', '3x12 reps'),
    ),
    Exercise(
      id: 'e4',
      title: const Bi('ضخّات الكاحل', 'Ankle pumps'),
      meta: const Bi('مجموعتان × 20 تكرار', '2x20 reps'),
    ),
  ];

  static const dayLabelsAr = ['اليوم', 'غداً', 'الخميس', 'الجمعة', 'السبت', 'الأحد', 'الاثنين'];
  static const dayLabelsEn = ['Today', 'Tomorrow', 'Thu', 'Fri', 'Sat', 'Sun', 'Mon'];
  static const dayNumbers = [2, 3, 4, 5, 6, 7, 8];

  /// slotId -> [ar label, en label]
  static const slotLabels = <String, List<String>>{
    '09:00': ['٩:٠٠ص', '9:00 AM'],
    '10:30': ['١٠:٣٠ص', '10:30 AM'],
    '12:00': ['١٢:٠٠م', '12:00 PM'],
    '14:00': ['٢:٠٠م', '2:00 PM'],
    '16:00': ['٤:٠٠م', '4:00 PM'],
    '17:30': ['٥:٣٠م', '5:30 PM'],
    '19:00': ['٧:٠٠م', '7:00 PM'],
    '20:30': ['٨:٣٠م', '8:30 PM'],
    '22:00': ['١٠:٠٠م', '10:00 PM'],
  };
  static const allSlotIds = ['09:00', '10:30', '12:00', '14:00', '16:00', '17:30', '19:00', '20:30', '22:00'];
  static const openSlotsToday = ['16:00', '17:30', '19:00', '20:30'];
  static const openSlotsOtherDays = ['09:00', '10:30', '12:00', '14:00', '16:00', '19:00'];

  static const quickReplies = <Bi>[
    Bi('تمام، بستناك', 'Great, see you then'),
    Bi('بتأخر ١٠ دقايق', 'I will be 10 min late'),
    Bi('المصعد معطّل', 'The lift is out'),
    Bi('عندي ألم اليوم', 'I am in pain today'),
  ];

  static const autoReply = Bi(
    'وصلتني، تمام. بكون عندك بالوقت المحدد.',
    'Got it. I will be there on time.',
  );

  // ===========================================================================
  // Provider (therapist) side mock data, ported from khutwa_provider's
  // lib/data/mock_data.dart. Kept as separate static fields/constants
  // (rather than merged into the patient-side lists above) since the shapes
  // are unrelated to the patient-side booking/provider-search models.
  // ===========================================================================

  static const String providerPatientAddress =
      'شارع وصفي التل، عمارة 14، طابق 3، مصعد متوفر';
  static const String providerPatientAddressEn =
      'Wasfi Al-Tal St, Bldg 14, 3rd floor, lift available';
  static const String providerPatientNote =
      'الألم يزيد عند النزول على الدرج. حاولت تمارين أمس وصار شد بالعضلة الخلفية.';
  static const String providerPatientNoteEn =
      'Pain increases going down stairs. I tried the exercises yesterday and my hamstring tightened up.';

  static final List<Visit> todayVisits = [
    const Visit(
      key: 0,
      initialsAr: 'م.ع',
      initialsEn: 'MA',
      nameAr: 'محمد العدوان',
      nameEn: 'Mohammad Al-Adwan',
      conditionAr: 'تأهيل الرُكبة — الجلسة 3 من 8',
      conditionEn: 'Knee rehab — session 3 of 8',
      areaAr: 'خلدا — 3.2 كم',
      areaEn: 'Khalda — 3.2 km',
      addressAr: providerPatientAddress,
      addressEn: providerPatientAddressEn,
      noteAr: providerPatientNote,
      noteEn: providerPatientNoteEn,
      timeAr: '5:30م',
      timeEn: '5:30 PM',
      durAr: '60 د',
      durEn: '60 min',
      status: VisitStatus.enRoute,
      fee: 25,
      paidCash: true,
      durationMinutes: 60,
    ),
    const Visit(
      key: 1,
      initialsAr: 'س.ق',
      initialsEn: 'SQ',
      nameAr: 'سميرة القاسم',
      nameEn: 'Samira Al-Qasem',
      conditionAr: 'تأهيل ما بعد كسر الرسغ',
      conditionEn: 'Post-fracture wrist rehab',
      areaAr: 'الجبيهة — 5.1 كم',
      areaEn: 'Jubeiha — 5.1 km',
      addressAr: providerPatientAddress,
      addressEn: providerPatientAddressEn,
      noteAr: providerPatientNote,
      noteEn: providerPatientNoteEn,
      timeAr: '7:00م',
      timeEn: '7:00 PM',
      durAr: '45 د',
      durEn: '45 min',
      status: VisitStatus.next,
      fee: 22,
      paidCash: false,
      durationMinutes: 45,
    ),
    const Visit(
      key: 2,
      initialsAr: 'ف.ح',
      initialsEn: 'FH',
      nameAr: 'فادي حدادين',
      nameEn: 'Fadi Haddadin',
      conditionAr: 'آلام أسفل الظهر — تقييم أولي',
      conditionEn: 'Lower back pain — initial assessment',
      areaAr: 'الرابية — 6.4 كم',
      areaEn: 'Rabieh — 6.4 km',
      addressAr: providerPatientAddress,
      addressEn: providerPatientAddressEn,
      noteAr: providerPatientNote,
      noteEn: providerPatientNoteEn,
      timeAr: '9:00ص',
      timeEn: '9:00 AM',
      durAr: '60 د',
      durEn: '60 min',
      status: VisitStatus.done,
      fee: 25,
      paidCash: true,
      durationMinutes: 60,
    ),
  ];

  static const List<VisitFile> providerVisitFiles = [
    VisitFile(
      kindAr: 'PDF',
      kindEn: 'PDF',
      titleAr: 'تقرير رنين — الرُكبة اليمنى',
      titleEn: 'MRI report — right knee',
      metaAr: '12 آب 2026 — 2.4 ميغا',
      metaEn: '12 Aug 2026 — 2.4 MB',
      isImage: false,
    ),
    VisitFile(
      kindAr: 'صورة',
      kindEn: 'IMG',
      titleAr: 'وصفة الطبيب',
      titleEn: 'Doctor’s prescription',
      metaAr: '24 آب 2026 — 800 كيلو',
      metaEn: '24 Aug 2026 — 800 KB',
      isImage: true,
    ),
  ];

  static const List<VisitRequest> providerRequests = [
    VisitRequest(
      key: 0,
      initialsAr: 'ن.ش',
      initialsEn: 'NS',
      nameAr: 'نور الشوابكة',
      nameEn: 'Noor Al-Shawabkeh',
      conditionAr: 'تأهيل الكتف بعد خلع — تقييم أولي',
      conditionEn: 'Shoulder rehab after dislocation — assessment',
      whenAr: 'غداً 11:00ص',
      whenEn: 'Tomorrow 11:00 AM',
      whereAr: 'عبدون — 4.8 كم',
      whereEn: 'Abdoun — 4.8 km',
      fee: 25,
      expiresAr: 'ينتهي بعد 9 دقائق',
      expiresEn: 'Expires in 9 min',
    ),
    VisitRequest(
      key: 1,
      initialsAr: 'أ.خ',
      initialsEn: 'UK',
      nameAr: 'أم خالد (عن الوالدة)',
      nameEn: 'Um Khaled (for her mother)',
      conditionAr: 'تأهيل ما بعد السكتة — متابعة أسبوعية',
      conditionEn: 'Post-stroke rehab — weekly follow-up',
      whenAr: 'الخميس 4:30م',
      whenEn: 'Thursday 4:30 PM',
      whereAr: 'تلاع العلي — 7.2 كم',
      whereEn: 'Tla’ Al-Ali — 7.2 km',
      fee: 30,
      expiresAr: 'ينتهي بعد 24 دقيقة',
      expiresEn: 'Expires in 24 min',
    ),
  ];

  static const List<ProtocolItem> providerExercises = [
    ProtocolItem(
      titleAr: 'تسخين — دراجة ثابتة',
      titleEn: 'Warm-up — stationary bike',
      metaAr: '5 دقائق، مقاومة خفيفة',
      metaEn: '5 min, light resistance',
    ),
    ProtocolItem(
      titleAr: 'تمديد أوتار الرُكبة',
      titleEn: 'Hamstring stretch',
      metaAr: '3 مجموعات × 30 ثانية',
      metaEn: '3 sets × 30 sec',
    ),
    ProtocolItem(
      titleAr: 'تقوية العضلة الرباعية',
      titleEn: 'Quad strengthening',
      metaAr: '3 مجموعات × 12 تكرار',
      metaEn: '3 sets × 12 reps',
    ),
    ProtocolItem(
      titleAr: 'توازن على قدم واحدة',
      titleEn: 'Single-leg balance',
      metaAr: '4 مجموعات × 45 ثانية',
      metaEn: '4 sets × 45 sec',
    ),
    ProtocolItem(
      titleAr: 'علاج يدوي — تحرير الرُكبة',
      titleEn: 'Manual therapy — knee mobilisation',
      metaAr: '10 دقائق',
      metaEn: '10 min',
    ),
  ];

  static const List<ProtocolItem> providerHomePlan = [
    ProtocolItem(
      titleAr: 'تمديد أوتار الرُكبة',
      titleEn: 'Hamstring stretch',
      metaAr: 'يومياً — 3 × 30 ثانية',
      metaEn: 'Daily — 3 × 30 sec',
    ),
    ProtocolItem(
      titleAr: 'رفع الساق المستقيمة',
      titleEn: 'Straight-leg raise',
      metaAr: 'يومياً — 3 × 15 تكرار',
      metaEn: 'Daily — 3 × 15 reps',
    ),
    ProtocolItem(
      titleAr: 'المشي على أرض مستوية',
      titleEn: 'Walking on flat ground',
      metaAr: '15 دقيقة، يوم بعد يوم',
      metaEn: '15 min, every other day',
    ),
    ProtocolItem(
      titleAr: 'كمادات باردة بعد التمرين',
      titleEn: 'Cold pack after exercise',
      metaAr: '10 دقائق عند الحاجة',
      metaEn: '10 min as needed',
    ),
  ];

  static const List<WeekDay> providerWeekDays = [
    WeekDay(dowAr: 'السبت', dowEn: 'Sat', num: 30, hasVisit: false),
    WeekDay(dowAr: 'الأحد', dowEn: 'Sun', num: 31, hasVisit: false),
    WeekDay(dowAr: 'الاثنين', dowEn: 'Mon', num: 1, hasVisit: true),
    WeekDay(dowAr: 'الثلاثاء', dowEn: 'Tue', num: 2, hasVisit: false),
    WeekDay(dowAr: 'الأربعاء', dowEn: 'Wed', num: 3, hasVisit: false),
    WeekDay(dowAr: 'الخميس', dowEn: 'Thu', num: 4, hasVisit: false),
    WeekDay(dowAr: 'الجمعة', dowEn: 'Fri', num: 5, hasVisit: false),
  ];

  static const List<AgendaEntry> providerAgenda = [
    AgendaEntry(
      timeAr: '9:00',
      timeEn: '9:00',
      isVisit: true,
      titleAr: 'فادي حدادين',
      titleEn: 'Fadi Haddadin',
      metaAr: 'آلام أسفل الظهر — تقييم أولي',
      metaEn: 'Lower back pain — initial assessment',
      initialsAr: 'ف.ح',
      initialsEn: 'FH',
    ),
    AgendaEntry(
      timeAr: '11:00',
      timeEn: '11:00',
      isVisit: false,
      isBlocked: false,
      titleAr: 'فراغ متاح',
      titleEn: 'Open slot',
    ),
    AgendaEntry(
      timeAr: '1:00',
      timeEn: '1:00',
      isVisit: false,
      isBlocked: true,
      titleAr: 'وقت محجوب',
      titleEn: 'Blocked',
    ),
    AgendaEntry(
      timeAr: '3:00',
      timeEn: '3:00',
      isVisit: false,
      isBlocked: false,
      titleAr: 'فراغ متاح',
      titleEn: 'Open slot',
    ),
    AgendaEntry(
      timeAr: '5:30',
      timeEn: '5:30',
      isVisit: true,
      titleAr: 'محمد العدوان',
      titleEn: 'Mohammad Al-Adwan',
      metaAr: 'تأهيل الرُكبة — الجلسة 3 من 8',
      metaEn: 'Knee rehab — session 3 of 8',
      initialsAr: 'م.ع',
      initialsEn: 'MA',
    ),
    AgendaEntry(
      timeAr: '7:00',
      timeEn: '7:00',
      isVisit: true,
      titleAr: 'سميرة القاسم',
      titleEn: 'Samira Al-Qasem',
      metaAr: 'تأهيل ما بعد كسر الرسغ',
      metaEn: 'Post-fracture wrist rehab',
      initialsAr: 'س.ق',
      initialsEn: 'SQ',
    ),
  ];

  static const List<int> providerBarValues = [42, 58, 30, 66, 74, 50, 88];
  static const List<String> providerBarLabelsAr = ['س', 'ح', 'ن', 'ث', 'ر', 'خ', 'ج'];
  static const List<String> providerBarLabelsEn = ['S', 'S', 'M', 'T', 'W', 'T', 'F'];

  static const List<PaymentRecord> providerPayments = [
    PaymentRecord(
      nameAr: 'فادي حدادين',
      nameEn: 'Fadi Haddadin',
      isCash: true,
      amount: 25,
      settled: true,
      whenAr: 'اليوم 9:00ص',
      whenEn: 'Today 9:00 AM',
    ),
    PaymentRecord(
      nameAr: 'محمد العدوان',
      nameEn: 'Mohammad Al-Adwan',
      isCash: false,
      amount: 25,
      settled: false,
      whenAr: 'أمس 5:30م',
      whenEn: 'Yesterday 5:30 PM',
    ),
    PaymentRecord(
      nameAr: 'نور الشوابكة',
      nameEn: 'Noor Al-Shawabkeh',
      isCash: true,
      amount: 30,
      settled: true,
      whenAr: 'قبل يومين',
      whenEn: '2 days ago',
    ),
    PaymentRecord(
      nameAr: 'سميرة القاسم',
      nameEn: 'Samira Al-Qasem',
      isCash: false,
      amount: 22,
      settled: true,
      whenAr: 'قبل 3 أيام',
      whenEn: '3 days ago',
    ),
  ];

  static const List<ProviderNotification> providerNotifications = [
    ProviderNotification(
      glyphAr: 'ط',
      glyphEn: 'R',
      titleAr: 'طلب زيارة جديد',
      titleEn: 'New visit request',
      bodyAr: 'نور الشوابكة — تأهيل الكتف، غداً 11:00ص في عبدون.',
      bodyEn:
          'Noor Al-Shawabkeh — shoulder rehab, tomorrow 11:00 AM in Abdoun.',
      whenAr: 'الآن',
      whenEn: 'Now',
      unread: true,
    ),
    ProviderNotification(
      glyphAr: 'ت',
      glyphEn: '★',
      titleAr: 'تقييم جديد 5 نجوم',
      titleEn: 'New 5-star review',
      bodyAr: 'محمد العدوان: «شرحت كل تمرين وليش نعمله».',
      bodyEn: 'Mohammad Al-Adwan: "She explained every exercise and why we do it."',
      whenAr: 'قبل 3 ساعات',
      whenEn: '3 hours ago',
      unread: true,
    ),
    ProviderNotification(
      glyphAr: 'د',
      glyphEn: '\$',
      titleAr: 'تم تحويل أرباح الأسبوع',
      titleEn: 'Weekly payout sent',
      bodyAr: '185 د.أ حُوّلت للبنك العربي ••7723.',
      bodyEn: '185 JOD transferred to Arab Bank ••7723.',
      whenAr: 'أمس',
      whenEn: 'Yesterday',
      unread: false,
    ),
    ProviderNotification(
      glyphAr: 'ر',
      glyphEn: 'L',
      titleAr: 'تذكير: تجديد الترخيص',
      titleEn: 'Reminder: licence renewal',
      bodyAr: 'ارفع شهادة النقابة المحدّثة قبل 31 كانون الأول.',
      bodyEn: 'Upload your updated syndicate certificate before 31 December.',
      whenAr: 'قبل 4 أيام',
      whenEn: '4 days ago',
      unread: false,
    ),
  ];
}
