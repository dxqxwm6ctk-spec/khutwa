/// App copy in Arabic and English, mirroring the `S` dictionary in the
/// original design script. Each entry is [arabic, english].
class Strings {
  final bool arabic;
  const Strings(this.arabic);

  String _p(String ar, String en) => arabic ? ar : en;

  String get brand => _p('خِطوة', 'Khutwa');
  String get forTherapists => _p('للأخصائيين', 'FOR THERAPISTS');
  String get tagline => _p(
      'الجانب الآخر من خِطوة: يوم الأخصائي — الطلبات، الجدول، الجلسة، والأرباح.',
      'The other side of Khutwa: the therapist’s day — requests, schedule, live session and earnings.');
  String get getStarted => _p('ابدأ', 'Get started');
  String get greeting => _p('صباح الخير', 'Good morning');
  String get meName => _p('د. ليان الحداد', 'Dr. Lian Al-Haddad');
  String get meInitials => _p('ل.ح', 'LH');
  String get meSpec =>
      _p('إصابات رياضية وتأهيل الرُكبة — مرخّصة', 'Sports injuries & knee rehab — licensed');
  String get verified => _p('موثّقة', 'Verified');
  String get availOn => _p('متاحة لاستقبال الطلبات', 'Accepting requests');
  String get availOff => _p('غير متاحة اليوم', 'Not available today');
  String get availOnMeta =>
      _p('نطاق 8 كم من خلدا — حتى 5 زيارات باليوم', '8 km radius from Khalda — up to 5 visits a day');
  String get availOffMeta => _p(
      'ما رح توصلك طلبات جديدة لحد ما تفتح الإتاحة',
      'No new requests will reach you until you switch back on');
  String get statVisits => _p('زيارات اليوم', 'Visits today');
  String get statHours => _p('ساعات العمل', 'Hours booked');
  String get statToday => _p('أرباح اليوم', 'Earned today');
  String get newRequests => _p('طلبات جديدة', 'New requests');
  String get accept => _p('اقبل الطلب', 'Accept');
  String get decline => _p('ارفض', 'Decline');
  String get todaySchedule => _p('جدول اليوم', 'Today’s schedule');
  String get week => _p('الأسبوع', 'Week');
  String get gapTitle => _p('عندك فراغ 3:00–4:00', 'You have a 3:00–4:00 gap');
  String get gapSub => _p(
      'افتحه للحجز الفوري وزيد فرصة زيارة إضافية',
      'Open it for instant booking to pick up one more visit');
  String get open => _p('افتح', 'Open');
  String get stEnRoute => _p('في الطريق', 'En route');
  String get stNext => _p('التالي', 'Next');
  String get stDone => _p('مكتملة', 'Done');
  String get visitDetails => _p('تفاصيل الزيارة', 'Visit details');
  String get patientNote => _p('ملاحظة المريض', 'Patient note');
  String get attachments => _p('المرفقات', 'Attachments');
  String get navigate => _p('الملاحة', 'Navigate');
  String get reschedule => _p('إعادة جدولة', 'Reschedule');
  String get startSession => _p('ابدأ الجلسة', 'Start session');
  String get arrived => _p('وصلت — أبلغ المريض', 'I have arrived');
  String get rowPatient => _p('المريض', 'Patient');
  String get rowCondition => _p('الحالة', 'Condition');
  String get rowSession => _p('الجلسة', 'Session');
  String get rowAddress => _p('العنوان', 'Address');
  String get rowFee => _p('الأجر', 'Your fee');
  String get rowPay => _p('الدفع', 'Payment');
  String get sessionInProgress => _p('الجلسة جارية', 'Session in progress');
  String get elapsed => _p('الوقت المنقضي', 'TIME ELAPSED');
  String get protocol => _p('بروتوكول الجلسة', 'Session protocol');
  String get painScore => _p('مقياس الألم بعد الجلسة', 'Pain score after session');
  String get sessionNotes => _p('ملاحظات الجلسة', 'Session notes');
  String get notesPh => _p(
      'مثال: تحسّن واضح بمدى الحركة، تقليل التحميل بالجلسة القادمة.',
      'e.g. Clear improvement in range of motion, reduce loading next session.');
  String get endSession => _p('أنهِ الجلسة', 'End session');
  String get endHint =>
      _p('الإنهاء يفتح صفحة الخطة المنزلية وتحصيل الأجر', 'Ending opens the home plan and fee collection');
  String get wrapTitle => _p('الجلسة انتهت', 'Session complete');
  String get wrapSub => _p(
      'اكتب الخطة المنزلية واختر طريقة التحصيل — المريض بيستلم كل شي على واتساب.',
      'Write the home plan and confirm collection — the patient receives everything on WhatsApp.');
  String get wrapDuration => _p('المدة', 'Duration');
  String get wrapExercises => _p('التمارين المنجزة', 'Exercises done');
  String get wrapPain => _p('الألم بعد الجلسة', 'Pain after session');
  String get wrapNext => _p('الجلسة القادمة', 'Next session');
  String get homePlan => _p('الخطة المنزلية', 'Home plan');
  String get collect => _p('تحصيل الأجر', 'Fee collection');
  String get collectCash => _p('استلمت كاش', 'Cash received');
  String get collectCashMeta => _p('25 د.أ — إيصال تلقائي', '25 JOD — receipt sent automatically');
  String get collectApp => _p('تحصيل عبر التطبيق', 'Charge via app');
  String get collectAppMeta => _p('خصم من بطاقة المريض', 'Charged to the patient’s card');
  String get sendPlan => _p('أرسل الخطة وأغلق الزيارة', 'Send plan & close visit');
  String get schedule => _p('الجدول', 'Schedule');
  String get blockTime => _p('حجز وقت خاص', 'Block time');
  String get free => _p('فراغ متاح', 'Open slot');
  String get blocked => _p('وقت محجوب', 'Blocked');
  String get earnings => _p('الأرباح', 'Earnings');
  String get thisMonth => _p('هذا الشهر', 'This month');
  String get growth => _p('+18% عن آب', '+18% vs Aug');
  String get earnSessions => _p('جلسة هذا الشهر', 'Sessions this month');
  String get earnAvg => _p('متوسط الجلسة', 'Average per session');
  String get payoutTitle => _p('رصيد قابل للتحويل', 'Available to withdraw');
  String get payoutSub => _p('التحويل للحساب البنكي خلال يوم عمل', 'Bank transfer lands within one business day');
  String get withdraw => _p('حوّل', 'Withdraw');
  String get recentPayments => _p('آخر المدفوعات', 'Recent payments');
  String get paidCash => _p('كاش', 'Cash');
  String get paidCard => _p('بطاقة', 'Card');
  String get pending => _p('قيد المعالجة', 'Pending');
  String get settled => _p('محوّلة', 'Settled');
  String get myProfile => _p('ملفي', 'My profile');
  String get statRating => _p('التقييم', 'Rating');
  String get statTotal => _p('جلسة منزلية', 'Home sessions');
  String get statAccept => _p('نسبة القبول', 'Accept rate');
  String get language => _p('اللغة', 'Language');
  String get languageMeta => _p('عربي / English', 'عربي / English');
  String get rowAvail => _p('أوقات الإتاحة', 'Availability hours');
  String get rowAvailM => _p('السبت–الخميس، 9ص–9م', 'Sat–Thu, 9 AM–9 PM');
  String get rowZone => _p('نطاق الخدمة', 'Service area');
  String get rowZoneM => _p('8 كم من خلدا — 6 مناطق', '8 km from Khalda — 6 districts');
  String get rowSpec => _p('التخصصات', 'Specialties');
  String get rowSpecM => _p('5 حالات معتمدة', '5 approved conditions');
  String get rowLicense => _p('الترخيص والشهادات', 'Licence & certificates');
  String get rowLicenseM => _p('صالح حتى 2028', 'Valid until 2028');
  String get rowBank => _p('الحساب البنكي', 'Bank account');
  String get rowBankM => _p('البنك العربي ••7723', 'Arab Bank ••7723');
  String get rowHelp => _p('المساعدة والدعم', 'Help & support');
  String get rowHelpM => _p('فريق الأخصائيين — 8ص–10م', 'Therapist team — 8 AM–10 PM');
  String get autoAccept => _p('قبول تلقائي للطلبات', 'Auto-accept requests');
  String get autoAcceptMeta =>
      _p('يقبل الطلبات المطابقة لنطاقك وتخصصك', 'Accepts requests matching your area and specialty');
  String get version => _p('خِطوة للأخصائيين — الإصدار 1.4.0', 'Khutwa for Therapists — version 1.4.0');
  String get notifications => _p('الإشعارات', 'Notifications');
  String get tabToday => _p('اليوم', 'Today');
  String get tabSchedule => _p('الجدول', 'Schedule');
  String get tabEarnings => _p('الأرباح', 'Earnings');
  String get tabMe => _p('ملفي', 'Profile');
  String get glossKicker => _p('مرجع الترجمة', 'TRANSLATION REFERENCE');
  String get glossTitle => _p('مصطلحات تطبيق الأخصائي — عربي ↔ English', 'Therapist-app terms — Arabic ↔ English');
  String get glossSub => _p(
      'المصطلحات الخاصة بجانب الأخصائي، مكمّلة لمرجع تطبيق المريض.',
      'Terms specific to the therapist side, complementing the patient-app reference.');

