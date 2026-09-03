import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../data/mock_data.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';

/// Provider (therapist) notifications list. Ported from khutwa_provider's
/// screens/notifications_screen.dart, pushed at `/provider/notifications`.
/// Named provider_notifs (not provider_notifications) for parity with the
/// patient side's `notifs` screen folder naming.
class ProviderNotifsScreen extends StatelessWidget {
  const ProviderNotifsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final arabic = pv.Provider.of<AppState>(context).isArabic;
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
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: MockData.providerNotifications.length,
                separatorBuilder: (_, _) => const SizedBox(height: 11),
                itemBuilder: (context, i) {
                  final n = MockData.providerNotifications[i];
                  return Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: n.unread ? Colors.white : KColors.rowFill,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: n.unread ? KColors.orangeBorder : KColors.cardBorder),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: n.unread ? KColors.orangeTint : KColors.hoverBg,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Text(
                            arabic ? n.glyphAr : n.glyphEn,
                            style: TextStyle(color: n.unread ? KColors.orange : KColors.mutedFaint, fontSize: 15, fontWeight: FontWeight.w600),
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
                              Text(arabic ? n.bodyAr : n.bodyEn, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w300, color: KColors.muted, height: 1.65)),
                              const SizedBox(height: 2),
                              Text(arabic ? n.whenAr : n.whenEn, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w300, color: KColors.mutedFainter)),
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
