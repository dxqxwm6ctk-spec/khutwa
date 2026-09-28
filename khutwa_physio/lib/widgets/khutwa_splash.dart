import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// The launch animation from the design handoff (Khutwa Splash): the lower
/// block rises, then the taller one; the clay dot drops onto the step with
/// a small settle; خِطوة and KHUTWA fade up beneath; then everything eases
/// out into the app background.
///
/// The native launch screens (Android, iOS, web) show the same plain
/// background, so the build starts from exactly what the OS drew. The
/// animation holds on the finished mark until [ready] (the session has
/// loaded), then plays the exit and calls [onDone].
class KhutwaSplash extends StatefulWidget {
  const KhutwaSplash({super.key, required this.ready, required this.onDone});

  final bool ready;
  final VoidCallback onDone;

  @override
  State<KhutwaSplash> createState() => _KhutwaSplashState();
}

/// Scene cues in seconds (Build 1.6 s, Word 0.9 s, Exit 0.6 s).
const _build = 0.0;
const _word = 1.6;
const _exit = 2.5;
const _total = 3.1;

/// The design is drawn on a 1170 × 2532 canvas (iPhone @3x).
const _canvasW = 1170.0;
const _canvasH = 2532.0;

class _Palette {
  const _Palette({required this.bg, required this.block, required this.dot, required this.word, required this.sub, this.exit});
  final Color bg, block, dot, word, sub;

  /// Colour the screen fades to on exit (the app background); null when it
  /// is already [bg].
  final Color? exit;
}

const _pine = _Palette(
  bg: Color(0xFF2F5B45),
  block: Color(0xFFF6F4EF),
  dot: Color(0xFFE0906F),
  word: Color(0xFFF6F4EF),
  sub: Color(0xB8F6F4EF),
  exit: Color(0xFFF6F4EF),
);
const _dark = _Palette(
  bg: Color(0xFF121412),
  block: Color(0xFF8CC0A2),
  dot: Color(0xFFE0906F),
  word: Color(0xFFECEAE4),
  sub: Color(0xFFB2AEA4),
);

double _p01(double t, double start, double dur) => ((t - start) / dur).clamp(0.0, 1.0);
double _easeOutCubic(double x) => 1 - math.pow(1 - x, 3).toDouble();
double _easeOutQuad(double x) => 1 - (1 - x) * (1 - x);
double _easeOutBack(double x) {
  const c1 = 1.70158, c3 = c1 + 1;
  return 1 + c3 * math.pow(x - 1, 3) + c1 * math.pow(x - 1, 2);
}

double _easeInOutCubic(double x) => x < .5 ? 4 * x * x * x : 1 - math.pow(-2 * x + 2, 3) / 2;

