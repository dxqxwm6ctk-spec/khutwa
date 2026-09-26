import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../models/notification.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';

/// Provider (therapist) notifications list. Ported from khutwa_provider's
/// screens/notifications_screen.dart, pushed at `/provider/notifications`.
/// Named provider_notifs (not provider_notifications) for parity with the
/// patient side's `notifs` screen folder naming.
class ProviderNotifsScreen extends StatefulWidget {
  const ProviderNotifsScreen({super.key});

  @override
  State<ProviderNotifsScreen> createState() => _ProviderNotifsScreenState();
}

class _ProviderNotifsScreenState extends State<ProviderNotifsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      pv.Provider.of<AppState>(context, listen: false).loadNotifications();
    });
  }

  static String _glyph(NotificationKind k, bool arabic) => switch (k) {
        NotificationKind.message => arabic ? 'ر' : 'M',
        NotificationKind.review => arabic ? 'ت' : 'R',
        NotificationKind.promo => arabic ? 'ع' : 'P',
        NotificationKind.reminder || NotificationKind.request || NotificationKind.payout || NotificationKind.license => arabic ? 'ح' : 'B',
      };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final arabic = app.isArabic;
    final items = app.notifications;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: KColors.cardBorder))),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => context.pop(),
                    borderRadius: BorderRadius.circular(13),
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: KColors.cardBorder)),
                      child: const Icon(Icons.arrow_back, size: 19),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(t.providerNotifications, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: app.notificationsLoading
                          ? const CircularProgressIndicator(color: KColors.teal)
                          : Text(t.providerNoNotifications,
                              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w300, color: KColors.muted)),
                    )
                  : ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 11),
                itemBuilder: (context, i) {
                  final n = items[i];
                  final unread = !n.isRead;
                  return GestureDetector(
                    onTap: unread ? () => app.markNotificationRead(n.id) : null,
                    child: Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: unread ? Colors.white : KColors.rowFill,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: unread ? KColors.orangeBorder : KColors.cardBorder),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: unread ? KColors.orangeTint : KColors.hoverBg,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Text(
                            _glyph(n.kind, arabic),
                            style: TextStyle(color: unread ? KColors.orange : KColors.mutedFaint, fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(n.title.pick(app.lang), style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Text(n.body.pick(app.lang), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w300, color: KColors.muted, height: 1.65)),
                              const SizedBox(height: 2),
                              Text(n.time.pick(app.lang), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w300, color: KColors.mutedFainter)),
                            ],
                          ),
                        ),
                      ],
                    ),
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
