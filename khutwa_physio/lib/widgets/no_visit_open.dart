import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import 'k_ui.dart';

/// Stands in for the visit, session and close-visit screens when no visit
/// is open — e.g. after a refresh on the web or from a link. Loads today's
/// schedule (which picks the visit up again), or says there is none.
class NoVisitOpen extends StatefulWidget {
  const NoVisitOpen({super.key});

  @override
  State<NoVisitOpen> createState() => _NoVisitOpenState();
}

class _NoVisitOpenState extends State<NoVisitOpen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = pv.Provider.of<AppState>(context, listen: false);
      if (!app.todayLoaded && !app.todayLoading) app.loadTherapistToday();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    return Scaffold(
      appBar: KTopBar(onBack: () => context.go('/provider/today')),
      body: !app.todayLoaded
          ? const Padding(padding: EdgeInsets.all(KSpace.screen), child: KSkeleton(height: 220))
          : Padding(
              padding: const EdgeInsets.only(top: 80),
              child: KEmptyState(
                icon: TablerIcons.calendar,
                title: t.noVisitsToday,
                body: t.noVisitsOn,
                actionLabel: t.providerTabToday,
                onAction: () => context.go('/provider/today'),
              ),
            ),
    );
  }
}
