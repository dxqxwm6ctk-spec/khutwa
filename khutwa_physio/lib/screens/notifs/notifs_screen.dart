import 'package:flutter/material.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../models/notification.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';

class NotifsScreen extends StatelessWidget {
  const NotifsScreen({super.key});

  IconData _iconFor(NotificationKind kind) => switch (kind) {
        NotificationKind.reminder => Icons.watch_later_outlined,
        NotificationKind.message => Icons.chat_bubble_outline_rounded,
        NotificationKind.review => Icons.star_border_rounded,
        NotificationKind.promo => Icons.receipt_long_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final lang = app.lang;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.notifications),
        actions: [
          TextButton(
            onPressed: app.markAllNotificationsRead,
            child: Text(t.markAllRead, style: const TextStyle(color: KColors.teal, fontWeight: FontWeight.w700, fontSize: 13)),
          ),
        ],
      ),
      body: app.notifications.isEmpty
          ? Center(child: Text(t.noNotifications, style: const TextStyle(color: KColors.muted)))
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: app.notifications.length,
              separatorBuilder: (context, i) => const SizedBox(height: 11),
              itemBuilder: (context, i) {
                final n = app.notifications[i];
                return Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: n.isRead ? const Color(0xFFFBF8F3) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: n.isRead ? KColors.cardBorder : const Color(0xFFD9E5E0)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: n.isRead ? KColors.surfaceMuted : KColors.tealTint,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(_iconFor(n.kind), size: 17, color: n.isRead ? KColors.mutedFaint : KColors.teal),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(n.title.pick(lang), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                            const SizedBox(height: 3),
                            Text(n.body.pick(lang), style: const TextStyle(fontSize: 13, color: KColors.muted, height: 1.6)),
                            const SizedBox(height: 5),
                            Text(n.time.pick(lang), style: const TextStyle(fontSize: 11.5, color: KColors.mutedFainter)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
