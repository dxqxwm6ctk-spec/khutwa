import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:khutwa_physio/theme/app_theme.dart';
import 'package:khutwa_physio/theme/tokens.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  test('light and dark themes carry the matching Khutwa colours', () {
    final light = AppTheme.forLocale(const Locale('ar'));
    final dark = AppTheme.forLocale(const Locale('ar'), brightness: Brightness.dark);
    expect(light.extension<KhutwaColors>(), same(KhutwaColors.light));
    expect(dark.extension<KhutwaColors>(), same(KhutwaColors.dark));
    expect(light.colorScheme.primary, const Color(0xFF2F5B45));
    expect(dark.colorScheme.primary, const Color(0xFF8CC0A2));
    expect(light.scaffoldBackgroundColor, const Color(0xFFF6F4EF));
  });

  test('both locales use Readex Pro with locale-specific line heights', () {
    final ar = AppTheme.forLocale(const Locale('ar')).textTheme;
    final en = AppTheme.forLocale(const Locale('en')).textTheme;
    expect(ar.bodyLarge!.fontFamily, startsWith('ReadexPro'));
    expect(en.bodyLarge!.fontFamily, startsWith('ReadexPro'));
    // bodyL: 17px, 28 line height in Arabic, 26 in English.
    expect(ar.bodyLarge!.fontSize! * ar.bodyLarge!.height!, closeTo(28, 0.01));
    expect(en.bodyLarge!.fontSize! * en.bodyLarge!.height!, closeTo(26, 0.01));
    expect(ar.displaySmall!.letterSpacing, 0);
    expect(en.displaySmall!.letterSpacing, closeTo(-0.64, 0.001));
  });
}
