// Display formats shared across screens. Digits are Western in both
// languages; money and times use tabular figures in the text theme.

const _monthsAr = [
  'كانون الثاني', 'شباط', 'آذار', 'نيسان', 'أيار', 'حزيران',
  'تموز', 'آب', 'أيلول', 'تشرين الأول', 'تشرين الثاني', 'كانون الأول',
];
const _monthsEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _monthsEnFull = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// A JOD amount with two decimals: `25.00`.
String money(num amount) => amount.toStringAsFixed(2);

/// The currency label: `د.أ` / `JOD`.
String currency(bool ar) => ar ? 'د.أ' : 'JOD';

/// `14 أيلول` / `14 Sep`.
String dayMonth(DateTime d, bool ar) => '${d.day} ${ar ? _monthsAr[d.month - 1] : _monthsEn[d.month - 1]}';

/// `أيلول 2026` / `September 2026`.
String monthYear(DateTime d, bool ar) => '${ar ? _monthsAr[d.month - 1] : _monthsEnFull[d.month - 1]} ${d.year}';

/// `4:00 م` / `4:00 PM`.
String clockTime(DateTime d, bool ar) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final suffix = d.hour < 12 ? (ar ? 'ص' : 'AM') : (ar ? 'م' : 'PM');
  return '$h:${d.minute.toString().padLeft(2, '0')} $suffix';
}

/// `اليوم` / `غداً` / `14 أيلول`, relative to [now].
String relativeDay(DateTime d, bool ar, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final diff = DateTime(d.year, d.month, d.day).difference(DateTime(n.year, n.month, n.day)).inDays;
  return switch (diff) {
    0 => ar ? 'اليوم' : 'Today',
    1 => ar ? 'غداً' : 'Tomorrow',
    _ => dayMonth(d, ar),
  };
}

/// A booking's short reference, e.g. `KH-8F2K1Q`, from its id.
String bookingRef(String id) =>
    id.isEmpty ? '—' : 'KH-${(id.length > 6 ? id.substring(id.length - 6) : id).toUpperCase()}';

const _titles = {'د.', 'د', 'دكتور', 'دكتورة', 'Dr.', 'Dr', 'dr.', 'dr'};

/// The words of a person's name without a leading title ("د.", "Dr.").
List<String> _nameParts(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  while (parts.length > 1 && _titles.contains(parts.first)) {
    parts.removeAt(0);
  }
  return parts;
}

/// Two-letter initials for an avatar: first and last name ("رامي العبادي" →
/// "رع"), ignoring a title and the article "ال".
String initialsOf(String name) {
  final parts = _nameParts(name);
  if (parts.isEmpty) return '?';
  // Skip the Arabic article: "العبادي" gives "ع", not "ا".
  String first(String w) => w.length > 2 && w.startsWith('ال') ? w.substring(2, 3) : w.substring(0, 1);
  if (parts.length == 1) return first(parts.first);
  return first(parts.first) + first(parts.last);
}

/// The first name, ignoring a title: "د. رامي العبادي" → "رامي".
String firstNameOf(String name) {
  final parts = _nameParts(name);
  return parts.isEmpty ? name : parts.first;
}
