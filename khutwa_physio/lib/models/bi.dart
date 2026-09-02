/// A small bilingual string pair (Arabic / English), used throughout the
/// mock data model since almost all copy in this app is bilingual content
/// rather than static UI chrome.
class Bi {
  const Bi(this.ar, this.en);
  final String ar;
  final String en;

  /// Picks the correct string for [languageCode] ('ar' or anything else).
  String pick(String languageCode) => languageCode == 'ar' ? ar : en;
}

const _easternArabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

/// Converts every ASCII digit in [input] to an Eastern Arabic-Indic digit.
String arabicDigits(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= 48 && rune <= 57) {
      buffer.write(_easternArabicDigits[rune - 48]);
    } else {
      buffer.write(String.fromCharCode(rune));
    }
  }
  return buffer.toString();
}

/// Formats [n] for the given [languageCode], converting digits to
/// Eastern Arabic-Indic when Arabic.
String localizeNumber(num n, String languageCode) {
  final s = n is int ? n.toString() : n.toString();
  return languageCode == 'ar' ? arabicDigits(s) : s;
}
