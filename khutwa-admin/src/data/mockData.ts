import type {
  AlertItem,
  BookingRecord,
  ChartPoint,
  Complaint,
  District,
  Kpi,
  Leader,
  PriceSetting,
  QualityKpi,
  RatingBucket,
  TeamMember,
  ToggleSetting,
  Transaction,
  VerificationQueueItem,
} from '../types';

export const kpis: Kpi[] = [
  {
    label: ['إجمالي المبيعات', 'Gross bookings value'],
    value: 18.4,
    kind: 'kmoney',
    trendPct: 14,
    foot: ['٧٤٢ جلسة مكتملة', '742 completed sessions'],
    spark: [48, 62, 55, 70, 66, 78, 74, 82, 79, 92],
  },
  {
    label: ['صافي العمولة', 'Net commission'],
    value: 4.1,
    kind: 'kmoney',
    trendPct: 11,
    foot: ['متوسط العمولة ٢٢٪', '22% average take rate'],
    spark: [44, 52, 60, 56, 68, 64, 76, 72, 80, 86],
  },
  {
    label: ['أخصائيون نشطون', 'Active therapists'],
    value: 47,
    kind: 'count',
    trendPct: 6,
    foot: ['من أصل ٦١ موثّقاً', 'of 61 verified'],
    spark: [60, 58, 64, 68, 66, 72, 74, 78, 82, 88],
  },
  {
    label: ['نسبة تلبية الطلبات', 'Request fill rate'],
    value: 86,
    kind: 'pct',
    trendPct: -3,
    foot: ['٢٩ طلباً بدون تلبية', '29 requests went unfilled'],
    spark: [88, 92, 86, 90, 84, 88, 82, 86, 80, 78],
  },
];

const chartVals: [number, number][] = [
  [62, 6], [70, 4], [58, 9], [74, 5], [80, 3], [66, 7],
  [48, 4], [72, 6], [86, 5], [78, 8], [90, 4], [84, 6],
];
const chartDayLabels = ['21', '22', '23', '24', '25', '26', '27', '28', '29', '30', '31', '1'];

export const chart: ChartPoint[] = chartVals.map(([done, cancelled], i) => ({
  done,
  cancelled,
  label: [chartDayLabels[i], chartDayLabels[i]],
}));

export const districts: District[] = [
  [['خلدا', 'Khalda'], 94],
  [['عبدون', 'Abdoun'], 91],
  [['الجبيهة', 'Jubeiha'], 86],
  [['الرابية', 'Rabieh'], 78],
  [['تلاع العلي', "Tla' Al-Ali"], 58],
  [['ماركا', 'Marka'], 44],
].map(([name, pct]) => ({ name: name as [string, string], pct: pct as number }));

export const alerts: AlertItem[] = [
  {
    glyph: ['ط', '!'],
    title: ['٣ طلبات بدون تلبية', '3 requests unfilled'],
    body: ['ماركا وطبربور — منذ ٤٠ دقيقة', 'Marka and Tabarbour — 40 minutes ago'],
    action: ['وزّع', 'Assign'],
    hot: true,
    toastMsg: ['تم توزيع الطلبات على أقرب أخصائيين متاحين', 'Requests routed to the nearest available therapists'],
  },
  {
    glyph: ['ر', 'L'],
    title: ['ترخيص منتهٍ', 'Expired licence'],
    body: ['د. هيثم الرواشدة — انتهى قبل ٣ أيام', 'Dr. Haitham Al-Rawashdeh — expired 3 days ago'],
    action: ['أوقف', 'Suspend'],
    hot: true,
    toastMsg: ['تم إيقاف الحساب حتى تجديد الترخيص', 'Account suspended pending licence renewal'],
  },
  {
    glyph: ['ش', 'C'],
    title: ['شكوى بدرجة عالية', 'High-severity complaint'],
    body: ['حجز KH-٤٧٩٢ — تأخر ٥٥ دقيقة', 'Booking KH-4792 — 55 minutes late'],
    action: ['راجع', 'Review'],
    hot: false,
    toastMsg: ['فتح ملف الشكوى', 'Opening the complaint file'],
  },
  {
    glyph: ['د', '$'],
    title: ['٥ تحويلات معلّقة', '5 payouts pending'],
    body: ['بقيمة ٤١٢ د.أ — مستحقة اليوم', 'Worth 412 JOD — due today'],
    action: ['نفّذ', 'Run'],
    hot: false,
    toastMsg: ['جارٍ تنفيذ ٥ تحويلات بقيمة ٤١٢ د.أ', 'Running 5 payouts worth 412 JOD'],
  },
];

