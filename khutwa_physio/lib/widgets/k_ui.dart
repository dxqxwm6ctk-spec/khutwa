import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../models/visit_stage.dart';
import '../theme/tokens.dart';

export '../models/visit_stage.dart';

/// Core components of the Khutwa design system
/// (docs/design_handoff_khutwa/README.md, "Core components"). They read
/// colours from the theme so they follow light and dark mode.

bool _rtl(BuildContext context) => Directionality.of(context) == TextDirection.rtl;

/// The back chevron: points right in RTL, left in LTR.
IconData kBackIcon(BuildContext context) =>
    _rtl(context) ? TablerIcons.chevron_right : TablerIcons.chevron_left;

/// The "go forward" chevron used on list rows.
IconData kForwardIcon(BuildContext context) =>
    _rtl(context) ? TablerIcons.chevron_left : TablerIcons.chevron_right;

/// The "go forward" arrow (e.g. the "Next" chip), mirrored in RTL.
IconData kForwardArrow(BuildContext context) =>
    _rtl(context) ? TablerIcons.arrow_left : TablerIcons.arrow_right;

// ---------------------------------------------------------------------------
// Logo

/// "The step": two blocks forming a step up, with a clay dot above the lower
/// block. The mark never mirrors, so it is drawn in absolute coordinates.
class KLogoMark extends StatelessWidget {
  const KLogoMark({super.key, this.size = 32, this.onTile = false});

  final double size;

  /// The app-icon variant: a green tile with light blocks.
  final bool onTile;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final Color block, dot;
    if (onTile) {
      block = const Color(0xFFF6F4EF);
      dot = const Color(0xFFE0906F);
    } else {
      block = dark ? const Color(0xFF8CC0A2) : const Color(0xFF2F5B45);
      dot = dark ? const Color(0xFFE0906F) : const Color(0xFFB4613D);
    }
    final mark = CustomPaint(size: Size.square(size), painter: _StepPainter(block, dot));
    if (!onTile) return mark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF2F5B45),
        borderRadius: BorderRadius.circular(size * .225),
      ),
      child: Padding(padding: EdgeInsets.all(size * .14), child: CustomPaint(painter: _StepPainter(block, dot))),
    );
  }
}

class _StepPainter extends CustomPainter {
  _StepPainter(this.block, this.dot);

  final Color block;
  final Color dot;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final r = Radius.circular(w * .094); // 3px at 32
    final paint = Paint()..color = block;
    // Lower block, rounded on its outer (left) side only.
    canvas.drawRRect(
      RRect.fromRectAndCorners(Rect.fromLTWH(w * .10, h * .56, w * .38, h * .34), topLeft: r, bottomLeft: r),
      paint,
    );
    // Upper block, rounded on its outer (right) side only.
    canvas.drawRRect(
      RRect.fromRectAndCorners(Rect.fromLTWH(w * .48, h * .24, w * .42, h * .66), topRight: r, bottomRight: r),
      paint,
    );
    canvas.drawCircle(Offset(w * .27, h * .29), w * .11, Paint()..color = dot);
  }

  @override
  bool shouldRepaint(_StepPainter old) => old.block != block || old.dot != dot;
}

/// The mark plus the "خِطوة" / "Khutwa" wordmark.
class KLogo extends StatelessWidget {
  const KLogo({super.key, this.markSize = 32, this.fontSize = 22});

