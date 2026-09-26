import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// A full-width filled action button. khutwa_physio's existing screens use
/// bare ElevatedButton with theme defaults, but the provider (therapist)
/// screens rely on this explicitly-sized/colored variant, so it is ported
/// as-is rather than adapting every call site to the plain ElevatedButton.
class PrimaryButton extends StatelessWidget {
  final String label;

  /// Null renders the button disabled.
  final VoidCallback? onPressed;
  final Color background;
  final Color foreground;
  final double height;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.background = KColors.teal,
    this.foreground = KColors.bg,
    this.height = 56,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          textStyle: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600),
        ),
        child: Text(label),
      ),
    );
  }
}

class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const SecondaryButton({super.key, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: KColors.bodyText,
          side: const BorderSide(color: KColors.cardBorder),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        child: Text(label),
      ),
    );
  }
}