export const leaders: Leader[] = [
  { initials: ['م.ز', 'MZ'], name: ['د. محمود الزعبي', 'Dr. Mahmoud Al-Zoubi'], sessions: 118, rating: 4.7, gmv: 2360 },
  { initials: ['ل.ح', 'LH'], name: ['د. ليان الحداد', 'Dr. Lian Al-Haddad'], sessions: 96, rating: 4.9, gmv: 2400 },
  { initials: ['ع.ن', 'ON'], name: ['د. عمر النسور', 'Dr. Omar Al-Nsour'], sessions: 91, rating: 4.8, gmv: 2002 },
  { initials: ['س.ع', 'SA'], name: ['د. سارة العموش', 'Dr. Sara Al-Amoush'], sessions: 64, rating: 5.0, gmv: 1920 },
  { initials: ['ر.م', 'RM'], name: ['د. رند مصطفى', 'Dr. Rand Mustafa'], sessions: 52, rating: 4.9, gmv: 1456 },
];

export const bookings: BookingRecord[] = [
  { ref: 4821, tab: 'live', patientInitials: ['م.ع', 'MA'], patient: ['محمد العدوان', 'Mohammad Al-Adwan'], area: ['خلدا', 'Khalda'], therapist: ['د. ليان الحداد', 'Dr. Lian Al-Haddad'], spec: ['تأهيل الرُكبة', 'Knee rehab'], when: ['اليوم ٥:٣٠م', 'Today 5:30 PM'], pay: 'cash', amount: 28, status: 'live' },
  { ref: 4820, tab: 'live', patientInitials: ['ف.ح', 'FH'], patient: ['فادي حدادين', 'Fadi Haddadin'], area: ['الرابية', 'Rabieh'], therapist: ['د. عمر النسور', 'Dr. Omar Al-Nsour'], spec: ['ما بعد الجراحة', 'Post-surgery'], when: ['اليوم ٥:٠٠م', 'Today 5:00 PM'], pay: 'card', amount: 25, status: 'enRoute' },
  { ref: 4819, tab: 'upcoming', patientInitials: ['ن.ش', 'NS'], patient: ['نور الشوابكة', 'Noor Al-Shawabkeh'], area: ['عبدون', 'Abdoun'], therapist: ['د. سارة العموش', 'Dr. Sara Al-Amoush'], spec: ['تأهيل عصبي', 'Neuro rehab'], when: ['غداً ١١:٠٠ص', 'Tomorrow 11:00 AM'], pay: 'cliq', amount: 33, status: 'confirmed' },
  { ref: 4818, tab: 'upcoming', patientInitials: ['س.ق', 'SQ'], patient: ['سميرة القاسم', 'Samira Al-Qasem'], area: ['الجبيهة', 'Jubeiha'], therapist: ['د. محمود الزعبي', 'Dr. Mahmoud Al-Zoubi'], spec: ['آلام الظهر', 'Back pain'], when: ['الخميس ٤:٠٠م', 'Thursday 4:00 PM'], pay: 'cash', amount: 23, status: 'confirmed' },
  { ref: 4817, tab: 'issue', patientInitials: ['أ.خ', 'UK'], patient: ['أم خالد', 'Um Khaled'], area: ['ماركا', 'Marka'], therapist: ['—', '—'], spec: ['تأهيل ما بعد السكتة', 'Post-stroke rehab'], when: ['اليوم ٣:٠٠م', 'Today 3:00 PM'], pay: 'cash', amount: 33, status: 'unfilled' },
  { ref: 4792, tab: 'issue', patientInitials: ['ه.ق', 'HQ'], patient: ['هبة القضاة', 'Heba Al-Qudah'], area: ['طبربور', 'Tabarbour'], therapist: ['د. هيثم الرواشدة', 'Dr. Haitham Al-Rawashdeh'], spec: ['إصابات رياضية', 'Sports injuries'], when: ['أمس ٦:٠٠م', 'Yesterday 6:00 PM'], pay: 'card', amount: 28, status: 'disputed' },
  { ref: 4791, tab: 'done', patientInitials: ['ط.ص', 'TS'], patient: ['طارق صبيح', 'Tareq Sabeeh'], area: ['خلدا', 'Khalda'], therapist: ['د. ليان الحداد', 'Dr. Lian Al-Haddad'], spec: ['تأهيل الرُكبة', 'Knee rehab'], when: ['أمس ٥:٣٠م', 'Yesterday 5:30 PM'], pay: 'cash', amount: 28, status: 'done' },
  { ref: 4790, tab: 'done', patientInitials: ['أ.م', 'AM'], patient: ['أمل مرعي', 'Amal Marei'], area: ['دير غبار', 'Deir Ghbar'], therapist: ['د. رند مصطفى', 'Dr. Rand Mustafa'], spec: ['أطفال', 'Paediatrics'], when: ['أمس ١١:٠٠ص', 'Yesterday 11:00 AM'], pay: 'card', amount: 31, status: 'done' },
  { ref: 4789, tab: 'done', patientInitials: ['خ.ع', 'KA'], patient: ['خالد العمري', 'Khaled Al-Omari'], area: ['الرابية', 'Rabieh'], therapist: ['د. عمر النسور', 'Dr. Omar Al-Nsour'], spec: ['كسور', 'Fractures'], when: ['قبل يومين', '2 days ago'], pay: 'cash', amount: 25, status: 'done' },
];

