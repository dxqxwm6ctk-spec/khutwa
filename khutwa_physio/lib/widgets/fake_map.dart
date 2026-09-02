import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// A lightweight grid-textured background standing in for a real map,
/// since no map plugin is used in this app.
class FakeMapBackground extends StatelessWidget {
  const FakeMapBackground({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [KColors.canvasBgTop, KColors.canvasBgBottom],
        ),
      ),
      child: CustomPaint(
        painter: _GridPainter(),
        child: child ?? const SizedBox.expand(),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = KColors.dashedBorder.withValues(alpha: 0.35)
      ..strokeWidth = 1;
    const step = 28.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A single provider pin on the fake map, larger/teal-filled when selected.
class MapPin extends StatelessWidget {
  const MapPin({
    super.key,
    required this.priceLabel,
    required this.selected,
    required this.onTap,
  });

  final String priceLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? KColors.teal : Colors.white,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: selected ? KColors.teal : KColors.cardBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.location_on, size: selected ? 18 : 14, color: selected ? Colors.white : KColors.teal),
            const SizedBox(width: 3),
            Text(
              priceLabel,
              style: TextStyle(
                fontSize: selected ? 13 : 11,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : KColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