class _KhutwaSplashState extends State<KhutwaSplash> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3100));
  bool _held = false;
  bool _exiting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      // Reduced motion: start on the finished mark and only fade out.
      if (MediaQuery.of(context).disableAnimations) {
        _c.value = _exit / _total;
      } else {
        await _c.animateTo(_exit / _total);
      }
      _held = true;
      _maybeExit();
    });
  }

  @override
  void didUpdateWidget(KhutwaSplash old) {
    super.didUpdateWidget(old);
    _maybeExit();
  }

  Future<void> _maybeExit() async {
    if (!_held || !widget.ready || _exiting || !mounted) return;
    _exiting = true;
    await _c.animateTo(1);
    if (mounted) widget.onDone();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final p = dark ? _dark : _pine;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: p.bg),
      child: Semantics(
        label: 'خِطوة · Khutwa',
        // Material gives the text a proper default style (no debug underline).
        child: Material(
          color: p.bg,
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) => _frame(p, _c.value * _total),
          ),
        ),
      ),
    );
  }

  /// One frame at authored time [t], laid out on the design canvas and
  /// scaled to fit the screen (phones match the canvas aspect exactly).
  Widget _frame(_Palette p, double t) {
    final lo = _easeOutCubic(_p01(t, _build + .15, .45));
    final hi = _easeOutCubic(_p01(t, _build + .4, .5));
    final dT = _p01(t, _build + .85, .55);
    final dotY = -520 * (1 - _easeOutBack(dT));
    final land = _p01(t, _build + 1.25, .25);
    final squash = land > 0 && land < 1 ? math.sin(land * math.pi) * .06 : 0.0;
    final word = _easeOutQuad(_p01(t, _word, .5));
    final sub = _easeOutQuad(_p01(t, _word + .25, .5));
    final ex = _easeInOutCubic(_p01(t, _exit, .5));

    const m = 360.0;
    const markTop = 1020.0;
    const r = Radius.circular(16);

    Widget part({required double l, required double tp, required double w, required double h, required Widget child}) =>
        Positioned(left: l * m, top: tp * m, width: w * m, height: h * m, child: child);

    final mark = Transform(
      alignment: Alignment.bottomCenter,
      transform: Matrix4.diagonal3Values(1 + squash, 1 - squash, 1),
      child: SizedBox(
        width: m,
        height: m,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            part(
              // Tucked a hair under the taller block so no seam shows between them.
              l: .10, tp: .56, w: .385, h: .34,
              child: Transform(
                alignment: Alignment.bottomCenter,
                transform: Matrix4.diagonal3Values(1, lo, 1),
                child: DecoratedBox(decoration: BoxDecoration(color: p.block, borderRadius: const BorderRadius.only(topLeft: r, bottomLeft: r))),
              ),
            ),
            part(
              l: .48, tp: .24, w: .42, h: .66,
              child: Transform(
                alignment: Alignment.bottomCenter,
                transform: Matrix4.diagonal3Values(1, hi, 1),
                child: DecoratedBox(decoration: BoxDecoration(color: p.block, borderRadius: const BorderRadius.only(topRight: r, bottomRight: r))),
              ),
            ),
            if (dT > 0)
              part(
                l: .16, tp: .18, w: .22, h: .22,
                child: Transform.translate(
                  offset: Offset(0, dotY),
                  child: DecoratedBox(decoration: BoxDecoration(color: p.dot, shape: BoxShape.circle)),
                ),
              ),
          ],
        ),
      ),
    );

    final canvas = SizedBox(
      width: _canvasW,
      height: _canvasH,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(left: (_canvasW - m) / 2, top: markTop - m / 2 - 40 * word, child: mark),
          Positioned(
            left: 0,
            right: 0,
            top: markTop + m / 2 + 40 - 40 * word,
            child: Column(
              children: [
                Opacity(
                  opacity: word,
                  child: Transform.translate(
                    offset: Offset(0, (1 - word) * 30),
                    child: Text(
                      'خِطوة',
                      textDirection: TextDirection.rtl,
                      // Drawn to the canvas scale, not the reading size.
                      textScaler: TextScaler.noScaling,
                      style: GoogleFonts.readexPro(fontSize: 132, fontWeight: FontWeight.w600, height: 1.2, color: p.word),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Opacity(
                  opacity: sub,
                  child: Transform.translate(
                    offset: Offset(0, (1 - sub) * 20),
                    child: Text(
                      'KHUTWA',
                      textDirection: TextDirection.ltr,
                      textScaler: TextScaler.noScaling,
                      style: GoogleFonts.readexPro(fontSize: 44, fontWeight: FontWeight.w400, letterSpacing: 44 * .24, color: p.sub),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        Opacity(
          opacity: 1 - ex,
          child: Transform.scale(
            scale: 1 + .06 * ex,
            child: FittedBox(fit: BoxFit.contain, child: canvas),
          ),
        ),
        // Pine hands off to the light app background.
        if (p.exit != null && ex > 0) ColoredBox(color: p.exit!.withValues(alpha: ex)),
      ],
    );
  }
}
