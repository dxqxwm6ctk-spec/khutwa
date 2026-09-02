import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Bottom floating toast, mirroring the design's toastShow/toast state.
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
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(17),
              boxShadow: const [
                BoxShadow(color: Colors.black45, blurRadius: 34, offset: Offset(0, 18)),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check, color: AppColors.orangeSoft, size: 18),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    message!,
                    style: const TextStyle(color: AppColors.bgCream, fontSize: 13.5),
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
