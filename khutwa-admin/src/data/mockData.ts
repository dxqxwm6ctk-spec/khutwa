import type { PriceSetting, TeamMember, ToggleSetting } from '../types';

export const checklistDefs: [string, string][] = [
  ['شهادة نقابة المهن الطبية المساندة', 'Allied-health syndicate certificate'],
  ['الهوية الوطنية', 'National ID'],
  ['شهادة الخبرة', 'Experience letter'],
  ['فحص السجل العدلي', 'Criminal record check'],
];
/** What the reviewer should confirm for each checklist item. */
export const checklistMetaDefs: [string, string][] = [
  ['تأكد من تاريخ الصلاحية', 'Check the expiry date'],
  ['مطابقة للاسم', 'Matches applicant name'],
  ['تطابق سنوات الخبرة المذكورة', 'Matches the stated years of experience'],
  ['صادر قبل ٣٠ يوماً', 'Issued within 30 days'],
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