export const verificationQueue: VerificationQueueItem[] = [
  { initials: ['ح.ط', 'HT'], name: ['د. حنين الطراونة', 'Dr. Haneen Al-Tarawneh'], spec: ['تأهيل عصبي وتوازن', 'Neuro rehab & balance'], stage: 'new', applied: ['تقدّم أمس', 'Applied yesterday'], docs: ['٤ من ٤ وثائق', '4 of 4 docs'], area: ['خلدا وعبدون', 'Khalda & Abdoun'], licence: ['PT-٢٠١٩-٤٤٨٢', 'PT-2019-4482'], experience: ['٦ سنوات — مستشفى الأردن', '6 years — Jordan Hospital'], requestedRate: 26, docsComplete: 4 },
  { initials: ['ب.ق', 'BQ'], name: ['د. باسل القضاة', 'Dr. Basel Al-Qudah'], spec: ['إصابات رياضية وكتف', 'Sports injuries & shoulder'], stage: 'review', applied: ['تقدّم قبل يومين', 'Applied 2 days ago'], docs: ['٣ من ٤ وثائق', '3 of 4 docs'], area: ['الجبيهة وتلاع العلي', "Jubeiha & Tla' Al-Ali"], licence: ['PT-٢٠٢١-١١٧٦', 'PT-2021-1176'], experience: ['٤ سنوات — عيادة خاصة', '4 years — private clinic'], requestedRate: 24, docsComplete: 3 },
  { initials: ['ز.ه', 'ZH'], name: ['د. زين الهزايمة', 'Dr. Zain Al-Hazaymeh'], spec: ['أطفال وتأخر النمو الحركي', 'Paediatrics & motor delay'], stage: 'docsMissing', applied: ['تقدّم قبل ٥ أيام', 'Applied 5 days ago'], docs: ['٢ من ٤ وثائق', '2 of 4 docs'], area: ['ماركا وطبربور', 'Marka & Tabarbour'], licence: ['PT-٢٠٢٢-٠٩٣٤', 'PT-2022-0934'], experience: ['٣ سنوات — مركز تأهيل', '3 years — rehab centre'], requestedRate: 22, docsComplete: 2 },
  { initials: ['و.ش', 'WS'], name: ['د. وسام الشرع', 'Dr. Wesam Al-Shara'], spec: ['ما بعد الجراحة والمفاصل', 'Post-surgical & joints'], stage: 'review', applied: ['تقدّم قبل أسبوع', 'Applied a week ago'], docs: ['٣ من ٤ وثائق', '3 of 4 docs'], area: ['عبدون ودير غبار', 'Abdoun & Deir Ghbar'], licence: ['PT-٢٠١٨-٧٧٢٣', 'PT-2018-7723'], experience: ['٩ سنوات — مستشفى الاستقلال', '9 years — Istiklal Hospital'], requestedRate: 28, docsComplete: 3 },
];

