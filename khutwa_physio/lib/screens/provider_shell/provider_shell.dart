import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../widgets/toast_overlay.dart';

/// Bottom-tab shell hosting the provider (therapist) today/schedule/
/// earnings/me screens via an IndexedStack, used by the go_router
/// StatefulShellRoute under `/provider/...`. Ported from khutwa_provider's
/// widgets/app_shell.dart, adapted from constructor-injected AppState and
/// Strings to `pv.Provider.of` plus `AppLocalizations.of(context)!`, and
/// from a plain child+currentIndex to a StatefulNavigationShell to match
/// khutwa_physio's patient-side AppShell pattern.
class ProviderShell extends StatelessWidget {
  const ProviderShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _icons = [
    Icons.watch_later_outlined,
    Icons.calendar_month_outlined,
    Icons.bar_chart_rounded,
    Icons.person_outline,
  ];

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final labels = [t.providerTabToday, t.providerTabSchedule, t.providerTabEarnings, t.providerTabMe];

    return Scaffold(
      body: Stack(
        children: [
          navigationShell,
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ToastOverlay(message: app.toast),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: KColors.cardBorder)),
          ),
          child: Row(
            children: List.generate(4, (i) {
              final on = i == navigationShell.currentIndex;
              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => navigationShell.goBranch(
                    i,
                    initialLocation: i == navigationShell.currentIndex,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        Icon(_icons[i], size: 22, color: on ? KColors.teal : KColors.mutedFainter),
                        const SizedBox(height: 5),
                        Text(
                          labels[i],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: on ? FontWeight.w600 : FontWeight.w400,
                            color: on ? KColors.teal : KColors.mutedFainter,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