  final double markSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        KLogoMark(size: markSize),
        const SizedBox(width: 10),
        Text(
          ar ? 'خِطوة' : 'Khutwa',
          style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w600, color: context.k.ink, height: 1.2),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Buttons

/// 44×44 icon button with a 1px `line` border. [round] makes it a circle
/// (the home bell). [badge] shows the clay unread dot.
class KIconButton extends StatelessWidget {
  const KIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.badge = false,
    this.round = false,
    this.size = 44,
    this.borderColor,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final bool badge;
  final bool round;
  final double size;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final radius = round ? BorderRadius.circular(size) : BorderRadius.circular(KRadius.md);
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Material(
          color: k.surface,
          shape: RoundedRectangleBorder(borderRadius: radius, side: BorderSide(color: borderColor ?? k.line)),
          child: InkWell(
            borderRadius: radius,
            onTap: onPressed,
            child: SizedBox.square(
              dimension: size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(icon, size: 22, color: k.ink),
                  if (badge)
                    PositionedDirectional(
                      top: size * .22,
                      end: size * .24,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: k.clay,
                          shape: BoxShape.circle,
                          border: Border.all(color: k.surface, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The back button used in top bars: a 44px target with the mirrored
/// chevron and no border.
class KBackButton extends StatelessWidget {
  const KBackButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return IconButton(
      onPressed: onPressed,
      tooltip: ar ? 'رجوع' : 'Back',
      icon: Icon(kBackIcon(context), size: 24),
    );
  }
}

/// A primary button that shows a spinner and the "…" label while [loading].
class KPrimaryButton extends StatelessWidget {
  const KPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    if (loading) {
      return Opacity(
        opacity: .85,
        child: FilledButton(
          onPressed: () {},
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: k.onAccent),
              ),
              const SizedBox(width: 10),
              Text(ar ? 'جارٍ…' : 'Loading…'),
            ],
          ),
        ),
      );
    }
    return FilledButton(
      onPressed: onPressed,
      child: icon == null
          ? Text(label)
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [Icon(icon, size: 20), const SizedBox(width: 8), Flexible(child: Text(label))],
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// Top bar

/// Top bar: 52px tall, a 44px back button, a 17/600 title and optional
/// trailing meta (e.g. "Step 1 of 2").
class KTopBar extends StatelessWidget implements PreferredSizeWidget {
  const KTopBar({super.key, this.title, this.onBack, this.meta, this.actions = const []});

  final String? title;
  final VoidCallback? onBack;
  final String? meta;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(KSize.topBar);

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: KSize.topBar,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
          child: Row(
            children: [
              if (onBack != null) KBackButton(onPressed: onBack!) else const SizedBox(width: 12),
              const SizedBox(width: 4),
              Expanded(
                child: title == null
                    ? const SizedBox()
                    : Text(title!, style: Theme.of(context).textTheme.titleMedium, overflow: TextOverflow.ellipsis),
              ),
              if (meta != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 12),
                  child: Text(meta!, style: TextStyle(fontSize: 14, color: k.ink2)),
                ),
              ...actions,
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Status chips

/// A 28px pill with an icon and text; status colour never appears alone.
class KStatusChip extends StatelessWidget {
  const KStatusChip({super.key, required this.stage, this.label});

  final VisitStage stage;

  /// Overrides the default label, e.g. "On the way · 12 min".
  final String? label;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final (Color bg, Color fg, Color? border, IconData? icon) = switch (stage) {
      VisitStage.pending => (k.warningSoft, k.warning, null, TablerIcons.clock),
      VisitStage.confirmed => (k.accentSoft, k.accentStrong, null, TablerIcons.check),
      VisitStage.onTheWay => (k.infoSoft, k.info, null, TablerIcons.car),
      VisitStage.arrived => (k.infoSoft, k.info, null, TablerIcons.map_pin),
      VisitStage.inSession => (k.accent, k.onAccent, null, null),
      VisitStage.completed => (k.surfaceSunken, k.ink, null, TablerIcons.circle_check),
      VisitStage.cancelled => (k.errorSoft, k.error, null, TablerIcons.x),
      VisitStage.declined || VisitStage.expired => (Colors.transparent, k.ink2, k.lineStrong, null),
      VisitStage.unfilled => (k.surface, k.error, k.errorLine, TablerIcons.alert_triangle),
    };
    return Container(
      height: 28,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(KRadius.pill),
        border: border == null ? null : Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (stage == VisitStage.inSession)
            Container(width: 6, height: 6, decoration: BoxDecoration(color: fg, shape: BoxShape.circle))
          else if (icon != null)
            Icon(icon, size: 15, color: fg),
          if (icon != null || stage == VisitStage.inSession) const SizedBox(width: 6),
          Text(
            label ?? visitStageLabel(stage, ar),
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: fg, height: 1.2),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Surfaces

/// A `surface` card with a 1px `line` border and radius 14. [selected]
/// draws the 2px accent border.
class KCard extends StatelessWidget {
  const KCard({super.key, required this.child, this.padding = const EdgeInsets.all(KSpace.card), this.selected = false, this.onTap});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(KRadius.lg),
      side: BorderSide(color: selected ? k.accent : k.line, width: selected ? 2 : 1),
    );
    return Material(
      color: k.surface,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// A section title (18/600) with an optional trailing accent link.
class KSectionHeader extends StatelessWidget {
  const KSectionHeader({super.key, required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Row(
      children: [
        Expanded(child: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: k.ink))),
        if (action != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8), minimumSize: const Size(44, 36)),
            child: Text(action!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          ),
      ],
    );
  }
}

/// A round avatar with initials (or a photo once verified).
class KAvatar extends StatelessWidget {
  const KAvatar({super.key, required this.initials, this.size = 48, this.mine = false, this.photoUrl, this.headers});

  final String initials;
  final double size;

  /// Your own therapist: `accentSoft` background instead of `surfaceSunken`.
  final bool mine;

  /// A therapist's approved photo; the initials show while it loads, if it
  /// fails, or when there is none.
  final String? photoUrl;
  final Map<String, String>? headers;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final fallback = Text(
      initials,
      style: TextStyle(fontSize: size > 56 ? size * .3 : 17, fontWeight: FontWeight.w600, color: mine ? k.accentStrong : k.ink),
    );
    final px = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: mine ? k.accentSoft : k.surfaceSunken, shape: BoxShape.circle),
      child: photoUrl == null
          ? fallback
          : Image.network(
              photoUrl!,
              headers: headers,
              width: size,
              height: size,
              fit: BoxFit.cover,
              cacheWidth: px,
              frameBuilder: (_, child, frame, sync) => frame == null && !sync ? Center(child: fallback) : child,
              errorBuilder: (_, _, _) => Center(child: fallback),
            ),
    );
  }
}

/// A therapist list row: avatar, name + verified badge, specialty, a meta
/// line (clay star, rating, distance), "next available", and the price at
/// the trailing end. Rows sit on the background with a divider below.
class KTherapistRow extends StatelessWidget {
  const KTherapistRow({
    super.key,
    required this.initials,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.price,
    this.reviewCount,
    this.distance,
    this.nextAvailable,
    this.verified = true,
    this.divider = true,
    this.inlineSpecialty = false,
    this.onTap,
    this.photoUrl,
    this.unlicensed = false,
    this.student = false,
  });

  final String initials;
  final String? photoUrl;

  /// Dry cupping: not licensed by the Ministry of Health. Replaces the
  /// verified badge with a plain warning line.
  final bool unlicensed;

  /// A physiotherapy student: the warning says so.
  final bool student;
  final String name;
  final String specialty;
  final String rating;
  final String price;
  final String? reviewCount;
  final String? distance;
  final String? nextAvailable;
  final bool verified;
  final bool divider;

  /// Puts the specialty in the meta line (home) instead of on its own line
  /// under the name (search).
  final bool inlineSpecialty;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final meta = TextStyle(fontSize: 13, color: k.ink2, height: 1.4);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(border: divider ? Border(bottom: BorderSide(color: k.line)) : null),
        child: Row(
          children: [
            KAvatar(initials: initials, photoUrl: photoUrl),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: k.ink, height: 1.4),
                        ),
                      ),
                      if (verified && !unlicensed) ...[
                        const SizedBox(width: 5),
                        Icon(TablerIcons.rosette_discount_check, size: 16, color: k.accent),
                        const SizedBox(width: 2),
                        Text(ar ? 'موثّق' : 'Verified', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: k.accentStrong)),
                      ],
                    ],
                  ),
                  if (!inlineSpecialty) Text(specialty, style: meta.copyWith(fontSize: 14)),
                  if (unlicensed)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(TablerIcons.alert_triangle, size: 13, color: k.warning),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            student
                                ? (ar ? 'طالب · غير موثّق وغير مرخّص من وزارة الصحة' : 'Student · not verified or licensed by the Ministry of Health')
                                : (ar ? 'غير مرخّص من وزارة الصحة' : 'Not licensed by the Ministry of Health'),
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: k.warning, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 2),
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(TablerIcons.star_filled, size: 13, color: k.clay),
                          const SizedBox(width: 3),
                          Text(reviewCount == null ? rating : '$rating ($reviewCount)', style: meta),
                        ],
                      ),
                      if (inlineSpecialty) Text(specialty, style: meta),
                      if (distance != null) Text(distance!, style: meta),
                    ],
                  ),
                  if (nextAvailable != null && nextAvailable!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      '${ar ? 'أقرب موعد' : 'Next'}: $nextAvailable',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: k.accentStrong, height: 1.4),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(price, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: k.ink)),
                Text(ar ? 'د.أ' : 'JOD', style: TextStyle(fontSize: 12, color: k.ink3)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown on a dry cupping practitioner's profile and before booking one:
/// what the service is, that it isn't licensed by the Ministry of Health,
/// and what the Khutwa team did check instead.
class KCuppingNotice extends StatelessWidget {
  const KCuppingNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: k.warning.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: k.warning.withValues(alpha: .35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(TablerIcons.alert_triangle, size: 20, color: k.warning),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ar ? 'حجامة جافة — غير مرخّصة من وزارة الصحة' : 'Dry cupping — not licensed by the Ministry of Health',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: k.ink, height: 1.4),
                ),
                const SizedBox(height: 4),
                Text(
                  ar
                      ? 'كاسات شفط بدون جروح أو سحب دم. هذا الممارس ليس أخصائي علاج طبيعي مرخّصاً؛ تحقّق فريق خِطوة من هويته وشهادة تدريبه وخلوّ سجله من المحكومية. الحجامة ليست بديلاً عن العلاج الطبي — استشر طبيبك إن كانت لديك حالة صحية أو تتناول مميّعات الدم.'
                      : "Suction cups with no cuts or blood drawn. This practitioner isn't a licensed physiotherapist; the Khutwa team checked their ID, training certificate and clean criminal record. Cupping isn't a substitute for medical treatment — ask your doctor first if you have a health condition or take blood thinners.",
                  style: TextStyle(fontSize: 13, color: k.ink2, height: 1.6),
                ),
                const SizedBox(height: 8),
                Text(
                  ar ? kUnlicensedDisclaimerAr : kUnlicensedDisclaimerEn,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: k.ink, height: 1.6),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown on a physiotherapy student's profile and before booking them.
class KStudentNotice extends StatelessWidget {
  const KStudentNotice({super.key, this.university});

  final String? university;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final uni = university?.trim() ?? '';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: k.warning.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: k.warning.withValues(alpha: .35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(TablerIcons.school, size: 20, color: k.warning),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ar ? 'طالب علاج طبيعي — غير موثّق وغير معتمد من وزارة الصحة' : 'Physiotherapy student — not verified or licensed by the Ministry of Health',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: k.ink, height: 1.4),
                ),
                const SizedBox(height: 4),
                Text(
                  ar
                      ? 'لم يحصل بعد على ترخيص مزاولة المهنة. تحقّق فريق خِطوة من هويته وتسجيله الجامعي${uni.isEmpty ? '' : ' ($uni)'} وخلوّ سجله من المحكومية فقط. إن كانت حالتك تحتاج أخصائياً مرخّصاً فاختر معالجاً موثّقاً.'
                      : "They don't hold a practising licence yet. The Khutwa team only checked their ID, university enrolment${uni.isEmpty ? '' : ' ($uni)'} and clean criminal record. If your condition needs a licensed therapist, choose a verified one.",
                  style: TextStyle(fontSize: 13, color: k.ink2, height: 1.6),
                ),
                const SizedBox(height: 8),
                Text(
                  ar ? kUnlicensedDisclaimerAr : kUnlicensedDisclaimerEn,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: k.ink, height: 1.6),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Khutwa's disclaimer for practitioners not licensed by the Ministry of
/// Health — shown on their profile and accepted by the patient before
/// booking (the backend records when).
const kUnlicensedDisclaimerAr =
    'إخلاء مسؤولية: خِطوة منصة وسيطة فقط، وغير مسؤولة عن الخدمات التي يقدّمها ممارسون غير مرخّصين من وزارة الصحة، ولا عن أي ضرر أو مضاعفات تنتج عنها. يتحمّل الممارس المسؤولية الكاملة عن عمله.';
const kUnlicensedDisclaimerEn =
    "Disclaimer: Khutwa is only an intermediary platform and is not responsible for services provided by practitioners who aren't licensed by the Ministry of Health, or for any harm or complications resulting from them. The practitioner bears full responsibility for their work.";

// ---------------------------------------------------------------------------
// States

/// Empty state: a sunken circle with an icon, a title, one helpful sentence
/// and an optional next-action button. No illustrations.
class KEmptyState extends StatelessWidget {
  const KEmptyState({super.key, required this.icon, required this.title, required this.body, this.actionLabel, this.onAction});

  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(color: k.surfaceSunken, shape: BoxShape.circle),
            child: Icon(icon, size: 26, color: k.ink2),
          ),
          const SizedBox(height: 14),
          Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: k.ink)),
          const SizedBox(height: 6),
          Text(body, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: k.ink2, height: 1.6)),
          if (actionLabel != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

/// A skeleton block (radius 4, or a circle for avatars).
class KSkeleton extends StatelessWidget {
  const KSkeleton({super.key, this.width, required this.height, this.circle = false});

  final double? width;
  final double height;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: circle ? height : width,
      height: height,
      decoration: BoxDecoration(
        color: context.k.surfaceSunken,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(4),
      ),
    );
  }
}

