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
  String get welcomeTitle => 'علاج طبيعي على باب بيتك';

  @override
  String get welcomeSubtitle =>
      'احجز مع أخصائيي علاج طبيعي مرخّصين لزيارات منزلية في أي مكان في عمّان.';

  @override
  String get getStarted => 'ابدأ الآن';

  @override
  String get continueAsGuest => 'المتابعة كزائر';

  @override
  String get phoneEntryTitle => 'أدخل رقم هاتفك';

  @override
  String get phoneEntrySubtitle => 'سنرسل لك رمز التحقق';

  @override
  String get sendCode => 'إرسال الرمز';

  @override
  String get otpTitle => 'أدخل رمز التحقق';

  @override
  String get otpSubtitle => 'تم الإرسال إلى +962';

  @override
  String get resendCode => 'إعادة إرسال الرمز';

  @override
  String resendIn(int seconds) {
    return 'إعادة الإرسال خلال $seconds ث';
  }

  @override
  String get wrongCode => 'الرمز غير صحيح، حاول مجددًا';

  @override
  String get confirm => 'تأكيد';

  @override
  String get searchHint => 'ابحث عن حالة أو تخصص';

  @override
  String get filters => 'الفلاتر';

  @override
  String get specialty => 'التخصص';

  @override
  String get gender => 'الجنس';

  @override
  String get sortBy => 'الترتيب حسب';

  @override
  String get reset => 'إعادة تعيين';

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
  String get topRated => 'الأعلى تقييمًا';

  @override
  String get priceLowToHigh => 'السعر';

  @override
  String get noResults => 'لا يوجد أخصائيون مطابقون لفلاترك';

  @override
  String get quickSpecialtiesTitle => 'تصفح حسب التخصص';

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
  String get conditionsTreated => 'الحالات المعالجة';

  @override
  String get bookSession => 'احجز جلسة';

  @override
  String get sessionType => 'نوع الجلسة';

  @override
  String get homeVisit => 'زيارة منزلية';

  @override
  String get onlineSession => 'جلسة عن بعد';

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
      'مثال: رمز الدخول، ملاحظات مواقف السيارات، تفاصيل الحالة';

  @override
  String get sessionFee => 'رسوم الجلسة';

  @override
  String get transportFee => 'رسوم التنقل';

  @override
  String get discount => 'خصم العرض';

  @override
  String get total => 'الإجمالي';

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
  String get reference => 'الرقم المرجعي';

  @override
  String get trackSession => 'تتبع الجلسة';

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
  String get viewProfile => 'عرض الملف الشخصي';
}
