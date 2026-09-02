import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'colors.dart';

/// Builds the app [ThemeData], picking IBM Plex Sans Arabic for Arabic
/// locales and Inter for English, matching the source design's font stack.
class AppTheme {
  AppTheme._();

  static ThemeData forLocale(Locale locale) {
    final isArabic = locale.languageCode == 'ar';
    final base = isArabic
        ? GoogleFonts.ibmPlexSansArabicTextTheme()
        : GoogleFonts.interTextTheme();

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: KColors.bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: KColors.teal,
        primary: KColors.teal,
        secondary: KColors.orange,
        surface: KColors.bg,
        error: KColors.error,
      ),
      textTheme: base.apply(bodyColor: KColors.ink, displayColor: KColors.ink),
      fontFamily: base.bodyMedium?.fontFamily,
      appBarTheme: const AppBarTheme(
        backgroundColor: KColors.bg,
        foregroundColor: KColors.ink,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: KColors.cardBorder),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: KColors.teal,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: KColors.ink,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: KColors.cardBorder),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: KColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: KColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: KColors.teal, width: 1.5),
        ),
        hintStyle: const TextStyle(color: KColors.mutedFaint),
      ),
      dividerTheme: const DividerThemeData(color: KColors.cardBorderSoft, thickness: 1),
    );
  }
}
