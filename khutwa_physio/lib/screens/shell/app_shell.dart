import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../widgets/k_ui.dart';

/// Bottom-tab shell hosting home/search/bookings/me via an IndexedStack,
/// used by the go_router StatefulShellRoute.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);

    final items = [
      (TablerIcons.home, t.navHome),
      (TablerIcons.search, t.navSearch),
      (TablerIcons.calendar, t.navBookings),
      (TablerIcons.user, t.navMe),
    ];

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: KTabBar(
        items: items,
        currentIndex: navigationShell.currentIndex,
        badges: {3: app.unreadNotificationCount > 0},
        onTap: (i) => navigationShell.goBranch(i, initialLocation: i == navigationShell.currentIndex),
      ),
    );
  }
}
