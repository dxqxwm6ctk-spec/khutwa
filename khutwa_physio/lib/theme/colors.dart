import 'package:flutter/material.dart';

/// Khutwa design tokens, taken directly from the source design file.
class KColors {
  KColors._();

  static const teal = Color(0xFF0E5F55);
  static const tealDark = Color(0xFF0A4A42);
  static const tealDarker = Color(0xFF093F39);
  static const tealTint = Color(0xFFE3EDE9);

  static const ink = Color(0xFF14312C);
  static const muted = Color(0xFF6B807C);
  static const mutedFaint = Color(0xFF93A29F);
  static const mutedFainter = Color(0xFFA3B0AD);
  static const bodyText = Color(0xFF4F6663);

  static const orange = Color(0xFFC7622F);
  static const orangeTint = Color(0xFFF8E7DB);
  static const orangeBorder = Color(0xFFEFD3C0);
  static const orangeTextDark = Color(0xFF7A3A17);
  static const orangeTextSoft = Color(0xFF9A5A33);

  static const bg = Color(0xFFF6F2EC);
  static const canvasBgTop = Color(0xFFF4EFE6);
  static const canvasBgBottom = Color(0xFFE7DFD2);
  static const cardBorder = Color(0xFFE8E0D5);
  static const cardBorderSoft = Color(0xFFF0EAE0);
  static const hoverBg = Color(0xFFF1EBE1);
  static const surfaceMuted = Color(0xFFEFE9DE);
  static const trackOff = Color(0xFFD8D0C2);
  static const dashedBorder = Color(0xFFC4B9A8);

  static const gold = Color(0xFFC9A227);
  static const goldTint = Color(0xFFFBF0D3);

  static const error = Color(0xFFB3392F);
  static const errorTint = Color(0xFFFBEEEC);
  static const success = Color(0xFF2F7D5D);
  static const successTint = Color(0xFFEDF3EF);
  static const disabled = Color(0xFF9FB3AE);

  // ----- provider (therapist) side additions -----
  // Same design system as above; these are tokens used by the provider
  // screens that don't already have an equivalent-value token above.
  static const tealNearBlack = Color(0xFF0D231F); // provider AppColors.tealDark — gradient end, darker than tealDark
  static const orangeSoft = Color(0xFFE7A87C); // provider AppColors.orangeSoft
  static const bgPage = Color(0xFFEBE4D9); // provider AppColors.bgPage
  static const tealTintBorder = Color(0xFFCFE1DB); // provider AppColors.tintBorder
  static const rowFill = Color(0xFFFBF8F3); // provider AppColors.rowFill
  static const providerGold = Color(0xFFF6D68A); // provider AppColors.gold — lighter than KColors.gold, used as a stat-value accent on dark bg
}
