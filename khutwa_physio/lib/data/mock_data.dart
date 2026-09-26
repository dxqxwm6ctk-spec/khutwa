import '../models/address.dart';
import '../models/bi.dart';
import '../models/booking.dart';
import '../models/chat_message.dart';
import '../models/exercise.dart';
import '../models/family_member.dart';
import '../models/notification.dart';
import '../models/payment_method.dart';
import '../models/provider.dart';
import '../models/review.dart';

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
}
