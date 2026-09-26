import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'tokens.dart';

/// Builds the app [ThemeData] from the Khutwa design system. Readex Pro is
/// used for both Arabic and English; only the line heights and English
/// letter-spacing change with the locale.
class AppTheme {
  AppTheme._();

  static ThemeData forLocale(Locale locale, {Brightness brightness = Brightness.light}) {
    final arabic = locale.languageCode == 'ar';
    final dark = brightness == Brightness.dark;
    final c = dark ? KhutwaColors.dark : KhutwaColors.light;
    final text = _textTheme(c.ink, arabic);
    final radiusMd = BorderRadius.circular(KRadius.md);

    OutlineInputBorder field(Color color, [double width = 1]) =>
        OutlineInputBorder(borderRadius: radiusMd, borderSide: BorderSide(color: color, width: width));

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: c.accent,
        onPrimary: c.onAccent,
        primaryContainer: c.accentSoft,
        onPrimaryContainer: c.accentStrong,
        secondary: c.clay,
        onSecondary: Colors.white,
        tertiary: c.info,
        onTertiary: Colors.white,
        error: c.error,
        onError: Colors.white,
        errorContainer: c.errorSoft,
        onErrorContainer: c.errorInk,
        surface: c.surface,
        onSurface: c.ink,
        onSurfaceVariant: c.ink2,
        surfaceContainerHighest: c.surfaceSunken,
        outline: c.lineStrong,
        outlineVariant: c.line,
        scrim: c.scrim,
      ),
      scaffoldBackgroundColor: c.bg,
      canvasColor: c.bg,
      textTheme: text,
      fontFamily: text.bodyMedium?.fontFamily,
      extensions: [c],
      splashFactory: NoSplash.splashFactory,
      iconTheme: IconThemeData(color: c.ink, size: 24),
      appBarTheme: AppBarTheme(
        backgroundColor: c.bg,
        foregroundColor: c.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: KSize.topBar,
        titleTextStyle: text.titleMedium,
      ),
      dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
      cardTheme: CardThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KRadius.lg),
          side: BorderSide(color: c.line),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: _primaryButton(c, text)),
      filledButtonTheme: FilledButtonThemeData(style: _primaryButton(c, text)),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.ink,
          minimumSize: const Size(KSize.minTouch, KSize.secondaryButton),
          side: BorderSide(color: c.lineStrong),
          shape: RoundedRectangleBorder(borderRadius: radiusMd),
          textStyle: text.labelLarge?.copyWith(fontSize: 15, fontWeight: FontWeight.w500),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.accent,
          minimumSize: const Size(KSize.minTouch, KSize.minTouch),
          shape: RoundedRectangleBorder(borderRadius: radiusMd),
          textStyle: text.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: c.ink,
          minimumSize: const Size(KSize.minTouch, KSize.minTouch),
          shape: RoundedRectangleBorder(borderRadius: radiusMd),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsetsDirectional.symmetric(horizontal: 14, vertical: 14),
        hintStyle: TextStyle(color: c.ink3),
        labelStyle: TextStyle(color: c.ink2, fontSize: 15, fontWeight: FontWeight.w500),
        errorStyle: TextStyle(color: c.error, fontSize: 13),
        border: field(c.lineStrong),
        enabledBorder: field(c.lineStrong),
        disabledBorder: field(c.line),
        focusedBorder: field(c.accent, 1.5),
        errorBorder: field(c.error, 1.5),
        focusedErrorBorder: field(c.error, 1.5),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surface,
        selectedColor: c.ink,
        disabledColor: c.surfaceSunken,
        side: BorderSide(color: c.lineStrong),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        labelStyle: text.bodyMedium?.copyWith(color: c.ink),
        secondaryLabelStyle: text.bodyMedium?.copyWith(color: c.bg),
        checkmarkColor: c.bg,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: c.scrim,
        showDragHandle: true,
        dragHandleColor: c.lineStrong,
        dragHandleSize: const Size(36, 4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(KRadius.sheet)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        barrierColor: c.scrim,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KRadius.dialog)),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyLarge?.copyWith(fontSize: 16, color: c.ink2),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        height: 64,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(size: 24, color: s.contains(WidgetState.selected) ? c.accent : c.ink3),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => text.labelSmall?.copyWith(
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w400,
            color: s.contains(WidgetState.selected) ? c.accent : c.ink3,
          ),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: c.surface,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: c.accent,
        unselectedItemColor: c.ink3,
        selectedLabelStyle: text.labelSmall?.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: text.labelSmall?.copyWith(fontWeight: FontWeight.w400),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.accent : c.lineStrong,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.accent : c.lineStrong,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.accent : Colors.transparent,
        ),
        checkColor: WidgetStatePropertyAll(c.onAccent),
        side: BorderSide(color: c.lineStrong, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.accent,
        linearTrackColor: c.surfaceSunken,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.surface,
        contentTextStyle: text.bodyMedium?.copyWith(color: c.ink),
        actionTextColor: c.accent,
        behavior: SnackBarBehavior.floating,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: c.line),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: c.ink,
        unselectedLabelColor: c.ink3,
        indicatorColor: c.ink,
        dividerColor: c.line,
        labelStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: text.labelLarge,
      ),
    );
  }

  static ButtonStyle _primaryButton(KhutwaColors c, TextTheme text) => ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size.fromHeight(KSize.primaryButton)),
        elevation: const WidgetStatePropertyAll(0),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(KRadius.md))),
        ),
        textStyle: WidgetStatePropertyAll(text.labelLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.w600)),
        backgroundColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.disabled)) return c.surfaceSunken;
          if (s.contains(WidgetState.pressed)) return c.accentStrong;
          return c.accent;
        }),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled) ? c.ink3 : c.onAccent,
        ),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      );

  /// The handoff type scale. Arabic gets taller line heights; English gets
  /// tighter tracking on the large sizes. Figures are tabular throughout so
  /// money and times line up.
  static TextTheme _textTheme(Color ink, bool arabic) {
    TextStyle s(double size, FontWeight weight, double lhAr, double lhEn, [double tracking = 0]) =>
        GoogleFonts.readexPro(
          fontSize: size,
          fontWeight: weight,
          color: ink,
          height: (arabic ? lhAr : lhEn) / size,
          letterSpacing: arabic ? 0 : tracking * size,
          fontFeatures: const [FontFeature.tabularFigures()],
        );

    return TextTheme(
      displayLarge: s(32, FontWeight.w600, 48, 40, -0.02), // display
      displayMedium: s(32, FontWeight.w600, 48, 40, -0.02),
      displaySmall: s(32, FontWeight.w600, 48, 40, -0.02),
      headlineLarge: s(24, FontWeight.w600, 36, 32, -0.01), // titleL
      headlineMedium: s(24, FontWeight.w600, 36, 32, -0.01),
      headlineSmall: s(24, FontWeight.w600, 36, 32, -0.01),
      titleLarge: s(20, FontWeight.w600, 30, 28, -0.01), // title
      titleMedium: s(17, FontWeight.w600, 26, 24), // headline
      titleSmall: s(15, FontWeight.w600, 22, 20),
      bodyLarge: s(17, FontWeight.w400, 28, 26), // bodyL, patient default
      bodyMedium: s(15, FontWeight.w400, 24, 22), // body, therapist
      bodySmall: s(13, FontWeight.w400, 20, 18), // caption
      labelLarge: s(15, FontWeight.w500, 22, 20), // label
      labelMedium: s(13, FontWeight.w500, 20, 18),
      labelSmall: s(12, FontWeight.w500, 18, 16), // micro
    );
  }
}