  // Toasts
  String get tGap => _p('الفراغ صار متاح للحجز الفوري', 'The gap is now open for instant booking');
  String get tCall => _p('جارٍ الاتصال بالمريض…', 'Calling the patient…');
  String get tNav => _p('فتح الملاحة — 3.2 كم، 14 دقيقة', 'Opening navigation — 3.2 km, 14 min');
  String get tResched => _p('تم إرسال طلب إعادة الجدولة للمريض', 'Reschedule request sent to the patient');
  String get tAccept => _p('تم قبول الطلب وأُضيف لجدولك', 'Request accepted and added to your schedule');
  String get tDecline => _p('تم رفض الطلب — رح يوصل لأخصائي تاني', 'Request declined — it will pass to another therapist');
  String get tArrived => _p('تم إبلاغ المريض بوصولك', 'The patient has been notified you arrived');
  String get tWrap => _p('أُرسلت الخطة المنزلية والإيصال على واتساب', 'Home plan and receipt sent on WhatsApp');
  String get tBlock => _p('اختر الفترة التي بدك تحجبها', 'Pick the period you want to block');
  String get tPayout => _p('تحويل 185 د.أ للبنك العربي ••7723', 'Transferring 185 JOD to Arab Bank ••7723');
  String get tFile => _p('فتح المرفق', 'Opening attachment');
  String get tRow => _p('هذه الإعدادات تفتح شاشة مخصصة', 'This setting opens its own screen');

  String get painNone => _p('بدون ألم', 'No pain');
  String get painMild => _p('ألم خفيف — طبيعي بعد التقوية', 'Mild — normal after strengthening');
  String get painMod => _p('ألم متوسط — خفّف التحميل', 'Moderate — reduce loading');
  String get painHigh => _p('ألم شديد — أعد التقييم', 'Severe — reassess');

  String money(int v) => arabic ? '$v د.أ' : '$v JOD';
}