/// A loading placeholder shaped like [KTherapistRow].
class KTherapistRowSkeleton extends StatelessWidget {
  const KTherapistRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.k.line))),
      child: const Row(
        children: [
          KSkeleton(height: 48, circle: true),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                KSkeleton(width: 140, height: 14),
                SizedBox(height: 8),
                KSkeleton(width: 200, height: 12),
                SizedBox(height: 8),
                KSkeleton(width: 110, height: 12),
              ],
            ),
          ),
          KSkeleton(width: 32, height: 20),
        ],
      ),
    );
  }
}

/// Error block: `errorSoft`, radius 12, an alert icon, title and body in
/// `errorInk`, and a white "Try again" button.
class KErrorBlock extends StatelessWidget {
  const KErrorBlock({super.key, required this.title, required this.body, this.onRetry});

  final String title;
  final String body;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: k.errorSoft, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(TablerIcons.alert_triangle, color: k.error, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: k.errorInk)),
                const SizedBox(height: 4),
                Text(body, style: TextStyle(fontSize: 14, color: k.errorInk, height: 1.5)),
                if (onRetry != null) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: onRetry,
                    style: OutlinedButton.styleFrom(backgroundColor: k.surface, foregroundColor: k.ink, side: BorderSide(color: k.errorLine)),
                    icon: const Icon(TablerIcons.refresh, size: 18),
                    label: Text(ar ? 'حاول مرة أخرى' : 'Try again'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Offline banner: 44px, `ink` fill, wifi-off icon.
class KOfflineBanner extends StatelessWidget {
  const KOfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: k.ink,
      child: Row(
        children: [
          Icon(TablerIcons.wifi_off, size: 18, color: k.bg),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              ar ? 'لا يوجد اتصال — نعرض آخر بيانات محفوظة' : 'No connection — showing the last saved data',
              style: TextStyle(fontSize: 14, color: k.bg),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Selection

/// Segmented control: a 1px `lineStrong` container, radius 10, padding 3;
/// the selected segment is an `ink` fill with light text.
class KSegmented<T> extends StatelessWidget {
  const KSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.height = 40,
    this.expand = false,
  });

  final List<(T, String)> segments;
  final T selected;
  final ValueChanged<T> onChanged;
  final double height;

  /// Stretches to the available width with equal segments.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Container(
      height: height,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: k.surface,
        border: Border.all(color: k.lineStrong),
        borderRadius: BorderRadius.circular(KRadius.md),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          for (final (value, label) in segments)
            Flexible(
              fit: expand ? FlexFit.tight : FlexFit.loose,
              child: Semantics(
                selected: value == selected,
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(value),
                  child: AnimatedContainer(
                    duration: KMotion.state,
                    curve: KMotion.curve,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: value == selected ? k.ink : Colors.transparent,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: value == selected ? k.bg : k.ink2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A 22px radio: a 7px accent ring when selected, a 2px `lineStrong` ring
/// when not.
class KRadioDot extends StatelessWidget {
  const KRadioDot({super.key, required this.selected, this.size = 22});

  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return AnimatedContainer(
      duration: KMotion.state,
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: k.surface,
        border: Border.all(color: selected ? k.accent : k.lineStrong, width: selected ? 7 : 2),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tab bar

/// Tab bar: `surface`, a 1px top `line`, equal columns, a 24px icon over a
/// 12px label. Active is `accent` with a bold label and no pill; inactive
/// is `ink3`. A clay dot marks badges.
class KTabBar extends StatelessWidget {
  const KTabBar({super.key, required this.items, required this.currentIndex, required this.onTap, this.badges = const {}});

  final List<(IconData, String)> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final Map<int, bool> badges;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Container(
      decoration: BoxDecoration(color: k.surface, border: Border(top: BorderSide(color: k.line))),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Semantics(
                    selected: i == currentIndex,
                    button: true,
                    label: items[i].$2,
                    excludeSemantics: true,
                    child: InkResponse(
                      onTap: () => onTap(i),
                      containedInkWell: true,
                      highlightShape: BoxShape.rectangle,
                      child: SizedBox(
                        height: 52,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Icon(items[i].$1, size: 24, color: i == currentIndex ? k.accent : k.ink3),
                                if (badges[i] == true)
                                  PositionedDirectional(
                                    top: -1,
                                    end: -3,
                                    child: Container(
                                      width: 9,
                                      height: 9,
                                      decoration: BoxDecoration(
                                        color: k.clay,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: k.surface, width: 1.5),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              items[i].$2,
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.3,
                                fontWeight: i == currentIndex ? FontWeight.w600 : FontWeight.w400,
                                color: i == currentIndex ? k.accent : k.ink3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Chips

/// Selection chip: 40px, radius 8. Selected is an `ink` fill with light
/// text; unselected is `surface` with a 1px `lineStrong` border.
class KChoiceChip extends StatelessWidget {
  const KChoiceChip({super.key, required this.label, required this.selected, required this.onTap, this.icon});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? k.ink : k.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: selected ? k.ink : k.lineStrong),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[Icon(icon, size: 18, color: selected ? k.bg : k.ink), const SizedBox(width: 6)],
                Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: selected ? k.bg : k.ink)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// An active filter: an `ink` pill with a remove (x) button.
class KFilterChip extends StatelessWidget {
  const KFilterChip({super.key, required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Semantics(
      button: true,
      label: ar ? 'إزالة $label' : 'Remove $label',
      excludeSemantics: true,
      child: Material(
        color: k.ink,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onRemove,
          child: Container(
            height: 32,
            padding: const EdgeInsetsDirectional.only(start: 12, end: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: k.bg)),
                const SizedBox(width: 6),
                Icon(TablerIcons.x, size: 15, color: k.bg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom sheet

/// Opens a bottom sheet over the scrim with the 240ms slide-up.
Future<T?> showKSheet<T>(BuildContext context, {required WidgetBuilder builder}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    sheetAnimationStyle: const AnimationStyle(duration: KMotion.sheet, reverseDuration: KMotion.state),
    builder: builder,
  );
}

/// The body of a bottom sheet: a 20/600 title with a 44px close button,
/// scrollable content, and an optional action row (a 1:2 grid of
/// secondary and primary).
class KSheet extends StatelessWidget {
  const KSheet({super.key, required this.title, required this.child, this.secondary, this.primary});

  final String title;
  final Widget child;
  final Widget? secondary;
  final Widget? primary;

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 8, 8),
            child: Row(
              children: [
                Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
                IconButton(
                  tooltip: ar ? 'إغلاق' : 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(TablerIcons.x, size: 24),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: child,
            ),
          ),
          if (primary != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Row(
                children: [
                  if (secondary != null) ...[Expanded(child: secondary!), const SizedBox(width: 10)],
                  Expanded(flex: 2, child: primary!),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A small section label inside sheets and forms (14/500 `ink2`).
class KLabel extends StatelessWidget {
  const KLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: context.k.ink2)),
      );
}

// ---------------------------------------------------------------------------
// Rating and sticky bar

/// Five stars: clay filled, `lineStrong` empty.
class KStars extends StatelessWidget {
  const KStars({super.key, required this.stars, this.size = 13});

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Semantics(
      label: '$stars/5',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            Icon(TablerIcons.star_filled, size: size, color: i <= stars ? k.clay : k.lineStrong),
        ],
      ),
    );
  }
}

/// Sticky bottom action bar: `surface`, a 1px top `line`, padding
/// 12/20/30; a summary (label 13 `ink2`, value 18/600) beside a flex-1
/// primary button.
class KStickyBar extends StatelessWidget {
  const KStickyBar({super.key, this.label, this.value, required this.action});

  final String? label;
  final String? value;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Container(
      decoration: BoxDecoration(color: k.surface, border: Border(top: BorderSide(color: k.line))),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(KSpace.screen, 12, KSpace.screen, 0),
          child: Row(
            children: [
              if (value != null) ...[
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (label != null) Text(label!, style: TextStyle(fontSize: 13, color: k.ink2)),
                    Text(value!, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: k.ink)),
                  ],
                ),
                const SizedBox(width: 16),
              ],
              Expanded(child: action),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Fields

/// A text field with its label above (15/500). Focus and error borders come
/// from the input theme; [error] shows below with an alert icon.
class KField extends StatelessWidget {
  const KField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.error,
    this.keyboardType,
    this.maxLines = 1,
    this.onChanged,
    this.textInputAction,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? error;
  final TextInputType? keyboardType;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: k.ink)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          onChanged: onChanged,
          textInputAction: textInputAction,
          style: TextStyle(fontSize: 16, color: k.ink),
          decoration: InputDecoration(
            hintText: hint,
            errorText: error,
            errorMaxLines: 3,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Day strip and time slots

/// A 56×72 day tile: selected is an `ink` fill; a day with no free slot has
/// `ink3` text and can't be picked.
class KDayTile extends StatelessWidget {
  const KDayTile({super.key, required this.name, required this.number, required this.selected, required this.enabled, required this.onTap});

  final String name;
  final String number;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final fg = selected ? k.bg : (enabled ? k.ink : k.ink3);
    return Semantics(
      selected: selected,
      enabled: enabled,
      button: true,
      child: Material(
        color: selected ? k.ink : k.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KRadius.md),
          side: BorderSide(color: selected ? k.ink : k.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(KRadius.md),
          onTap: enabled ? onTap : null,
          child: SizedBox(
            width: 56,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(name, maxLines: 1, overflow: TextOverflow.fade, softWrap: false, style: TextStyle(fontSize: 12, color: selected ? k.bg : k.ink2)),
                const SizedBox(height: 2),
                Text(number, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: fg)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A 44px time slot. Booked slots are sunken, struck through and disabled;
/// the selected slot is `accent`.
class KSlotTile extends StatelessWidget {
  const KSlotTile({super.key, required this.label, required this.open, required this.selected, required this.takenLabel, required this.onTap});

  final String label;
  final bool open;
  final bool selected;
  final String takenLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final Color bg, fg, border;
    if (!open) {
      (bg, fg, border) = (k.surfaceSunken, k.ink3, k.surfaceSunken);
    } else if (selected) {
      (bg, fg, border) = (k.accent, k.onAccent, k.accent);
    } else {
      (bg, fg, border) = (k.surface, k.ink, k.lineStrong);
    }
    return Semantics(
      selected: selected,
      enabled: open,
      button: true,
      label: open ? label : '$label, $takenLabel',
      excludeSemantics: true,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: border)),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: open ? onTap : null,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: fg,
                decoration: open ? null : TextDecoration.lineThrough,
                decorationColor: fg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Toast

/// Toast: 52px, radius 12, `surface` with a `line` border; a 24px accent
/// circle with a check, the message, and an optional "Undo". Dismisses
/// after 4 s.
void showKToast(BuildContext context, String message, {VoidCallback? onUndo}) {
  final k = context.k;
  final ar = Localizations.localeOf(context).languageCode == 'ar';
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 4),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 40),
        content: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(color: k.accent, shape: BoxShape.circle),
              child: Icon(TablerIcons.check, size: 14, color: k.onAccent),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(message, style: TextStyle(fontSize: 15, color: k.ink))),
          ],
        ),
        action: onUndo == null ? null : SnackBarAction(label: ar ? 'تراجع' : 'Undo', onPressed: onUndo),
      ),
    );
}

// ---------------------------------------------------------------------------
// Checklist

/// A checklist row: a 28px checkbox (radius 7; accent with a white check
/// when checked, a 2px `lineStrong` ring when not), the title, an optional
/// subtitle, trailing meta and trailing widget, and a divider below.
class KCheckRow extends StatelessWidget {
  const KCheckRow({
    super.key,
    required this.title,
    required this.checked,
    required this.onTap,
    this.subtitle,
    this.trailing,
    this.trailingWidget,
    this.divider = true,
    this.padding = const EdgeInsets.symmetric(vertical: 12),
  });

  final String title;
  final bool checked;
  final VoidCallback onTap;
  final String? subtitle;
  final String? trailing;
  final Widget? trailingWidget;
  final bool divider;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Semantics(
      checked: checked,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(border: divider ? Border(bottom: BorderSide(color: k.line)) : null),
          child: Row(
            children: [
              AnimatedContainer(
                duration: KMotion.state,
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: checked ? k.accent : k.surface,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: checked ? k.accent : k.lineStrong, width: 2),
                ),
                child: checked ? Icon(TablerIcons.check, size: 18, color: k.onAccent) : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: k.ink)),
                    if (subtitle != null && subtitle!.isNotEmpty) Text(subtitle!, style: TextStyle(fontSize: 13, color: k.ink2)),
                  ],
                ),
              ),
              if (trailing != null && trailing!.isNotEmpty) ...[
                const SizedBox(width: 8),
                Text(trailing!, style: TextStyle(fontSize: 13, color: k.ink2)),
              ],
              ?trailingWidget,
            ],
          ),
        ),
      ),
    );
  }
}
