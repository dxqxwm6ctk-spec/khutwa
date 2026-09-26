// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'خطوة فيزيو';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navSearch => 'بحث';

  @override
  String get navBookings => 'حجوزاتي';

  @override
  String get navMe => 'حسابي';

  @override
  String get welcomeTitle => 'العلاج الطبيعي، عند بابك';

  @override
  String get welcomeSubtitle =>
      'معالجون مرخّصون يزورونك في البيت أو عبر الإنترنت، والدفع نقداً بعد الجلسة.';

  @override
  String get getStarted => 'ابدأ الآن';

  @override
  String get continueAsGuest => 'المتابعة كضيف';

  @override
  String get phoneEntryTitle => 'أدخل رقم هاتفك';

  @override
  String get phoneEntrySubtitle => 'سنرسل لك رمز تحقق من 6 أرقام برسالة نصية.';

  @override
  String get sendCode => 'إرسال الرمز';

  @override
  String get otpTitle => 'أدخل الرمز';

  @override
  String get otpSubtitle => 'أُرسل إلى';

  @override
  String get resendCode => 'إعادة إرسال الرمز';

  @override
  String resendIn(String time) {
    return 'إعادة الإرسال بعد $time';
  }

  @override
  String get wrongCode => 'الرمز غير صحيح. تحقّق من الرسالة وحاول مرة أخرى.';

  @override
  String get confirm => 'تأكيد';

  @override
  String get searchHint => 'ابحث حسب الحالة أو التخصص';

  @override
  String get filters => 'الفلاتر';

  @override
  String get specialty => 'التخصص';

  @override
  String get gender => 'الجنس';

  @override
  String get sortBy => 'الترتيب';

  @override
  String get reset => 'إعادة ضبط';

  @override
  String get apply => 'تطبيق';

  @override
  String get all => 'الكل';

  @override
  String get female => 'أنثى';

  @override
  String get male => 'ذكر';

  @override
  String get nearest => 'الأقرب';

  @override
  String get topRated => 'الأعلى تقييماً';

  @override
  String get priceLowToHigh => 'السعر: الأقل أولاً';

  @override
  String get noResults => 'لا يوجد أخصائيون مطابقون لفلاترك';

  @override
  String get quickSpecialtiesTitle => 'تصفّح حسب التخصص';

  @override
  String get nearbyTherapists => 'أخصائيون قريبون منك';

  @override
  String get viewOnMap => 'عرض على الخريطة';

  @override
  String yearsExp(int years) {
    return '$years سنوات خبرة';
  }

  @override
  String sessionsDone(int count) {
    return '$count جلسة';
  }

  @override
  String kmAway(String km) {
    return '$km كم';
  }

  @override
  String get about => 'نبذة';

  @override
  String get reviews => 'التقييمات';

  @override
  String get conditionsTreated => 'حالات يعالجها';

  @override
  String get bookSession => 'احجز جلسة';

  @override
  String get sessionType => 'نوع الجلسة';

  @override
  String get homeVisit => 'زيارة منزلية';

  @override
  String get onlineSession => 'عبر الإنترنت';

  @override
  String get chooseDay => 'اختر اليوم';

  @override
  String get chooseTime => 'اختر الوقت';

  @override
  String get deliveryAddress => 'العنوان';

  @override
  String get addNotes => 'ملاحظات للأخصائي (اختياري)';

  @override
  String get notesHint =>
      'مثلاً: عملية استبدال ركبة قبل 6 أسابيع. المصعد يعمل أحياناً.';

  @override
  String get sessionFee => 'رسوم الجلسة';

  @override
  String get transportFee => 'المواصلات';

  @override
  String get discount => 'خصم العرض';

  @override
  String get total => 'المجموع';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get orderSummary => 'ملخص الطلب';

  @override
  String get paymentMethod => 'طريقة الدفع';

  @override
  String get promoCode => 'كود الخصم';

  @override
  String get applyPromo => 'تطبيق';

  @override
  String get promoApplied => 'تم تطبيق الخصم';

  @override
  String get policyNote =>
      'بالتأكيد، أنت توافق على سياسة الإلغاء الخاصة بخطوة.';

  @override
  String get confirmAndPay => 'تأكيد الحجز';

  @override
  String get bookingConfirmed => 'تم تأكيد الحجز';

  @override
  String get bookingConfirmedSubtitle => 'تم إشعار أخصائيك';

  @override
  String get reference => 'رقم المرجع';

  @override
  String get trackSession => 'تتبّع الجلسة';

  @override
  String get backToHome => 'العودة للرئيسية';

  @override
  String arrivesIn(int minutes) {
    return 'الوصول خلال $minutes دقيقة';
  }

  @override
  String get stepConfirmed => 'تم تأكيد الحجز';

  @override
  String get stepOnTheWay => 'الأخصائي في الطريق';

  @override
  String get stepArrived => 'بدأت الجلسة';

  @override
  String get stepComplete => 'اكتملت الجلسة';

  @override
  String get callTherapist => 'اتصال';

  @override
  String get chatTherapist => 'محادثة';

  @override
  String get cancelBooking => 'إلغاء الحجز';

  @override
  String get typeMessage => 'اكتب رسالة';

  @override
  String get upcoming => 'القادمة';

  @override
  String get past => 'السابقة';

  @override
  String get track => 'تتبع';

  @override
  String get reschedule => 'إعادة جدولة';

  @override
  String get chat => 'محادثة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get rateSession => 'قيّم الجلسة';

  @override
  String get bookAgain => 'احجز مجددًا';

  @override
  String get receipt => 'الإيصال';

  @override
  String get noBookingsYet => 'لا توجد حجوزات بعد';

  @override
  String get myProfile => 'حسابي';

  @override
  String get myAddresses => 'العناوين';

  @override
  String get paymentMethods => 'طرق الدفع';

  @override
  String get documents => 'المستندات';

  @override
  String get family => 'العائلة';

  @override
  String get sessionHistory => 'سجل الجلسات';

  @override
  String get helpSupport => 'المساعدة والدعم';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get language => 'اللغة';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get markAllRead => 'تحديد الكل كمقروء';

  @override
  String get noNotifications => 'لا توجد إشعارات';

  @override
  String get addFamilyMember => 'إضافة فرد من العائلة';

  @override
  String get bookForThem => 'احجز له';

  @override
  String get activePlan => 'خطة نشطة';

  @override
  String get noActivePlan => 'لا توجد خطة نشطة';

  @override
  String get exerciseProgram => 'برنامج التمارين';

  @override
  String get sessionsProgress => 'الجلسات';

  @override
  String get streakDays => 'أيام متتالية';

  @override
  String get minutes => 'الدقائق';

  @override
  String get todaysExercises => 'تمارين اليوم';

  @override
  String get therapistNote => 'ملاحظة الأخصائي';

  @override
  String get logDay => 'سجّل تقدم اليوم';

  @override
  String get loggedToday => 'تم تسجيل اليوم';

  @override
  String get rateThisSession => 'قيّم هذه الجلسة';

  @override
  String get yourRating => 'تقييمك';

  @override
  String get addComment => 'أضف تعليقًا (اختياري)';

  @override
  String get submit => 'إرسال';

  @override
  String get selectProvider => 'اختر أخصائيًا';

  @override
  String get toastReceiptSent => 'تم إرسال الإيصال إلى بريدك الإلكتروني';

  @override
  String get toastRescheduleSoon => 'ميزة إعادة الجدولة ستتوفر قريبًا';

  @override
  String get toastCancelled => 'تم إلغاء الحجز';

  @override
  String get toastLoggedOut => 'تم تسجيل الخروج';

  @override
  String get map => 'الخريطة';

  @override
  String get viewProfile => 'عرض الملف';

  @override
  String get roleTitle => 'كيف ستستخدم خِطوة؟';

  @override
  String get roleSubtitle => 'اختر ما يناسبك لنجهّز لك التطبيق.';

  @override
  String get rolePatient => 'أنا مريض';

  @override
  String get rolePatientMeta => 'احجز زيارات وتابع جلساتك وبرنامجك المنزلي.';

  @override
  String get roleProvider => 'أنا معالج';

  @override
  String get roleProviderMeta => 'أدر جدولك وزياراتك وأرباحك.';

  @override
  String get providerBrand => 'خِطوة';

  @override
  String get providerForTherapists => 'للأخصائيين';

  @override
  String get providerGreeting => 'صباح الخير';

  @override
  String get providerMeName => 'د. ليان الحداد';

  @override
  String get providerMeInitials => 'ل.ح';

  @override
  String get providerMeSpec => 'إصابات رياضية وتأهيل الرُكبة — مرخّصة';

  @override
  String get providerVerified => 'موثّقة';

  @override
  String get providerAvailOn => 'متاحة لاستقبال الطلبات';

  @override
  String get providerAvailOff => 'غير متاحة اليوم';

  @override
  String get providerAvailOnMeta => 'توصلك طلبات الحجز الجديدة فور وصولها';

  @override
  String get providerAvailOffMeta =>
      'ما رح توصلك طلبات جديدة لحد ما تفتح الإتاحة';

  @override
  String get providerStatVisits => 'زيارات اليوم';

  @override
  String get providerStatHours => 'ساعات العمل';

  @override
  String get providerStatToday => 'أرباح اليوم';

  @override
  String get providerNewRequests => 'طلبات جديدة';

  @override
  String get providerAccept => 'اقبل الطلب';

  @override
  String get providerDecline => 'ارفض';

  @override
  String get providerTodaySchedule => 'جدول اليوم';

  @override
  String get providerWeek => 'الأسبوع';

  @override
  String get providerGapTitle => 'عندك فراغ 3:00–4:00';

  @override
  String get providerGapSub => 'افتحه للحجز الفوري وزيد فرصة زيارة إضافية';

  @override
  String get providerOpen => 'افتح';

  @override
  String get providerStEnRoute => 'في الطريق';

  @override
  String get providerStNext => 'التالي';

  @override
  String get providerStDone => 'مكتملة';

  @override
  String get providerVisitDetails => 'تفاصيل الزيارة';

  @override
  String get providerPatientNote => 'ملاحظة المريض';

  @override
  String get providerAttachments => 'المرفقات';

  @override
  String get providerNavigate => 'الملاحة';

  @override
  String get providerReschedule => 'إعادة جدولة';

  @override
  String get providerStartSession => 'ابدأ الجلسة';

  @override
  String get providerArrived => 'وصلت — أبلغ المريض';

  @override
  String get providerRowPatient => 'المريض';

  @override
  String get providerRowCondition => 'الحالة';

  @override
  String get providerRowSession => 'الجلسة';

  @override
  String get providerRowAddress => 'العنوان';

  @override
  String get providerRowFee => 'الأجر';

  @override
  String get providerRowPay => 'الدفع';

  @override
  String get providerSessionInProgress => 'الجلسة جارية';

  @override
  String get providerElapsed => 'الوقت المنقضي';

  @override
  String get providerProtocol => 'بروتوكول الجلسة';

  @override
  String get providerPainScore => 'مقياس الألم بعد الجلسة';

  @override
  String get providerSessionNotes => 'ملاحظات الجلسة';

  @override
  String get providerNotesPh =>
      'مثال: تحسّن واضح بمدى الحركة، تقليل التحميل بالجلسة القادمة.';

  @override
  String get providerEndSession => 'أنهِ الجلسة';

  @override
  String get providerEndHint => 'الإنهاء يفتح صفحة الخطة المنزلية وتحصيل الأجر';

  @override
  String get providerWrapTitle => 'الجلسة انتهت';

  @override
  String get providerWrapSub =>
      'اختر الخطة المنزلية وأكّد طريقة تحصيل الأجرة — المريض يشوف الخطة في التطبيق.';

  @override
  String get providerWrapDuration => 'المدة';

  @override
  String get providerWrapExercises => 'التمارين المنجزة';

  @override
  String get providerWrapPain => 'الألم بعد الجلسة';

  @override
  String get providerWrapNext => 'الجلسة القادمة';

  @override
  String get providerHomePlan => 'الخطة المنزلية';

  @override
  String get providerCollect => 'تحصيل الأجر';

  @override
  String get providerCollectCash => 'استلمت كاش';

  @override
  String providerCollectCashMeta(int amount) {
    return '$amount د.أ تُحصّل نقداً';
  }

  @override
  String get providerCollectApp => 'تحصيل عبر التطبيق';

  @override
  String get providerCollectAppMeta => 'خصم من بطاقة المريض';

  @override
  String get providerSendPlan => 'أرسل الخطة وأغلق الزيارة';

  @override
  String get providerSchedule => 'الجدول';

  @override
  String get providerBlockTime => 'حجز وقت خاص';

  @override
  String get providerFree => 'فراغ متاح';

  @override
  String get providerBlocked => 'وقت محجوب';

  @override
  String get providerEarnings => 'الأرباح';

  @override
  String get providerThisMonth => 'هذا الشهر';

  @override
  String get providerGrowth => '+18% عن آب';

  @override
  String get providerEarnSessions => 'جلسة هذا الشهر';

  @override
  String get providerEarnAvg => 'متوسط الجلسة';

  @override
  String get providerPayoutTitle => 'رصيد قابل للتحويل';

  @override
  String get providerPayoutSub => 'التحويل للحساب البنكي خلال يوم عمل';

  @override
  String get providerWithdraw => 'حوّل';

  @override
  String get providerRecentPayments => 'آخر المدفوعات';

  @override
  String get providerPaidCash => 'كاش';

  @override
  String get providerPaidCard => 'بطاقة';

  @override
  String get providerPending => 'قيد المعالجة';

  @override
  String get providerSettled => 'محوّلة';

  @override
  String get providerMyProfile => 'ملفي';

  @override
  String get providerStatRating => 'التقييم';

  @override
  String get providerStatTotal => 'جلسة منزلية';

  @override
  String get providerStatAccept => 'نسبة القبول';

  @override
  String get providerLanguage => 'اللغة';

  @override
  String get providerLanguageMeta => 'عربي / English';

  @override
  String get providerRowAvail => 'أوقات الإتاحة';

  @override
  String get providerRowAvailM => 'السبت–الخميس، 9ص–9م';

  @override
  String get providerRowZone => 'نطاق الخدمة';

  @override
  String get providerRowZoneM => '8 كم من خلدا — 6 مناطق';

  @override
  String get providerRowSpec => 'التخصصات';

  @override
  String get providerRowSpecM => '5 حالات معتمدة';

  @override
  String get providerRowLicense => 'الترخيص والشهادات';

  @override
  String get providerRowLicenseM => 'صالح حتى 2028';

  @override
  String get providerRowBank => 'الحساب البنكي';

  @override
  String get providerRowBankM => 'البنك العربي ••7723';

  @override
  String get providerRowHelp => 'المساعدة والدعم';

  @override
  String get providerRowHelpM => 'فريق الأخصائيين — 8ص–10م';

  @override
  String get providerAutoAccept => 'قبول تلقائي للطلبات';

  @override
  String get providerAutoAcceptMeta => 'يقبل الطلبات المطابقة لنطاقك وتخصصك';

  @override
  String get providerVersion => 'خِطوة للأخصائيين — الإصدار 1.4.0';

  @override
  String get providerNotifications => 'الإشعارات';

  @override
  String get providerTabToday => 'اليوم';

  @override
  String get providerTabSchedule => 'الجدول';

  @override
  String get providerTabEarnings => 'الأرباح';

  @override
  String get providerTabMe => 'ملفي';

  @override
  String get providerTGap => 'الفراغ صار متاح للحجز الفوري';

  @override
  String get providerTCall => 'جارٍ الاتصال بالمريض…';

  @override
  String get providerTNav => 'فتح الملاحة — 3.2 كم، 14 دقيقة';

  @override
  String get providerTResched => 'تم إرسال طلب إعادة الجدولة للمريض';

  @override
  String get providerTAccept => 'تم قبول الطلب وأُضيف لجدولك';

  @override
  String get providerTDecline => 'تم رفض الطلب — رح يوصل لأخصائي تاني';

  @override
  String get providerTArrived => 'تم تسجيل وصولك وإبلاغ المريض';

  @override
  String get providerTWrap => 'تم إغلاق الزيارة وحفظ الخطة المنزلية للمريض';

  @override
  String get providerTBlock => 'اختر الفترة التي بدك تحجبها';

  @override
  String get providerTPayout => 'تحويل 185 د.أ للبنك العربي ••7723';

  @override
  String get providerTFile => 'فتح المرفق';

  @override
  String get providerTRow => 'هذه الإعدادات تفتح شاشة مخصصة';

  @override
  String get providerPainNone => 'بدون ألم';

  @override
  String get providerPainMild => 'ألم خفيف — طبيعي بعد التقوية';

  @override
  String get providerPainMod => 'ألم متوسط — خفّف التحميل';

  @override
  String get providerPainHigh => 'ألم شديد — أعد التقييم';

  @override
  String providerMoneyJod(int amount) {
    return '$amount د.أ';
  }

  @override
  String get providerStLive => 'جارية';

  @override
  String get providerNoVisitsToday => 'لا توجد زيارات مجدولة اليوم';

  @override
  String get providerNoVisitsDay => 'لا توجد زيارات في هذا اليوم';

  @override
  String get providerNoPayments => 'لا توجد مدفوعات بعد';

  @override
  String get providerNoNotifications => 'لا توجد إشعارات بعد';

  @override
  String get providerNoExercises => 'لا توجد تمارين متاحة';

  @override
  String get providerNoAttachments => 'لا توجد مرفقات';

  @override
  String providerPendingAmount(int amount) {
    return '$amount د.أ بانتظار التحويل';
  }

  @override
  String providerWeeksAgo(int n) {
    return 'قبل $n أسبوع';
  }

  @override
  String get providerThisWeek => 'هذا الأسبوع';

  @override
  String get providerRetry => 'إعادة المحاولة';

  @override
  String get roleLockNote =>
      'هذا الاختيار ثابت لهذا الحساب ولا يمكن تغييره لاحقاً.';

  @override
  String get verifyCode => 'تحقّق';

  @override
  String get phoneLabel => 'رقم الهاتف';

  @override
  String get phoneHint => 'مثال: 7X XXX XXXX · بدون الصفر في البداية';

  @override
  String get phoneInvalid => 'أدخل رقم جوال أردني من 9 أرقام يبدأ بـ 7.';

  @override
  String get termsPrefix => 'بالمتابعة، أنت توافق على ';

  @override
  String get termsLink => 'الشروط';

  @override
  String get termsAnd => ' و';

  @override
  String get privacyLink => 'سياسة الخصوصية';

  @override
  String get editPhone => 'تعديل';

  @override
  String get upcomingSession => 'جلستك القادمة';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get greetingMorning => 'صباح الخير';

  @override
  String get greetingEvening => 'مساء الخير';

  @override
  String get guest => 'ضيف';

  @override
  String get allSpecialties => 'الكل';

  @override
  String get noTherapistsYet => 'لا يوجد معالجون بعد';

  @override
  String get noTherapistsYetBody =>
      'سنعرض هنا المعالجين الأعلى تقييماً فور توفّرهم في منطقتك.';

  @override
  String get filterTitle => 'تصفية النتائج';

  @override
  String get therapistGender => 'جنس المعالج';

  @override
  String get sortNearestFirst => 'الأقرب أولاً';

  @override
  String get sortTopRatedFirst => 'الأعلى تقييماً';

  @override
  String get sortCheapestFirst => 'الأقل سعراً';

  @override
  String therapistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count معالج',
      many: '$count معالجاً',
      few: '$count معالجين',
      two: 'معالجان',
      one: 'معالج واحد',
      zero: 'لا يوجد معالجون',
    );
    return '$_temp0';
  }

  @override
  String applyWithCount(String results) {
    return 'تطبيق · $results';
  }

  @override
  String get showMap => 'عرض الخريطة';

  @override
  String get showList => 'عرض القائمة';

  @override
  String get noMatchTitle => 'لا يوجد معالجون يطابقون خياراتك';

  @override
  String get noMatchBody =>
      'جرّب كلمة أخرى، أو أزِل بعض الفلاتر لرؤية نتائج أكثر.';

  @override
  String get resetFilters => 'إعادة ضبط الفلاتر';

  @override
  String get femaleTherapist => 'معالِجة أنثى';

  @override
  String get maleTherapist => 'معالج ذكر';

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String get loadErrorTitle => 'تعذّر تحميل المعالجين';

  @override
  String get loadErrorBody => 'تحقّق من اتصالك ثم حاول مرة أخرى.';

  @override
  String get mapEmptyTitle => 'لا يوجد معالجون متاحون في هذه المنطقة';

  @override
  String get mapEmptyBody =>
      'نغطي حالياً معظم مناطق عمّان. جرّب جلسة عبر الإنترنت، أو حرّك الخريطة نحو منطقة قريبة.';

  @override
  String get widenSearch => 'توسيع البحث';

  @override
  String get locateMe => 'حدّد موقعي';

  @override
  String get licensedVerified => 'مرخّص من وزارة الصحة · تم التحقق';

  @override
  String ratingsCount(int count) {
    return '$count تقييماً';
  }

  @override
  String get yearsExperience => 'سنوات خبرة';

  @override
  String get homeSessions => 'جلسة منزلية';

  @override
  String sessionMinutes(int minutes) {
    return 'الجلسة · $minutes د';
  }

  @override
  String get saveTherapist => 'حفظ المعالج';

  @override
  String get profileLoadError => 'تعذّر تحميل الملف';

  @override
  String get noReviewsYet => 'لا توجد تقييمات بعد';

  @override
  String bookWith(String name) {
    return 'حجز موعد مع $name';
  }

  @override
  String stepOf(int step, int total) {
    return 'الخطوة $step من $total';
  }

  @override
  String plusTransport(String fee) {
    return '+ مواصلات $fee';
  }

  @override
  String get addressTitle => 'العنوان';

  @override
  String get addNewAddress => 'إضافة عنوان جديد';

  @override
  String get dayTitle => 'اليوم';

  @override
  String timeFor(String day) {
    return 'الوقت · $day';
  }

  @override
  String sessionLength(int minutes) {
    return 'جلسة $minutes دقيقة';
  }

  @override
  String get bookingFor => 'الحجز لـ';

  @override
  String get forMe => 'أنا';

  @override
  String get forFamily => 'فرد من العائلة';

  @override
  String get addMember => 'إضافة';

  @override
  String get notesForTherapist => 'ملاحظات للمعالج';

  @override
  String get optionalTag => '(اختياري)';

  @override
  String get slotTaken => 'هذا الموعد محجوز';

  @override
  String get noAddressYet => 'أضف عنواناً ليصلك المعالج.';

  @override
  String get onlineSessionCta => 'جلسة عبر الإنترنت';

  @override
  String get reviewTitle => 'مراجعة الحجز';

  @override
  String get rowWhen => 'الموعد';

  @override
  String get rowType => 'النوع';

  @override
  String get rowAddress => 'العنوان';

  @override
  String get rowPatient => 'المريض';

  @override
  String get costTitle => 'التكلفة';

  @override
  String get lateFeeLine => 'رسوم إلغاء متأخر';

  @override
  String get lateFeeCaption => 'من حجز سابق أُلغي متأخراً.';

  @override
  String get cashTitle => 'الدفع نقداً عند الوصول';

  @override
  String get cashBody => 'تُسلّم المبلغ للمعالج بعد الجلسة. لا حاجة لبطاقة.';

  @override
  String cancelPolicy(String time, int hours, String fee) {
    return 'الإلغاء مجاني حتى $time (قبل $hours ساعات). بعدها تُطبّق رسوم $fee د.أ.';
  }

  @override
  String get totalCash => 'المجموع · نقداً';

  @override
  String get confirmBooking => 'تأكيد الحجز';

  @override
  String get requestSentTitle => 'تم إرسال طلب الحجز';

  @override
  String get bookingConfirmedTitle => 'تم تأكيد الحجز';

  @override
  String requestSentBody(String name) {
    return 'أبلغنا $name بطلبك. يصلك التأكيد عادةً خلال 15 دقيقة.';
  }

  @override
  String get cash => 'نقداً';

  @override
  String autoReassignNote(String name) {
    return 'إذا لم يردّ $name في الوقت المحدد، ننقل طلبك تلقائياً لمعالج مناسب آخر ونُعلمك بذلك.';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes دقيقة';
  }
}
