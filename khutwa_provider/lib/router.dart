import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'l10n/strings.dart';
import 'screens/earnings_screen.dart';
import 'screens/me_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/schedule_screen.dart';
import 'screens/session_screen.dart';
import 'screens/today_screen.dart';
import 'screens/visit_detail_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/wrap_screen.dart';
import 'state/app_state.dart';
import 'widgets/app_shell.dart';

/// Builds the app's go_router configuration. Re-created when [appState]
/// changes language so screens rebuild with fresh Strings — the router
/// itself listens to [appState] via refreshListenable for tab/back state.
GoRouter buildRouter(AppState appState) {
  Strings strings() => Strings(appState.arabic);

  Widget shellFor(int index, Widget child) =>
      AppShell(currentIndex: index, appState: appState, strings: strings(), child: child);

  return GoRouter(
    initialLocation: '/welcome',
    refreshListenable: appState,
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (context, state) => WelcomeScreen(appState: appState, t: strings()),
      ),
      GoRoute(
        path: '/today',
        builder: (context, state) => shellFor(0, TodayScreen(appState: appState, t: strings())),
      ),
      GoRoute(
        path: '/schedule',
        builder: (context, state) => shellFor(1, ScheduleScreen(appState: appState, t: strings())),
      ),
      GoRoute(
        path: '/earnings',
        builder: (context, state) => shellFor(2, EarningsScreen(appState: appState, t: strings())),
      ),
      GoRoute(
        path: '/me',
        builder: (context, state) => shellFor(3, MeScreen(appState: appState, t: strings())),
      ),
      GoRoute(
        path: '/visit',
        builder: (context, state) => VisitDetailScreen(appState: appState, t: strings()),
      ),
      GoRoute(
        path: '/session',
        builder: (context, state) => SessionScreen(appState: appState, t: strings()),
      ),
      GoRoute(
        path: '/wrap',
        builder: (context, state) => WrapScreen(appState: appState, t: strings()),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => NotificationsScreen(arabic: appState.arabic, t: strings()),
      ),
    ],
  );
}
