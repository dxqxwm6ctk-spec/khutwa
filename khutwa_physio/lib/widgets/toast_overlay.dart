import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../theme/tokens.dart';

/// The toast driven by [AppState.toast]/[AppState.showToast] on the
/// therapist side: `surface`, radius 12, a `line` border and e1, with a 24px
/// accent check. The caller positions it (40px above the bottom).
class ToastOverlay extends StatelessWidget {
  final String? message;
  const ToastOverlay({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return AnimatedSwitcher(
      duration: KMotion.state,
      child: message == null
          ? const SizedBox.shrink()
          : Padding(
              key: ValueKey(message),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Semantics(
                liveRegion: true,
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 52),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: k.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: k.line),
                      boxShadow: KShadow.e1,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(color: k.accent, shape: BoxShape.circle),
                          child: Icon(TablerIcons.check, size: 14, color: k.onAccent),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(message!, style: TextStyle(color: k.ink, fontSize: 15))),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
