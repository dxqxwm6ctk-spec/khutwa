// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'خِطوة';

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
  String get phoneEntrySubtitle =>
      'سنرسل لك رمز تحقق من 6 أرقام على واتساب أو برسالة نصية.';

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
  String get stepOnTheWay => 'في الطريق';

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
  String get typeMessage => 'اكتب رسالة…';

  @override
  String get upcoming => 'القادمة';

  @override
  String get past => 'السابقة';

  @override
  String get track => 'تتبّع';

  @override
  String get reschedule => 'إعادة الجدولة';

  @override
  String get chat => 'محادثة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get rateSession => 'قيّم الجلسة';

  @override
  String get bookAgain => 'احجز مجدداً';

  @override
  String get receipt => 'الإيصال';

  @override
  String get noBookingsYet => 'لا توجد حجوزات بعد';

  @override
  String get myProfile => 'حسابي';

  @override
  String get myAddresses => 'عناويني';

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
  String therapistNote(String name) {
    return 'ملاحظة $name';
  }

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
  String get roleMismatchPatient =>
      'هذا الحساب مسجّل كمعالج — اختر «أنا معالج» للدخول.';

  @override
  String get roleMismatchTherapist =>
      'هذا الحساب مسجّل كمريض — اختر «أنا مريض» للدخول.';

  @override
  String get signInTitle => 'سجّل دخولك';

  @override
  String get signInSubtitlePatient =>
      'ادخل بخطوة واحدة. رقم هاتفك نطلبه لاحقاً فقط قبل أول حجز.';

  @override
  String get signInSubtitleTherapist =>
      'ادخل بخطوة واحدة. رقم هاتفك نطلبه لاحقاً فقط قبل إرسال طلب الانضمام.';

  @override
  String get continueWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get continueWithApple => 'المتابعة باستخدام Apple';

  @override
  String get appleSignInFailed =>
      'تعذّر تسجيل الدخول بحساب Apple، حاول مرة أخرى.';

  @override
  String get continueWithPhone => 'المتابعة برقم الهاتف';

  @override
  String get orDivider => 'أو';

  @override
  String get googleSignInFailed =>
      'تعذّر تسجيل الدخول بحساب Google، حاول مرة أخرى.';

  @override
  String get verifyPhoneTitle => 'تأكيد رقم هاتفك';

  @override
  String get verifyPhoneBodyBooking =>
      'خطوة أخيرة قبل الحجز: يحتاج المعالج رقماً مؤكَّداً للتواصل معك يوم الزيارة.';

  @override
  String get verifyPhoneBodyApply =>
      'خطوة أخيرة قبل الإرسال: يحتاج فريق خِطوة رقماً مؤكَّداً للتواصل معك بخصوص طلبك.';

  @override
  String get phoneTaken =>
      'هذا الرقم مرتبط بحساب خِطوة آخر. سجّل الخروج وادخل برقم الهاتف بدلاً من ذلك.';

  @override
  String get phoneVerifiedToast => 'تم تأكيد رقم هاتفك';

  @override
  String get phoneNotAdded => 'لم يُضف رقم هاتف بعد';

  @override
  String get addPhone => 'إضافة رقم';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountTitle => 'حذف حسابك نهائياً؟';

  @override
  String get deleteAccountBody =>
      'سيُحذف اسمك ورقمك وبريدك وعناوينك وأفراد عائلتك ومحادثاتك وإشعاراتك وملفاتك نهائياً ولا يمكن استرجاعها. تبقى سجلات الجلسات السابقة مجهولة الهوية لأغراض محاسبية فقط.';

  @override
  String get deleteAccountConfirm => 'حذف نهائي';

  @override
  String get deleteAccountDone => 'تم حذف حسابك';

  @override
  String get photoSectionTitle => 'صورتك الشخصية';

  @override
  String get photoStatusNone => 'لا توجد صورة بعد — الصورة تزيد ثقة المرضى بك';

  @override
  String get photoStatusPending => 'بانتظار موافقة فريق خِطوة';

  @override
  String get photoStatusLive => 'ظاهرة للمرضى في ملفك';

  @override
  String get photoStatusRejected => 'لم تتم الموافقة على آخر صورة';

  @override
  String get photoGuidelines =>
      'صورة احترافية تظهر للمرضى:\n• وجهك واضح ومتجه للكاميرا\n• خلفية فاتحة وبسيطة وإضاءة جيدة\n• لباس مهني (المريول أو لباس رسمي)\n• بدون فلاتر أو نظارات شمسية أو أشخاص آخرين';

  @override
  String get photoUpload => 'إضافة صورة';

  @override
  String get photoChange => 'تغيير الصورة';

  @override
  String get photoTake => 'التقاط صورة';

  @override
  String get photoGallery => 'اختيار من المعرض';

  @override
  String get photoPickFailed => 'تعذّر فتح الصورة، حاول مرة أخرى';

  @override
  String get photoConfirmTitle => 'إرسال الصورة للمراجعة؟';

  @override
  String get photoConfirmSend => 'إرسال للمراجعة';

  @override
  String get photoPickAnother => 'اختيار صورة أخرى';

  @override
  String get photoSent => 'أُرسلت صورتك — ستظهر للمرضى بعد موافقة فريق خِطوة';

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
  String get providerTabMe => 'الملف';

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

  @override
  String rateTitle(String name) {
    return 'كيف كانت جلستك مع $name؟';
  }

  @override
  String get rate1 => 'سيئة';

  @override
  String get rate2 => 'مقبولة';

  @override
  String get rate3 => 'جيدة';

  @override
  String get rate4 => 'جيدة جداً';

  @override
  String get rate5 => 'ممتازة';

  @override
  String get commentLabel => 'تعليق';

  @override
  String get rateFirstNameNote => 'يظهر تقييمك باسمك الأول فقط.';

  @override
  String get sendRating => 'إرسال التقييم';

  @override
  String get ratingSent => 'شكراً، وصل تقييمك';

  @override
  String get cancelTitle => 'إلغاء الحجز؟';

  @override
  String get cancelRequestTitle => 'إلغاء الطلب؟';

  @override
  String get cancelFreeBody => 'الإلغاء مجاني الآن، ولن تُضاف أي رسوم.';

  @override
  String cancelLateBody(int hours) {
    return 'الموعد بعد أقل من $hours ساعات، أي بعد انتهاء فترة الإلغاء المجاني.';
  }

  @override
  String cancelFeeWarning(String fee) {
    return 'ستُضاف رسوم $fee د.أ إلى حجزك القادم وتُدفع نقداً معه.';
  }

  @override
  String get keepBooking => 'الإبقاء على الحجز';

  @override
  String get cancelWithFee => 'إلغاء مع الرسوم';

  @override
  String get cancelRequest => 'إلغاء الطلب';

  @override
  String get rescheduleTitle => 'اختر موعداً جديداً';

  @override
  String currentTime(String when) {
    return 'الحالي: $when';
  }

  @override
  String rescheduleNote(String name) {
    return 'سنُبلغ $name بالموعد الجديد، وقد يحتاج لتأكيده.';
  }

  @override
  String confirmNewTime(String when) {
    return 'تأكيد الموعد الجديد · $when';
  }

  @override
  String get pickNewTime => 'اختر موعداً';

  @override
  String rescheduledToast(String name) {
    return 'تم تغيير الموعد وإبلاغ $name';
  }

  @override
  String get paidCash => 'دُفع نقداً';

  @override
  String get paymentTitle => 'الدفع';

  @override
  String get appointmentTitle => 'الموعد';

  @override
  String get attachments => 'المرفقات';

  @override
  String trackPendingTitle(String name) {
    return 'ننتظر ردّ $name على طلبك';
  }

  @override
  String get trackPendingBody => 'عادةً خلال 15 دقيقة. سنُعلمك فور القبول.';

  @override
  String trackConfirmedTitle(String name) {
    return '$name أكّد موعدك';
  }

  @override
  String get trackConfirmedBody => 'سنُعلمك عندما يكون في الطريق إليك.';

  @override
  String trackArrivedTitle(String name) {
    return '$name وصل';
  }

  @override
  String get trackArrivedBody => 'الجلسة تبدأ خلال دقائق.';

  @override
  String get trackInSessionTitle => 'الجلسة جارية';

  @override
  String get trackCancelledTitle => 'تم إلغاء الحجز';

  @override
  String trackDeclinedTitle(String name) {
    return 'تعذّر على $name قبول الطلب';
  }

  @override
  String get trackEndedBody => 'يمكنك الحجز مع معالج آخر متاح.';

  @override
  String get stepRequested => 'تم إرسال الطلب';

  @override
  String get stepAwaiting => 'بانتظار قبول المعالج';

  @override
  String get stepAccepted => 'مؤكد';

  @override
  String get stepBooked => 'تم الحجز';

  @override
  String get stepStarted => 'بدأت الجلسة';

  @override
  String get stepCompleted => 'مكتملة';

  @override
  String stepOnTheWayMeta(String name) {
    return 'نعرض موقع $name على الخريطة';
  }

  @override
  String requestExpiresIn(int minutes) {
    return 'ينتهي الطلب خلال $minutes دقيقة';
  }

  @override
  String get awaitingAcceptance => 'بانتظار القبول';

  @override
  String get etaLabel => 'الوصول المتوقع';

  @override
  String etaMeta(int minutes, String km) {
    return '$minutes دقيقة · $km كم';
  }

  @override
  String get afterTitle => 'انتهت الجلسة. سلامتك.';

  @override
  String get rowDuration => 'المدة';

  @override
  String get rowPainAfter => 'مستوى الألم بعد الجلسة';

  @override
  String get rowPaidCash => 'دُفع نقداً';

  @override
  String painOf10(int score, String band) {
    return '$score من 10 · $band';
  }

  @override
  String get painNone => 'لا ألم';

  @override
  String get painMild => 'خفيف';

  @override
  String get painModerate => 'متوسط';

  @override
  String get painSevere => 'شديد';

  @override
  String get homePlanReady => 'برنامجك المنزلي جاهز';

  @override
  String exercisesDaily(int count) {
    return '$count تمارين · يومياً';
  }

  @override
  String get rated => 'قيّمت هذه الجلسة';

  @override
  String get tabUpcoming => 'القادمة';

  @override
  String get tabPast => 'السابقة';

  @override
  String get noBookingsTitle => 'لا توجد حجوزات بعد';

  @override
  String get noBookingsBody => 'ابحث عن معالج قريب منك واحجز أول جلسة.';

  @override
  String get findTherapist => 'ابحث عن معالج';

  @override
  String get noPastTitle => 'لا توجد جلسات سابقة';

  @override
  String get noPastBody => 'ستظهر هنا جلساتك بعد انتهائها.';

  @override
  String get bookingsErrorTitle => 'تعذّر تحميل الحجوزات';

  @override
  String get bookingsErrorBody => 'حدث خطأ من جهتنا. حجوزاتك محفوظة ولم تتأثر.';

  @override
  String cancelledWithFee(String fee) {
    return 'ملغاة · رسوم $fee';
  }

  @override
  String get feeAddedNext => 'تُضاف الرسوم إلى حجزك القادم';

  @override
  String forPerson(String name) {
    return 'لـ$name';
  }

  @override
  String get sayHello => 'قل مرحباً';

  @override
  String chatEmptyBody(String name) {
    return 'المحادثة متاحة بينك وبين $name طوال فترة حجزكما. تصله رسالتك عند اتصاله.';
  }

  @override
  String get onlineNow => 'متصل الآن';

  @override
  String get offline => 'غير متصل';

  @override
  String get send => 'إرسال';

  @override
  String get messageSent => 'أُرسلت';

  @override
  String get notSent => 'لم يُرسل';

  @override
  String get messageRead => 'تمت القراءة';

  @override
  String get attachFile => 'إرفاق صورة أو ملف PDF';

  @override
  String get fileTooBig => 'الملف أكبر من 5 ميغابايت';

  @override
  String get openFileError => 'تعذّر فتح الملف';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String bookingContext(String ref, String when) {
    return 'حجز $ref · $when';
  }

  @override
  String get chatOpenError => 'تعذّر فتح المحادثة';

  @override
  String get noNotificationsTitle => 'لا توجد إشعارات';

  @override
  String get noNotificationsBody => 'سنُعلمك هنا بمواعيدك ورسائل معالجك.';

  @override
  String get yesterday => 'أمس';

  @override
  String get today => 'اليوم';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get homePlanTitle => 'البرنامج المنزلي';

  @override
  String fromTherapistSince(String name, String date) {
    return 'من $name · منذ $date';
  }

  @override
  String get thisWeek => 'هذا الأسبوع';

  @override
  String daysOf7(int count) {
    return '$count من 7 أيام';
  }

  @override
  String logTodayCount(int done, int total) {
    return 'تسجيل تقدّم اليوم · $done من $total';
  }

  @override
  String get loggedTodayTitle => 'سُجّل تقدّم اليوم';

  @override
  String loggedTodayBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوماً',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0 من 7 هذا الأسبوع. أحسنت.';
  }

  @override
  String loggedToast(String name) {
    return 'تم التسجيل. $name سيرى تقدّمك.';
  }

  @override
  String get noPlanTitle => 'لا يوجد برنامج بعد';

  @override
  String get noPlanBody => 'يرسل لك المعالج تمارينك المنزلية بعد أول جلسة.';

  @override
  String get signInForPlan => 'سجّل الدخول لعرض برنامجك';

  @override
  String get tickAtLeastOne => 'علّم تمريناً واحداً على الأقل';

  @override
  String removeMemberTitle(String name) {
    return 'حذف $name؟';
  }

  @override
  String get keep => 'إبقاء';

  @override
  String get remove => 'حذف';

  @override
  String get familyIntro => 'احجز جلسات لأفراد عائلتك، وتصلك أنت كل التحديثات.';

  @override
  String get familyUnavailable => 'الحجز للعائلة غير متاح حالياً';

  @override
  String get familyUnavailableBody =>
      'أوقفت إدارة خِطوة الحجز لأفراد العائلة مؤقتاً.';

  @override
  String get noFamilyTitle => 'لم تضف أحداً بعد';

  @override
  String get noFamilyBody => 'أضف أفراد عائلتك لتحجز لهم بسهولة.';

  @override
  String yearsOld(int age) {
    return '$age سنة';
  }

  @override
  String get addFamilyTitle => 'إضافة فرد من العائلة';

  @override
  String get save => 'حفظ';

  @override
  String get nameLabel => 'الاسم';

  @override
  String get relationLabel => 'صلة القرابة';

  @override
  String get otherRelation => 'آخر';

  @override
  String get relationHint => 'مثلاً: الجدة';

  @override
  String get ageLabel => 'العمر';

  @override
  String get familyFormError => 'أكمل الاسم وصلة القرابة والعمر.';

  @override
  String get myAccount => 'حسابي';

  @override
  String get edit => 'تعديل';

  @override
  String get addressesRow => 'العناوين';

  @override
  String get homePlanRow => 'البرنامج المنزلي';

  @override
  String exercisesCount(int count) {
    return '$count تمارين';
  }

  @override
  String get signInPrompt => 'سجّل دخولك لحجز الجلسات وحفظ عناوينك.';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get addYourName => 'أضف اسمك';

  @override
  String get noAddresses => 'لا توجد عناوين محفوظة';

  @override
  String get yourName => 'اسمك';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get cancelAction => 'إلغاء';

  @override
  String greetMorningName(String name) {
    return 'صباح الخير، $name';
  }

  @override
  String greetEveningName(String name) {
    return 'مساء الخير، $name';
  }

  @override
  String get acceptingRequests => 'أستقبل الطلبات';

  @override
  String get notAccepting => 'لا أستقبل طلبات';

  @override
  String get pausedNote =>
      'لن تصلك طلبات جديدة ولن يظهر ملفك في البحث. زياراتك المؤكدة لا تتأثر.';

  @override
  String get figVisits => 'زيارات اليوم';

  @override
  String get figHours => 'ساعات محجوزة';

  @override
  String get figCollected => 'المُحصّل اليوم';

  @override
  String get newRequests => 'طلبات جديدة';

  @override
  String get decline => 'رفض';

  @override
  String get accept => 'قبول';

  @override
  String get todaySchedule => 'جدول اليوم';

  @override
  String get stDone => 'تمت';

  @override
  String get stNext => 'التالية';

  @override
  String get stOnWay => 'في الطريق';

  @override
  String get stInSession => 'جارية';

  @override
  String get stConfirmed => 'مؤكدة';

  @override
  String get stArrived => 'وصلت';

  @override
  String get noVisitsToday => 'لا زيارات اليوم';

  @override
  String get noVisitsPaused =>
      'أعِد تشغيل استقبال الطلبات لتظهر للمرضى القريبين منك.';

  @override
  String get noVisitsOn => 'ستظهر هنا زياراتك المؤكدة لليوم.';

  @override
  String get startAccepting => 'استقبال الطلبات';

  @override
  String get homeShort => 'منزلية';

  @override
  String get onlineShort => 'أونلاين';

  @override
  String get requestExpired => 'انتهت المهلة';

  @override
  String visitAt(String time) {
    return 'زيارة $time';
  }

  @override
  String get rowCondition => 'الحالة';

  @override
  String get rowNote => 'ملاحظة';

  @override
  String get rowFee => 'أجرك';

  @override
  String get rowPayment => 'الدفع';

  @override
  String get cashFromPatient => 'نقداً من المريض';

  @override
  String feeBreakdown(String session) {
    return '$session جلسة';
  }

  @override
  String feeTransport(String fee) {
    return '$fee مواصلات';
  }

  @override
  String feeLate(String fee) {
    return '$fee رسوم سابقة';
  }

  @override
  String get navigate => 'توجيه';

  @override
  String get imOnMyWay => 'أنا في الطريق';

  @override
  String get iArrived => 'وصلت';

  @override
  String get startSession => 'ابدأ الجلسة';

  @override
  String get continueSession => 'متابعة الجلسة';

  @override
  String get sharingNote =>
      'تشارك موقعك مع المريض الآن. تتوقف المشاركة عند الوصول.';

  @override
  String get onWayToast => 'تم إبلاغ المريض، ويظهر موقعك له حتى الوصول';

  @override
  String get noAddressNav => 'لا يوجد عنوان للملاحة';

  @override
  String get visitDone => 'اكتملت الزيارة';

  @override
  String bookedBy(String name) {
    return 'الحجز لـ$name';
  }

  @override
  String startedPlanned(String time, int minutes) {
    return 'بدأت $time · المخطط $minutes د';
  }

  @override
  String get protocolTitle => 'بروتوكول الجلسة';

  @override
  String nOfM(int done, int total) {
    return '$done من $total';
  }

  @override
  String get painAfter => 'الألم بعد الجلسة';

  @override
  String get painSevereReassess => 'شديد — إعادة تقييم';

  @override
  String get endSession => 'إنهاء الجلسة';

  @override
  String get endHint => 'بعدها: البرنامج المنزلي واستلام الأجر';

  @override
  String get closeVisitTitle => 'إغلاق الزيارة';

  @override
  String get figDuration => 'المدة';

  @override
  String get figExercises => 'تمارين';

  @override
  String figPain(String band) {
    return 'الألم · $band';
  }

  @override
  String get atLeastOneRequired => 'مطلوب تمرين واحد على الأقل';

  @override
  String get searchLibrary => 'ابحث في مكتبة التمارين';

  @override
  String get catAll => 'الكل';

  @override
  String get catKnee => 'الركبة';

  @override
  String get catBack => 'الظهر';

  @override
  String get catShoulder => 'الكتف';

  @override
  String get catNeck => 'الرقبة';

  @override
  String get catBalance => 'التوازن';

  @override
  String get catGeneral => 'عام';

  @override
  String get doseEditorTitle => 'الجرعة';

  @override
  String get doseSets => 'المجموعات';

  @override
  String get doseReps => 'تكرار';

  @override
  String get doseHold => 'ثوانٍ';

  @override
  String get doseTimesPerDay => 'مرات يومياً';

  @override
  String get doseEdit => 'تعديل الجرعة';

  @override
  String get doseSave => 'حفظ الجرعة';

  @override
  String get feeCollection => 'استلام الأجر';

  @override
  String get totalDue => 'المجموع المطلوب';

  @override
  String receivedCash(String amount) {
    return 'استلمت نقداً — $amount د.أ';
  }

  @override
  String commissionNote(String pct, String amount) {
    return 'عمولة خِطوة ($pct%): $amount د.أ تُضاف لرصيدك المستحق';
  }

  @override
  String get sendAndClose => 'إرسال البرنامج وإغلاق الزيارة';

  @override
  String get confirmCashFirst => 'أكّد استلام المبلغ نقداً أولاً';

  @override
  String get pickOneExercise =>
      'اختر تمريناً واحداً على الأقل للبرنامج المنزلي';

  @override
  String minutesAbbr(int minutes) {
    return '$minutes د';
  }

  @override
  String get noExercisesFound => 'لا توجد تمارين مطابقة';

  @override
  String get scheduleTitle => 'الجدول';

  @override
  String get prevWeek => 'الأسبوع السابق';

  @override
  String get nextWeek => 'الأسبوع التالي';

  @override
  String get legendVisit => 'زيارة';

  @override
  String get legendOnline => 'عبر الإنترنت';

  @override
  String get legendBlocked => 'وقت محجوب';

  @override
  String get blockedShort => 'محجوب';

  @override
  String dayVisits(String day, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count زيارة',
      few: '$count زيارات',
      two: 'زيارتان',
      one: 'زيارة واحدة',
      zero: 'لا زيارات',
    );
    return '$day · $_temp0';
  }

  @override
  String get blockTime => 'حجب وقت';

  @override
  String get blockedWholeDay => 'محجوب · اليوم كاملاً';

  @override
  String blockedRange(String from, String to) {
    return 'محجوب · $from – $to';
  }

  @override
  String get noVisitsThisDay => 'لا زيارات في هذا اليوم';

  @override
  String get patientsSeeNothing => 'لن يرى المرضى أي مواعيد متاحة.';

  @override
  String get patientsCanBook => 'يمكن للمرضى الحجز في أوقاتك المتاحة.';

  @override
  String get wholeDay => 'اليوم كاملاً';

  @override
  String get fromLabel => 'من';

  @override
  String get toLabel => 'إلى';

  @override
  String blockRange(String from, String to) {
    return 'حجب $from – $to';
  }

  @override
  String get blockDay => 'حجب اليوم كاملاً';

  @override
  String blockConflict(String time) {
    return 'لديك زيارة مؤكدة $time في هذا الوقت. لن تُلغى، أعِد جدولتها مع المريض.';
  }

  @override
  String get timeBlocked => 'تم حجب الوقت';

  @override
  String get removeBlockTitle => 'إلغاء حجب هذا الوقت؟';

  @override
  String get endAfterStart => 'وقت النهاية بعد البداية';

  @override
  String get earningsTitle => 'الأرباح';

  @override
  String get sessionsLabel => 'جلسة';

  @override
  String get cashCollected => 'نقد مُحصّل';

  @override
  String get khutwaCommission => 'عمولة خِطوة';

  @override
  String get commissionDue => 'مستحقة';

  @override
  String get commissionThisMonth => 'هذا الشهر';

  @override
  String commissionRate(String pct) {
    return 'العمولة $pct% من المُحصّل · تُسدَّد لحساب خِطوة البنكي';
  }

  @override
  String get weeklyNet => 'أسبوعياً';

  @override
  String get recentPayments => 'آخر الدفعات';

  @override
  String commissionShort(String amount) {
    return 'عمولة $amount';
  }

  @override
  String get statusDue => 'مستحقة';

  @override
  String get statusPaid => 'مدفوعة';

  @override
  String get nothingOwedTitle => 'لا مستحقات عليك الآن';

  @override
  String get nothingOwedBody => 'سُدّدت كل عمولاتك. شكراً.';

  @override
  String get noPaymentsYet => 'لا توجد دفعات بعد';

  @override
  String get noPaymentsBody => 'تظهر هنا زياراتك المكتملة وما حصّلته منها.';

  @override
  String get chooseMonth => 'اختر الشهر';

  @override
  String monthPayments(String month) {
    return 'زيارات $month';
  }

  @override
  String get noPaymentsInMonth => 'لا زيارات مكتملة في هذا الشهر';

  @override
  String commissionDueOn(String date) {
    return 'تستحق $date';
  }

  @override
  String commissionOverdue(String amount) {
    return 'متأخرة · $amount';
  }

  @override
  String get autoAcceptTitle => 'قبول الطلبات تلقائياً';

  @override
  String get autoAcceptMeta => 'للطلبات ضمن منطقتك وتخصصك فقط';

  @override
  String get rowHours => 'ساعات التوفّر';

  @override
  String get rowSpecs => 'التخصصات';

  @override
  String get rowZone => 'منطقة الخدمة وموقع الانطلاق';

  @override
  String get rowLicense => 'الترخيص والشهادات';

  @override
  String get licenseVerified => 'موثّقة';

  @override
  String get licensePending => 'قيد المراجعة';

  @override
  String get documentsTitle => 'الترخيص والمستندات';

  @override
  String get documentsIntro =>
      'ارفع صوراً واضحة أو ملفات PDF. يراجعها فريق خِطوة قبل ظهور ملفك للمرضى.';

  @override
  String get docLicense => 'رخصة مزاولة المهنة';

  @override
  String get docCertificate => 'شهادة دورة الحجامة';

  @override
  String get docId => 'الهوية الشخصية';

  @override
  String get docDegree => 'الشهادة الجامعية';

  @override
  String get docClearance => 'شهادة عدم محكومية';

  @override
  String get docOther => 'مستندات أخرى';

  @override
  String get docNotUploaded => 'لم يُرفع بعد';

  @override
  String get docUpload => 'رفع';

  @override
  String get docAddOther => 'إضافة مستند';

  @override
  String get docUploaded => 'مرفوع';

  @override
  String get docRemoveConfirm => 'حذف هذا المستند؟';

  @override
  String get delete => 'حذف';

  @override
  String get rowBank => 'الحساب البنكي';

  @override
  String get helpRow => 'المساعدة والدعم';

  @override
  String get helpMeta => 'فريق خِطوة · 8 ص – 10 م';

  @override
  String get langName => 'العربية';

  @override
  String get updateBaseTitle => 'تحديث موقع الانطلاق؟';

  @override
  String get updateBaseBody =>
      'سنستخدم موقعك الحالي لحساب المسافات وتحديد الطلبات التي تصلك. يراه المرضى بدقة تقريبية (~1 كم).';

  @override
  String get useMyLocation => 'استخدم موقعي الحالي';

  @override
  String get baseUpdated => 'تم تحديث موقع الانطلاق';

  @override
  String homeSessionsCount(int count) {
    return '$count جلسة منزلية';
  }

  @override
  String appVersion(String v) {
    return 'الإصدار $v';
  }

  @override
  String get applyTitle => 'طلب الانضمام';

  @override
  String get applyDraftHeading => 'أكمل طلب انضمامك';

  @override
  String get applyDraftBody =>
      'ثلاث خطوات قصيرة، ثم يراجع فريق خِطوة طلبك. لن يظهر ملفك للمرضى قبل الموافقة.';

  @override
  String get applyStepDetails => 'المعلومات المهنية';

  @override
  String get applyStepDetailsDone => 'مكتملة';

  @override
  String get applyStepDetailsTodo => 'التخصص، الخبرة، المنطقة، الترخيص';

  @override
  String get applyStepDocs => 'المستندات';

  @override
  String applyStepDocsTodo(int count) {
    return '$count من 4 مرفوعة';
  }

  @override
  String get applyStepDocsDone => 'كل المستندات مرفوعة';

  @override
  String get applyStepSubmit => 'إرسال للمراجعة';

  @override
  String get applyStepSubmitTodo => 'بعد إكمال الخطوتين';

  @override
  String get applySubmit => 'إرسال الطلب للمراجعة';

  @override
  String get applyResubmit => 'إعادة إرسال الطلب';

  @override
  String get applySubmitConfirmTitle => 'إرسال الطلب؟';

  @override
  String get applySubmitConfirmBody =>
      'لن تستطيع تعديل المعلومات أثناء المراجعة. تأكد أنها صحيحة ومطابقة للمستندات.';

  @override
  String get applySend => 'إرسال';

  @override
  String get applySent => 'أُرسل طلبك للمراجعة';

  @override
  String get applyReviewHeading => 'طلبك قيد المراجعة';

  @override
  String get applyReviewBody =>
      'يراجع فريق خِطوة معلوماتك ومستنداتك، وعادةً خلال يومي عمل. سيصلك إشعار هنا وعلى واتساب فور القرار.';

  @override
  String applySubmittedOn(String date) {
    return 'أُرسل $date';
  }

  @override
  String get applyTimelineSent => 'استلمنا طلبك';

  @override
  String get applyTimelineReview => 'مراجعة المعلومات والمستندات';

  @override
  String get applyTimelineCall => 'قد نتصل بك لمقابلة قصيرة';

  @override
  String get applyTimelineLive => 'تفعيل ملفك واستقبال الطلبات';

  @override
  String get applyDocsHeading => 'طلبك يحتاج تعديلاً';

  @override
  String get applyDocsBody =>
      'راجع ملاحظة فريق خِطوة، وارفع المطلوب، ثم أعد إرسال الطلب.';

  @override
  String get applyReviewerNote => 'ملاحظة فريق خِطوة';

  @override
  String get applyRejectedHeading => 'تعذّر قبول طلبك';

  @override
  String get applyRejectedBody =>
      'نشكر اهتمامك بالانضمام إلى خِطوة. إن كان لديك استفسار أو معلومات جديدة، تواصل معنا.';

  @override
  String get applyContactSupport => 'تواصل مع الدعم';

  @override
  String get applyViewDetails => 'عرض المعلومات المرسلة';

  @override
  String get applyApproved => 'تم قبولك في خِطوة — أهلاً بك';

  @override
  String get applyRefresh => 'تحديث الحالة';

  @override
  String get applyDetailsTitle => 'المعلومات المهنية';

  @override
  String get applyFullName => 'الاسم الكامل كما في الرخصة';

  @override
  String get applyFullNameHint => 'مثال: د. ليان حداد';

  @override
  String get applyGender => 'الجنس';

  @override
  String get applyMale => 'ذكر';

  @override
  String get applyFemale => 'أنثى';

  @override
  String get applyCategory => 'مجال العمل';

  @override
  String get applySpecialty => 'عنوان التخصص';

  @override
  String get applySpecialtyHint => 'مثال: إصابات رياضية وتأهيل الركبة';

  @override
  String get applyBio => 'نبذة عنك';

  @override
  String get applyBioHint =>
      'خبرتك، الحالات التي تعالجها، وأسلوبك مع المرضى (20 حرفاً على الأقل)';

  @override
  String get applyExperience => 'سنوات الخبرة';

  @override
  String get applyPrice => 'سعر الجلسة المنزلية (د.أ)';

  @override
  String get applyPriceHint => 'بين 5 و 200';

  @override
  String get applyArea => 'منطقة الخدمة';

  @override
  String get applyAreaEmpty =>
      'لا توجد مناطق خدمة مفعّلة حالياً. تواصل مع الدعم.';

  @override
  String get applyLicenseNumber => 'رقم ترخيص مزاولة المهنة';

  @override
  String get applyLicenseExpiry => 'الترخيص ساري حتى';

  @override
  String get applyPickDate => 'اختر التاريخ';

  @override
  String get applySave => 'حفظ المعلومات';

  @override
  String get applySaved => 'تم حفظ المعلومات';

  @override
  String get applyRequired => 'مطلوب';

  @override
  String get applyNameShort => 'اكتب اسمك الكامل';

  @override
  String get applyBioShort => 'اكتب 20 حرفاً على الأقل';

  @override
  String get applyPriceRange => 'اكتب سعراً بين 5 و 200';

  @override
  String get applyExperienceRange => 'اكتب رقماً بين 0 و 50';

  @override
  String get applyLicenseExpired => 'يجب أن يكون الترخيص سارياً';

  @override
  String get applyLocked => 'لا يمكن تعديل المعلومات أثناء المراجعة.';

  @override
  String get supportChatRow => 'الدردشة مع الدعم';

  @override
  String get supportChatTitle => 'الدعم';

  @override
  String get supportPendingBanner =>
      'بانتظار أن يقبل فريق الدعم المحادثة — يمكنك إرسال حتى 3 رسائل حتى ذلك الحين.';

  @override
  String get supportClosedBanner => 'أُنهيت هذه المحادثة من قبل فريق الدعم.';

  @override
  String get supportStartNew => 'بدء محادثة جديدة';

  @override
  String get supportEmptyTitle => 'تحتاج مساعدة؟';

  @override
  String get supportEmptyBody =>
      'ابدأ محادثة مع فريق الدعم وسنعود إليك بأقرب وقت.';

  @override
  String get supportLimitReached =>
      'بانتظار قبول فريق الدعم — يمكنك الإرسال أكثر بعد ذلك';

  @override
  String get theme => 'المظهر';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeSystem => 'تلقائي';
}
