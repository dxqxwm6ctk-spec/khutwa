import 'package:flutter/material.dart';

/// The screens' original colour names, each pointed at the matching token of
/// the new design system (light mode, see tokens.dart). New code should use
/// `context.k` instead; these go away as screens are rebuilt.
class KColors {
  KColors._();

  // accent (was teal)
  static const teal = Color(0xFF2F5B45); // accent
  static const tealDark = Color(0xFF244736); // accentStrong
  static const tealDarker = Color(0xFF244736); // accentStrong
  static const tealTint = Color(0xFFE3EBE5); // accentSoft

  // ink
  static const ink = Color(0xFF1C1B18); // ink
  static const muted = Color(0xFF57534A); // ink2
  static const mutedFaint = Color(0xFF767166); // ink3
  static const mutedFainter = Color(0xFF767166); // ink3
  static const bodyText = Color(0xFF57534A); // ink2

  // clay is kept for stars and badges; the tinted orange blocks become the
  // warning family, which is what they signalled (pending, fees owed).
  static const orange = Color(0xFFB4613D); // clay
  static const orangeTint = Color(0xFFF5EBD3); // warningSoft
  static const orangeBorder = Color(0xFFCFC8BB); // lineStrong
  static const orangeTextDark = Color(0xFF5E3E00); // warningInk
  static const orangeTextSoft = Color(0xFF7D5300); // warning

  // neutrals
  static const bg = Color(0xFFF6F4EF); // bg
  static const canvasBgTop = Color(0xFFEFECE5); // surfaceSunken
  static const canvasBgBottom = Color(0xFFEFECE5); // surfaceSunken
  static const cardBorder = Color(0xFFE4DFD5); // line
  static const cardBorderSoft = Color(0xFFE4DFD5); // line
  static const hoverBg = Color(0xFFEFECE5); // surfaceSunken
  static const surfaceMuted = Color(0xFFEFECE5); // surfaceSunken
  static const trackOff = Color(0xFFCFC8BB); // lineStrong
  static const dashedBorder = Color(0xFFCFC8BB); // lineStrong

  static const gold = Color(0xFFB4613D); // clay (stars)
  static const goldTint = Color(0xFFF5EBD3); // warningSoft

  static const error = Color(0xFFB0281F); // error
  static const errorTint = Color(0xFFF8E2DF); // errorSoft
  static const errorLine = Color(0xFFE9C4BF); // errorLine
  static const success = Color(0xFF2F5B45); // accent
  static const successTint = Color(0xFFE3EBE5); // accentSoft
  static const disabled = Color(0xFF767166); // ink3

  // provider (therapist) side
  static const tealNearBlack = Color(0xFF1C1B18); // ink
  static const orangeSoft = Color(0xFFE0906F); // clay, dark-surface value
  static const bgPage = Color(0xFFF6F4EF); // bg
  static const tealTintBorder = Color(0xFFCFC8BB); // lineStrong
  static const rowFill = Color(0xFFF6F4EF); // bg
  static const providerGold = Color(0xFFE0906F); // clay, dark-surface value
  static const accentOnDark = Color(0xFF8CC0A2); // accent, dark-surface value
}
