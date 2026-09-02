import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens lifted directly from the Khutwa Provider design canvas.
class AppColors {
  AppColors._();

  static const ink = Color(0xFF14312C); // dark text / brand-mark bg
  static const teal = Color(0xFF0E5F55); // primary
  static const tealDark = Color(0xFF0D231F);
  static const orange = Color(0xFFC7622F); // accent
  static const orangeSoft = Color(0xFFE7A87C);
  static const muted = Color(0xFF6B807C); // muted text
  static const mutedLight = Color(0xFF93A29F);
  static const mutedLighter = Color(0xFFA3B0AD);
  static const cardBorder = Color(0xFFE8E0D5);
  static const divider = Color(0xFFF0EAE0);
  static const bgCream = Color(0xFFF6F2EC);
  static const bgPage = Color(0xFFEBE4D9);
  static const bgPageAlt = Color(0xFFF4EFE6);
  static const tint = Color(0xFFE3EDE9); // teal tint bg
  static const tintBorder = Color(0xFFCFE1DB);
  static const orangeTint = Color(0xFFF8E7DB);
  static const orangeTintBorder = Color(0xFFEFD3C0);
  static const rowFill = Color(0xFFFBF8F3);
  static const chip = Color(0xFFF1EBE1);
  static const success = Color(0xFF2F7D5D);
  static const danger = Color(0xFFB3392F);
  static const gold = Color(0xFFF6D68A);
  static const trackOff = Color(0xFFD8D0C2);
}

class AppRadii {
  AppRadii._();
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 19.0;
  static const xl = 22.0;
  static const xxl = 26.0;
  static const round = 99.0;
}

class AppTheme {
  AppTheme._();

  static TextTheme _textTheme(bool arabic) {
    final base = arabic
        ? GoogleFonts.ibmPlexSansArabicTextTheme()
        : GoogleFonts.interTextTheme();
    return base.apply(bodyColor: AppColors.ink, displayColor: AppColors.ink);
  }

  static ThemeData light({required bool arabic}) {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.bgCream,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.teal,
        primary: AppColors.teal,
        secondary: AppColors.orange,
        surface: AppColors.bgCream,
      ),
      textTheme: _textTheme(arabic),
      fontFamily: arabic
          ? GoogleFonts.ibmPlexSansArabic().fontFamily
          : GoogleFonts.inter().fontFamily,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.ink,
      ),
      dividerColor: AppColors.divider,
      splashFactory: InkRipple.splashFactory,
    );
  }
}
