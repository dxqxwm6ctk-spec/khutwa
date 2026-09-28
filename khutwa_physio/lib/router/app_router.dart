import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/auth/auth_screen.dart';
import '../screens/booking/booking_screen.dart';
import '../screens/bookings/bookings_screen.dart';
import '../screens/chat/chat_screen.dart';
import '../screens/confirm/confirm_screen.dart';
import '../screens/family/family_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/map/map_screen.dart';
import '../screens/me/me_screen.dart';
import '../screens/notifs/notifs_screen.dart';
import '../screens/payment/payment_screen.dart';
import '../screens/physio/physio_screen.dart';
import '../screens/program/program_screen.dart';
import '../screens/provider_apply/provider_apply_details_screen.dart';
import '../screens/provider_apply/provider_apply_screen.dart';
import '../screens/provider_documents/provider_documents_screen.dart';
import '../screens/provider_earnings/provider_earnings_screen.dart';
import '../screens/provider_me/provider_me_screen.dart';
import '../screens/provider_schedule/provider_schedule_screen.dart';
import '../screens/provider_session/provider_session_screen.dart';
import '../screens/provider_shell/provider_shell.dart';
import '../screens/provider_today/provider_today_screen.dart';
import '../screens/support/support_screen.dart';
import '../screens/provider_visit/provider_visit_screen.dart';
import '../screens/provider_wrap/provider_wrap_screen.dart';
import '../screens/role/role_screen.dart';
import '../screens/search/search_screen.dart';
import '../screens/shell/app_shell.dart';
import '../screens/track/track_screen.dart';
import '../screens/welcome/welcome_screen.dart';
import '../state/app_state.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

const _preAuthPaths = {'/welcome', '/role', '/auth'};

/// All a therapist can open until an admin approves their application.
const _applicantPaths = {'/provider/apply', '/provider/apply/details', '/provider/documents', '/provider/notifications'};

/// Builds the router bound to [appState]: [GoRouter.redirect] gates the
/// patient/provider shells behind a real session (token + role), and
/// `refreshListenable: appState` re-evaluates the redirect whenever login/
/// logout/bootstrap changes `appState.isLoggedIn`/`role`. Built once in
/// main.dart and handed to `MaterialApp.router`.
GoRouter buildRouter(AppState appState) => GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: '/welcome',
      refreshListenable: appState,
      redirect: (context, state) {
        if (appState.bootLoading) return null;
        final path = state.matchedLocation;
        final loggedIn = appState.isLoggedIn;
        if (!loggedIn) {
          // "Continue as guest" deliberately reaches /home without a
          // session — only force back to /welcome from a role-gated shell.
          if (path.startsWith('/provider/')) return '/welcome';
          return null;
        }
        // Logged in: keep a returning user out of the onboarding screens,
        // and keep each role inside its own shell.
        if (appState.isTherapist && !appState.therapistApproved) {
          // Signed up but not approved yet: the application screens only.
          return _applicantPaths.contains(path) ? null : '/provider/apply';
        }
        if (path.startsWith('/provider/apply')) return '/provider/today';
        if (_preAuthPaths.contains(path)) {
          return appState.isTherapist ? '/provider/today' : '/home';
        }
        if (appState.isTherapist && !path.startsWith('/provider/')) {
          // Therapists still need the shared booking-flow/detail routes
          // (e.g. none currently cross over) — only redirect out of the
          // patient tab shell itself.
          return path == '/home' || path == '/search' || path == '/bookings' || path == '/me'
              ? '/provider/today'
              : null;
        }
        if (appState.isPatient && path.startsWith('/provider/')) {
          return '/home';
        }
        return null;
      },
      routes: [
        GoRoute(path: '/welcome', builder: (context, state) => const WelcomeScreen()),
        GoRoute(
          path: '/auth',
          builder: (context, state) => AuthScreen(roleHint: (state.extra as UserRole?) ?? UserRole.patient),
        ),
        GoRoute(path: '/role', builder: (context, state) => const RoleScreen()),
        StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/search', builder: (context, state) => const SearchScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/bookings', builder: (context, state) => const BookingsScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/me', builder: (context, state) => const MeScreen()),
        ]),
      ],
    ),
    GoRoute(
      path: '/physio/:id',
      builder: (context, state) => PhysioScreen(providerId: state.pathParameters['id']!),
    ),
    GoRoute(path: '/booking', builder: (context, state) => const BookingScreen()),
    GoRoute(path: '/payment', builder: (context, state) => const PaymentScreen()),
    GoRoute(path: '/confirm', builder: (context, state) => const ConfirmScreen()),
    GoRoute(path: '/track', builder: (context, state) => const TrackScreen()),
    GoRoute(path: '/chat', builder: (context, state) => const ChatScreen()),
    GoRoute(path: '/notifs', builder: (context, state) => const NotifsScreen()),
    GoRoute(path: '/map', builder: (context, state) => const MapScreen()),
    GoRoute(path: '/family', builder: (context, state) => const FamilyScreen()),
    GoRoute(path: '/program', builder: (context, state) => const ProgramScreen()),
    GoRoute(path: '/support', builder: (context, state) => const SupportScreen()),

    // ----- provider (therapist/doctor) side, merged from khutwa_provider -----
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => ProviderShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/provider/today', builder: (context, state) => const ProviderTodayScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/provider/schedule', builder: (context, state) => const ProviderScheduleScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/provider/earnings', builder: (context, state) => const ProviderEarningsScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/provider/me', builder: (context, state) => const ProviderMeScreen()),
        ]),
      ],
    ),
        GoRoute(path: '/provider/visit', builder: (context, state) => const ProviderVisitScreen()),
        GoRoute(path: '/provider/session', builder: (context, state) => const ProviderSessionScreen()),
        GoRoute(path: '/provider/wrap', builder: (context, state) => const ProviderWrapScreen()),
        GoRoute(path: '/provider/notifications', builder: (context, state) => const NotifsScreen()),
        GoRoute(path: '/provider/documents', builder: (context, state) => const ProviderDocumentsScreen()),
        GoRoute(path: '/provider/apply', builder: (context, state) => const ProviderApplyScreen()),
        GoRoute(path: '/provider/apply/details', builder: (context, state) => const ProviderApplyDetailsScreen()),
      ],
    );
