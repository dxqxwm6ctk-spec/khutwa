import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/mock_data.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';

class NotificationsScreen extends StatelessWidget {
  final bool arabic;
  final Strings t;
  const NotificationsScreen({super.key, required this.arabic, required this.t});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.cardBorder))),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => context.pop(),
                    borderRadius: BorderRadius.circular(13),
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: AppColors.cardBorder)),
                      child: const Icon(Icons.arrow_back, size: 19),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(t.notifications, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: MockData.notifications.length,
                separatorBuilder: (_, _) => const SizedBox(height: 11),
                itemBuilder: (context, i) {
                  final n = MockData.notifications[i];
                  return Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: n.unread ? Colors.white : AppColors.rowFill,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: n.unread ? AppColors.orangeTintBorder : AppColors.cardBorder),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: n.unread ? AppColors.orangeTint : AppColors.chip,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Text(
                            arabic ? n.glyphAr : n.glyphEn,
                            style: TextStyle(color: n.unread ? AppColors.orange : AppColors.mutedLight, fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(arabic ? n.titleAr : n.titleEn, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Text(arabic ? n.bodyAr : n.bodyEn, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w300, color: AppColors.muted, height: 1.65)),
                              const SizedBox(height: 2),
                              Text(arabic ? n.whenAr : n.whenEn, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w300, color: AppColors.mutedLighter)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
