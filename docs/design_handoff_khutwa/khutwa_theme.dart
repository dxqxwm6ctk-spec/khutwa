// Khutwa theme starter — generated from the design handoff. Requires google_fonts.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

@immutable
class KhutwaColors extends ThemeExtension<KhutwaColors> {
  final Color bg, surface, surfaceSunken, line, lineStrong, ink, ink2, ink3;
  final Color accent, accentStrong, accentSoft, onAccent, clay;
  final Color info, infoSoft, warning, warningSoft, error, errorSoft;
  const KhutwaColors({
    required this.bg, required this.surface, required this.surfaceSunken, required this.line, required this.lineStrong,
    required this.ink, required this.ink2, required this.ink3, required this.accent, required this.accentStrong,
    required this.accentSoft, required this.onAccent, required this.clay, required this.info, required this.infoSoft,
    required this.warning, required this.warningSoft, required this.error, required this.errorSoft,
  });

  static const light = KhutwaColors(
    bg: Color(0xFFF6F4EF), surface: Color(0xFFFFFFFF), surfaceSunken: Color(0xFFEFECE5),
    line: Color(0xFFE4DFD5), lineStrong: Color(0xFFCFC8BB),
    ink: Color(0xFF1C1B18), ink2: Color(0xFF57534A), ink3: Color(0xFF767166),
    accent: Color(0xFF2F5B45), accentStrong: Color(0xFF244736), accentSoft: Color(0xFFE3EBE5), onAccent: Color(0xFFFFFFFF),
    clay: Color(0xFFB4613D), info: Color(0xFF2A5A86), infoSoft: Color(0xFFE2EAF3),
    warning: Color(0xFF7D5300), warningSoft: Color(0xFFF5EBD3), error: Color(0xFFB0281F), errorSoft: Color(0xFFF8E2DF),
  );

  static const dark = KhutwaColors(
    bg: Color(0xFF121412), surface: Color(0xFF1A1D1A), surfaceSunken: Color(0xFF232723),
    line: Color(0xFF2E332E), lineStrong: Color(0xFF3D433D),
    ink: Color(0xFFECEAE4), ink2: Color(0xFFB2AEA4), ink3: Color(0xFF8C887E),
    accent: Color(0xFF8CC0A2), accentStrong: Color(0xFFA8D1B8), accentSoft: Color(0xFF1D3328), onAccent: Color(0xFF0E1E16),
    clay: Color(0xFFE0906F), info: Color(0xFF8FB6DE), infoSoft: Color(0xFF1C2A38),
    warning: Color(0xFFE2B55E), warningSoft: Color(0xFF33290F), error: Color(0xFFEF8C82), errorSoft: Color(0xFF3A1E1B),
  );

  @override
  KhutwaColors copyWith() => this;
  @override
  KhutwaColors lerp(ThemeExtension<KhutwaColors>? other, double t) => t < .5 ? this : (other as KhutwaColors);
}

class KhutwaRadius { static const sm = 6.0, md = 10.0, lg = 14.0, sheet = 20.0; }
class KhutwaSpace { static const s1 = 4.0, s2 = 8.0, s3 = 12.0, s4 = 16.0, s5 = 20.0, s6 = 24.0, s8 = 32.0, s12 = 48.0; }

TextTheme _text(Color ink, bool arabic) {
  TextStyle s(double size, FontWeight w, double lhAr, double lhEn, [double tracking = 0]) => GoogleFonts.readexPro(
        fontSize: size, fontWeight: w, color: ink,
        height: (arabic ? lhAr : lhEn) / size,
        letterSpacing: arabic ? 0 : tracking * size,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
  return TextTheme(
    displaySmall: s(32, FontWeight.w600, 48, 40, -0.02),
    headlineSmall: s(24, FontWeight.w600, 36, 32, -0.01),
    titleLarge: s(20, FontWeight.w600, 30, 28, -0.01),
    titleMedium: s(17, FontWeight.w600, 26, 24),
    bodyLarge: s(17, FontWeight.w400, 28, 26),
    bodyMedium: s(15, FontWeight.w400, 24, 22),
    labelLarge: s(15, FontWeight.w500, 22, 20),
    bodySmall: s(13, FontWeight.w400, 20, 18),
    labelSmall: s(12, FontWeight.w500, 18, 16),
  );
}

ThemeData khutwaTheme({required bool dark, required bool arabic}) {
  final c = dark ? KhutwaColors.dark : KhutwaColors.light;
  final scheme = ColorScheme(
    brightness: dark ? Brightness.dark : Brightness.light,
    primary: c.accent, onPrimary: c.onAccent, primaryContainer: c.accentSoft, onPrimaryContainer: c.accentStrong,
    secondary: c.clay, onSecondary: Colors.white,
    error: c.error, onError: Colors.white, errorContainer: c.errorSoft,
    surface: c.surface, onSurface: c.ink, onSurfaceVariant: c.ink2,
    outline: c.lineStrong, outlineVariant: c.line,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.bg,
    textTheme: _text(c.ink, arabic),
    extensions: [c],
    dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(52), backgroundColor: c.accent, foregroundColor: c.onAccent,
      disabledBackgroundColor: c.surfaceSunken, disabledForegroundColor: c.ink3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KhutwaRadius.md)),
      textStyle: GoogleFonts.readexPro(fontSize: 16, fontWeight: FontWeight.w600),
    )),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(
      minimumSize: const Size(44, 44), foregroundColor: c.ink, side: BorderSide(color: c.lineStrong),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KhutwaRadius.md)),
      textStyle: GoogleFonts.readexPro(fontSize: 15, fontWeight: FontWeight.w500),
    )),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: c.surface,
      contentPadding: const EdgeInsetsDirectional.symmetric(horizontal: 14, vertical: 14),
      hintStyle: TextStyle(color: c.ink3),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(KhutwaRadius.md), borderSide: BorderSide(color: c.lineStrong)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(KhutwaRadius.md), borderSide: BorderSide(color: c.accent, width: 1.5)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(KhutwaRadius.md), borderSide: BorderSide(color: c.error, width: 1.5)),
    ),
    cardTheme: CardThemeData(
      color: c.surface, elevation: 0, margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KhutwaRadius.lg), side: BorderSide(color: c.line)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface, showDragHandle: true, dragHandleColor: c.lineStrong, dragHandleSize: const Size(36, 4),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(KhutwaRadius.sheet))),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.surface, indicatorColor: Colors.transparent, height: 64,
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(size: 24, color: s.contains(WidgetState.selected) ? c.accent : c.ink3)),
      labelTextStyle: WidgetStateProperty.resolveWith((s) => GoogleFonts.readexPro(fontSize: 12,
          fontWeight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w400,
          color: s.contains(WidgetState.selected) ? c.accent : c.ink3)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.accent : c.lineStrong),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.surface, contentTextStyle: TextStyle(color: c.ink, fontSize: 15),
      behavior: SnackBarBehavior.floating, elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: c.line)),
    ),
  );
}
