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
        color: KColors.canvasBgTop,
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