export const checklistDefs: [string, string][] = [
  ['شهادة نقابة المهن الطبية المساندة', 'Allied-health syndicate certificate'],
  ['الهوية الوطنية', 'National ID'],
  ['شهادة الخبرة', 'Experience letter'],
  ['فحص السجل العدلي', 'Criminal record check'],
];
export const checklistMetaDefs: [string, string][] = [
  ['سارية حتى ٢٠٢٨', 'Valid to 2028'],
  ['مطابقة للاسم', 'Matches applicant name'],
  ['مستشفى الأردن — ٦ سنوات', 'Jordan Hospital — 6 years'],
  ['صادر قبل ٣٠ يوماً', 'Issued within 30 days'],
];

export const payouts: Transaction[] = [
  { initials: ['ل.ح', 'LH'], name: ['د. ليان الحداد', 'Dr. Lian Al-Haddad'], meta: ['٨ جلسات — البنك العربي ••٧٧٢٣', '8 sessions — Arab Bank ••7723'], amount: 185, onHold: false },
  { initials: ['م.ز', 'MZ'], name: ['د. محمود الزعبي', 'Dr. Mahmoud Al-Zoubi'], meta: ['١١ جلسة — بنك الإسكان ••٤١٩٠', '11 sessions — Housing Bank ••4190'], amount: 214, onHold: false },
  { initials: ['ع.ن', 'ON'], name: ['د. عمر النسور', 'Dr. Omar Al-Nsour'], meta: ['٧ جلسات — كابيتال بنك ••٢٢٦٥', '7 sessions — Capital Bank ••2265'], amount: 143, onHold: false },
  { initials: ['ه.ر', 'HR'], name: ['د. هيثم الرواشدة', 'Dr. Haitham Al-Rawashdeh'], meta: ['موقوف — شكوى مفتوحة', 'On hold — open complaint'], amount: 56, onHold: true },
  { initials: ['ر.م', 'RM'], name: ['د. رند مصطفى', 'Dr. Rand Mustafa'], meta: ['٤ جلسات — البنك الأهلي ••٨٨٠١', '4 sessions — Ahli Bank ••8801'], amount: 112, onHold: false },
];

export const paySplit: { label: [string, string]; pct: number }[] = [
  { label: ['كاش', 'Cash'], pct: 68 },
  { label: ['بطاقة', 'Card'], pct: 24 },
  { label: ['CliQ', 'CliQ'], pct: 8 },
];

export const qualityKpis: QualityKpi[] = [
  { label: ['متوسط التقييم', 'Average rating'], value: ['٤٫٨', '4.8'], meta: ['من ١٤٨٢ تقييماً', 'from 1,482 reviews'], colorful: false },
  { label: ['الالتزام بالوقت', 'On-time rate'], value: ['٩١٪', '91%'], meta: ['وصول خلال ١٠ دقائق من الموعد', 'arrival within 10 min of slot'], colorful: true },
  { label: ['نسبة التكرار', 'Repeat rate'], value: ['٦٤٪', '64%'], meta: ['مرضى حجزوا أكثر من جلسة', 'patients booking more than once'], colorful: true },
  { label: ['نسبة الإلغاء', 'Cancellation rate'], value: ['٧٪', '7%'], meta: ['٥٨٪ منها بمبادرة المريض', '58% patient-initiated'], colorful: true },
];

export const ratingDist: RatingBucket[] = [
  { stars: 5, count: 1104, pct: 74 },
  { stars: 4, count: 252, pct: 17 },
  { stars: 3, count: 74, pct: 5 },
  { stars: 2, count: 30, pct: 2 },
  { stars: 1, count: 22, pct: 2 },
];

export const complaints: Complaint[] = [
  {
    title: ['تأخر ٥٥ دقيقة بدون إشعار', '55 minutes late, no notice'],
    meta: ['حجز KH-٤٧٩٢ — د. هيثم الرواشدة', 'Booking KH-4792 — Dr. Haitham Al-Rawashdeh'],
    body: ['المريض انتظر بدون تحديث على التطبيق، وألغى الجلسة بعد ساعة. طلب استرجاع كامل.', 'The patient waited with no in-app update and cancelled after an hour. Full refund requested.'],
    severity: 'high',
  },
  {
    title: ['خلاف على مبلغ الكاش', 'Cash amount dispute'],
    meta: ['حجز KH-٤٧٦٠ — د. عمر النسور', 'Booking KH-4760 — Dr. Omar Al-Nsour'],
    body: ['المريض يقول إنه دفع ٣٠ د.أ بدل ٢٥. الإيصال يظهر ٢٥ فقط.', 'Patient says he paid 30 JOD instead of 25. The receipt shows 25.'],
    severity: 'med',
  },
  {
    title: ['الخطة المنزلية ما وصلت', 'Home plan never arrived'],
    meta: ['حجز KH-٤٧٣١ — د. رند مصطفى', 'Booking KH-4731 — Dr. Rand Mustafa'],
    body: ['الجلسة انتهت بدون إرسال خطة التمارين على واتساب.', 'Session closed without the exercise plan being sent on WhatsApp.'],
    severity: 'low',
  },
];

