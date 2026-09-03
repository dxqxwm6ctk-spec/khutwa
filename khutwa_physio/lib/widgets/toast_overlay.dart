import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// Bottom floating toast used by the provider (therapist) shell, driven by
/// [AppState.toast]/[AppState.showToast].
class ToastOverlay extends StatelessWidget {
  final String? message;
  const ToastOverlay({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    return Positioned(
      left: 20,
      right: 20,
      bottom: 24,
      child: AnimatedOpacity(
        opacity: 1,
        duration: const Duration(milliseconds: 200),
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: KColors.ink,
              borderRadius: BorderRadius.circular(17),
              boxShadow: const [
                BoxShadow(color: Colors.black45, blurRadius: 34, offset: Offset(0, 18)),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check, color: KColors.orangeSoft, size: 18),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    message!,
                    style: const TextStyle(color: KColors.bg, fontSize: 13.5),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
