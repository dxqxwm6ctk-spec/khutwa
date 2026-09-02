import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// A sticky bar pinned to the bottom of a screen (e.g. booking's continue
/// button with a price summary), with a top border and safe-area padding.
class StickyBottomBar extends StatelessWidget {
  const StickyBottomBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        14 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: KColors.cardBorder)),
      ),
      child: SafeArea(top: false, child: child),
    );
  }
}
