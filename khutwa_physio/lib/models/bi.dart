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

/// Returns [input] with Western digits. The design system uses Western
/// digits (0-9) in both Arabic and English; this is the one place to change
/// that if it ever differs per locale.
String localDigits(String input) => input;

/// Formats [n] for the given [languageCode]. Both languages use Western
/// digits (see [localDigits]).
String localizeNumber(num n, String languageCode) => localDigits(n.toString());
