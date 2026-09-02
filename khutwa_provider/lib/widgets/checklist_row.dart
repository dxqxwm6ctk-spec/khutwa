import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A tappable checklist row used for session exercises and home-plan items.
class ChecklistRow extends StatelessWidget {
  final String title;
  final String meta;
  final bool checked;
  final VoidCallback onTap;
  final double boxSize;

  const ChecklistRow({
    super.key,
    required this.title,
    required this.meta,
    required this.checked,
    required this.onTap,
    this.boxSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(19),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: checked ? AppColors.tint : Colors.white,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: checked ? AppColors.tintBorder : AppColors.cardBorder, width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: boxSize,
              height: boxSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: checked ? AppColors.teal : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: checked ? AppColors.teal : const Color(0xFFC4B9A8), width: 2),
              ),
              child: checked
                  ? const Icon(Icons.check, size: 13, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: checked ? const Color(0xFF3D5B56) : AppColors.ink,
                      decoration: checked ? TextDecoration.lineThrough : TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(meta, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w300, color: AppColors.mutedLight)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
