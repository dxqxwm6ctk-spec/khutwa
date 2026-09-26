import 'package:flutter/material.dart';

/// Khutwa design system tokens (phase one), from
/// docs/design_handoff_khutwa/tokens.json. Every colour has a light and a
/// dark value; read them through `Theme.of(context).extension<KhutwaColors>()`
/// or the [KhutwaColorsX.k] shortcut.
@immutable
class KhutwaColors extends ThemeExtension<KhutwaColors> {
  const KhutwaColors({
    required this.bg,
    required this.surface,
    required this.surfaceSunken,
    required this.line,
    required this.lineStrong,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.accent,
    required this.accentStrong,
    required this.accentSoft,
    required this.onAccent,
    required this.clay,
    required this.info,
    required this.infoSoft,
    required this.warning,
    required this.warningSoft,
    required this.warningInk,
    required this.error,
    required this.errorSoft,
    required this.errorLine,
    required this.errorInk,
    required this.scrim,
  });

  /// App background (warm limestone).
  final Color bg;

  /// Cards, sheets, tab bar, inputs.
  final Color surface;

  /// Skeletons, info blocks, neutral chips.
  final Color surfaceSunken;

  /// Dividers, card borders.
  final Color line;

  /// Field and secondary-button borders.
  final Color lineStrong;

  /// Primary text and icons.
  final Color ink;

  /// Secondary text and labels.
  final Color ink2;

  /// Placeholders, meta, inactive tabs.
  final Color ink3;

  /// Primary action, active tab, success.
  final Color accent;

  /// Pressed state; text on [accentSoft].
  final Color accentStrong;

  /// Confirmed chip, tinted buttons, focus ring.
  final Color accentSoft;

  /// Text on an [accent] fill.
  final Color onAccent;

  /// Secondary colour: logo dot, stars, unread dots and badges only.
  final Color clay;

  /// On the way, arrived, live location.
  final Color info;
  final Color infoSoft;

  /// Pending, request countdown, fees owed.
  final Color warning;
  final Color warningSoft;

  /// Text on [warningSoft].
  final Color warningInk;

  /// Cancelled, failed, destructive actions.
  final Color error;
  final Color errorSoft;

  /// Border of destructive outline buttons.
  final Color errorLine;

  /// Title and body text inside an error block.
  final Color errorInk;

  /// Behind sheets and dialogs.
  final Color scrim;

  static const light = KhutwaColors(
    bg: Color(0xFFF6F4EF),
    surface: Color(0xFFFFFFFF),
    surfaceSunken: Color(0xFFEFECE5),
    line: Color(0xFFE4DFD5),
    lineStrong: Color(0xFFCFC8BB),
    ink: Color(0xFF1C1B18),
    ink2: Color(0xFF57534A),
    ink3: Color(0xFF767166),
    accent: Color(0xFF2F5B45),
    accentStrong: Color(0xFF244736),
    accentSoft: Color(0xFFE3EBE5),
    onAccent: Color(0xFFFFFFFF),
    clay: Color(0xFFB4613D),
    info: Color(0xFF2A5A86),
    infoSoft: Color(0xFFE2EAF3),
    warning: Color(0xFF7D5300),
    warningSoft: Color(0xFFF5EBD3),
    warningInk: Color(0xFF5E3E00),
    error: Color(0xFFB0281F),
    errorSoft: Color(0xFFF8E2DF),
    errorLine: Color(0xFFE9C4BF),
    errorInk: Color(0xFF7E1C16),
    scrim: Color(0x731C1B18), // rgba(28,27,24,.45)
  );

  static const dark = KhutwaColors(
    bg: Color(0xFF121412),
    surface: Color(0xFF1A1D1A),
    surfaceSunken: Color(0xFF232723),
    line: Color(0xFF2E332E),
    lineStrong: Color(0xFF3D433D),
    ink: Color(0xFFECEAE4),
    ink2: Color(0xFFB2AEA4),
    ink3: Color(0xFF8C887E),
    accent: Color(0xFF8CC0A2),
    accentStrong: Color(0xFFA8D1B8),
    accentSoft: Color(0xFF1D3328),
    onAccent: Color(0xFF0E1E16),
    clay: Color(0xFFE0906F),
    info: Color(0xFF8FB6DE),
    infoSoft: Color(0xFF1C2A38),
    warning: Color(0xFFE2B55E),
    warningSoft: Color(0xFF33290F),
    // The handoff gives no dark values for these three; the dark
    // foreground of the matching family keeps them readable.
    warningInk: Color(0xFFE2B55E),
    error: Color(0xFFEF8C82),
    errorSoft: Color(0xFF3A1E1B),
    errorLine: Color(0xFF5A2E29),
    errorInk: Color(0xFFEF8C82),
    scrim: Color(0x8C000000), // rgba(0,0,0,.55)
  );

  @override
  KhutwaColors copyWith() => this;

  @override
  KhutwaColors lerp(ThemeExtension<KhutwaColors>? other, double t) =>
      t < .5 || other is! KhutwaColors ? this : other;
}

extension KhutwaColorsX on BuildContext {
  /// The active theme's Khutwa colours.
  KhutwaColors get k => Theme.of(this).extension<KhutwaColors>() ?? KhutwaColors.light;
}

/// Corner radii.
class KRadius {
  KRadius._();

  /// Chips, tags, small segmented items.
  static const sm = 6.0;

  /// Buttons, fields, tiles.
  static const md = 10.0;

  /// Cards.
  static const lg = 14.0;

  /// Dialogs.
  static const dialog = 16.0;

  /// Bottom sheets, top corners only.
  static const sheet = 20.0;

  /// Status chips, quick replies, toggles, map pins.
  static const pill = 999.0;
}

/// 4-point spacing scale.
class KSpace {
  KSpace._();

  static const s0 = 2.0;
  static const s1 = 4.0;
  static const s2 = 8.0;
  static const s3 = 12.0;
  static const s4 = 16.0;
  static const s5 = 20.0;
  static const s6 = 24.0;
  static const s8 = 32.0;
  static const s12 = 48.0;

  /// Screen side margin.
  static const screen = 20.0;

  /// Card padding (14 in dense therapist cards).
  static const card = 16.0;
  static const cardDense = 14.0;
}

/// Fixed component sizes.
class KSize {
  KSize._();

  static const minTouch = 44.0;
  static const primaryButton = 52.0;
  static const secondaryButton = 44.0;
  static const topBar = 52.0;
  static const tabBar = 84.0;
}

/// Elevation. Borders come first; shadows only for floating elements.
class KShadow {
  KShadow._();

  /// Floating map cards, toasts, map buttons.
  static const e1 = [
    BoxShadow(color: Color(0x0F1C1B18), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x141C1B18), offset: Offset(0, 4), blurRadius: 12),
  ];

  /// Bottom sheets, always over the scrim.
  static const e2 = [
    BoxShadow(color: Color(0x1A1C1B18), offset: Offset(0, -8), blurRadius: 24),
  ];
}

/// Motion. No bounce, no parallax.
class KMotion {
  KMotion._();

  static const state = Duration(milliseconds: 160);
  static const sheet = Duration(milliseconds: 240);
  static const curve = Curves.easeOut;
}