export const zoneDefs: [string, string][] = [
  ['خلدا', 'Khalda'], ['عبدون', 'Abdoun'], ['الجبيهة', 'Jubeiha'], ['الرابية', 'Rabieh'],
  ['تلاع العلي', "Tla' Al-Ali"], ['ماركا', 'Marka'], ['طبربور', 'Tabarbour'], ['سحاب', 'Sahab'],
];

export const defaultActiveZones = [0, 1, 2, 3, 4, 5];

export const priceSettingsDefs: Omit<PriceSetting, 'value'>[] = [
  { key: 'home', label: ['عمولة الزيارة المنزلية', 'Home-visit commission'], meta: ['نسبة من قيمة الجلسة', 'Percentage of session value'], kind: 'pct', min: 5, max: 40, step: 1 },
  { key: 'online', label: ['عمولة المتابعة الأونلاين', 'Online follow-up commission'], meta: ['نسبة من قيمة الجلسة', 'Percentage of session value'], kind: 'pct', min: 5, max: 40, step: 1 },
  { key: 'travel', label: ['بدل مواصلات الأخصائي', 'Therapist travel allowance'], meta: ['يُضاف على فاتورة المريض', 'Added to the patient invoice'], kind: 'money', min: 0, max: 10, step: 1 },
  { key: 'cancel', label: ['رسم الإلغاء المتأخر', 'Late-cancellation fee'], meta: ['إلغاء أقل من ٣ ساعات', 'Cancelling under 3 hours'], kind: 'money', min: 0, max: 20, step: 1 },
];

export const defaultPrices: Record<PriceSetting['key'], number> = { home: 22, online: 15, travel: 3, cancel: 5 };

export const toggleDefs: ToggleSetting[] = [
  { key: 'cash', label: ['السماح بالدفع كاش', 'Allow cash payment'], meta: ['طريقة الدفع الأكثر استخداماً في عمّان', 'The most-used method in Amman'] },
  { key: 'auto', label: ['قبول تلقائي للطلبات المطابقة', 'Auto-assign matching requests'], meta: ['يوزّع الطلب على أقرب أخصائي متاح', 'Routes the request to the nearest available therapist'] },
  { key: 'plan', label: ['إلزام الخطة المنزلية', 'Require a home plan'], meta: ['ما تنغلق الزيارة بدون خطة مكتوبة', 'A visit cannot close without a written plan'] },
  { key: 'family', label: ['السماح بحجز أفراد العائلة', 'Allow family bookings'], meta: ['حجز لشخص آخر من نفس الحساب', 'Booking for someone else on the same account'] },
  { key: 'insurance', label: ['التحقق من التأمين قبل الحجز', 'Insurance check before booking'], meta: ['يعرض التغطية المتوقّعة للمريض', 'Shows the patient their expected coverage'] },
];

export const defaultToggles: Record<ToggleSetting['key'], boolean> = {
  cash: true, auto: false, plan: true, family: true, insurance: false,
};

export const team: (Omit<TeamMember, 'name'> & { name: [string, string] })[] = [
  { initials: ['ر.خ', 'RK'], name: ['رامي الخطيب', 'Rami Al-Khatib'], email: 'rami@khutwa.jo', role: ['مالك', 'Owner'], owner: true },
  { initials: ['د.ع', 'DA'], name: ['دانا العزة', 'Dana Al-Azza'], email: 'dana@khutwa.jo', role: ['تشغيل', 'Ops'], owner: false },
  { initials: ['ي.ب', 'YB'], name: ['يوسف بني هاني', 'Yousef Bani Hani'], email: 'yousef@khutwa.jo', role: ['مالية', 'Finance'], owner: false },
  { initials: ['ل.ص', 'LS'], name: ['لينا صوالحة', 'Lina Sawalha'], email: 'lina@khutwa.jo', role: ['دعم', 'Support'], owner: false },
];
