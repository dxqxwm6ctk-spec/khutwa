import '../models/agenda_entry.dart';
import '../models/exercise.dart';
import '../models/notification_item.dart';
import '../models/payment.dart';
import '../models/request.dart';
import '../models/visit.dart';

/// Static in-memory mock data, mirroring the shapes defined in the
/// original design's data-dc-script block (visitDefs, reqDefs, exDefs,
/// planDefs, agendaDefs, payDefs, notifs).
class MockData {
  MockData._();

  static const String patientAddress =
      'شارع وصفي التل، عمارة 14، طابق 3، مصعد متوفر';
  static const String patientAddressEn =
      'Wasfi Al-Tal St, Bldg 14, 3rd floor, lift available';
  static const String patientNote =
      'الألم يزيد عند النزول على الدرج. حاولت تمارين أمس وصار شد بالعضلة الخلفية.';
  static const String patientNoteEn =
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
      addressAr: patientAddress,
      addressEn: patientAddressEn,
      noteAr: patientNote,
      noteEn: patientNoteEn,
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
      addressAr: patientAddress,
      addressEn: patientAddressEn,
      noteAr: patientNote,
      noteEn: patientNoteEn,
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
      addressAr: patientAddress,
      addressEn: patientAddressEn,
      noteAr: patientNote,
      noteEn: patientNoteEn,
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

  static const List<VisitFile> visitFiles = [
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

  static const List<VisitRequest> requests = [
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

  static const List<ProtocolItem> exercises = [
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

  static const List<ProtocolItem> homePlan = [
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

  static const List<WeekDay> weekDays = [
    WeekDay(dowAr: 'السبت', dowEn: 'Sat', num: 30, hasVisit: false),
    WeekDay(dowAr: 'الأحد', dowEn: 'Sun', num: 31, hasVisit: false),
    WeekDay(dowAr: 'الاثنين', dowEn: 'Mon', num: 1, hasVisit: true),
    WeekDay(dowAr: 'الثلاثاء', dowEn: 'Tue', num: 2, hasVisit: false),
    WeekDay(dowAr: 'الأربعاء', dowEn: 'Wed', num: 3, hasVisit: false),
    WeekDay(dowAr: 'الخميس', dowEn: 'Thu', num: 4, hasVisit: false),
    WeekDay(dowAr: 'الجمعة', dowEn: 'Fri', num: 5, hasVisit: false),
  ];

  static const List<AgendaEntry> agenda = [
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

  static const List<int> barValues = [42, 58, 30, 66, 74, 50, 88];
  static const List<String> barLabelsAr = ['س', 'ح', 'ن', 'ث', 'ر', 'خ', 'ج'];
  static const List<String> barLabelsEn = ['S', 'S', 'M', 'T', 'W', 'T', 'F'];

  static const List<PaymentRecord> payments = [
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

  static const List<NotificationItem> notifications = [
    NotificationItem(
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
    NotificationItem(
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
    NotificationItem(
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
    NotificationItem(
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

  static const List<List<String>> glossary = [
    ['طلب زيارة', 'Visit request'],
    ['قبول / رفض', 'Accept / decline'],
    ['الإتاحة', 'Availability'],
    ['نطاق الخدمة', 'Service area'],
    ['فراغ متاح', 'Open slot'],
    ['وقت محجوب', 'Blocked time'],
    ['بروتوكول الجلسة', 'Session protocol'],
    ['مقياس الألم', 'Pain score'],
    ['الخطة المنزلية', 'Home plan'],
    ['تحصيل الأجر', 'Fee collection'],
    ['رصيد قابل للتحويل', 'Available to withdraw'],
    ['نسبة القبول', 'Accept rate'],
    ['قبول تلقائي', 'Auto-accept'],
    ['الترخيص', 'Licence'],
  ];
}
