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
import '../screens/provider_earnings/provider_earnings_screen.dart';
import '../screens/provider_me/provider_me_screen.dart';
import '../screens/provider_notifs/provider_notifs_screen.dart';
import '../screens/provider_schedule/provider_schedule_screen.dart';
import '../screens/provider_session/provider_session_screen.dart';
import '../screens/provider_shell/provider_shell.dart';
import '../screens/provider_today/provider_today_screen.dart';
import '../screens/provider_visit/provider_visit_screen.dart';
import '../screens/provider_wrap/provider_wrap_screen.dart';
import '../screens/role/role_screen.dart';
import '../screens/search/search_screen.dart';
import '../screens/shell/app_shell.dart';
import '../screens/track/track_screen.dart';
import '../screens/welcome/welcome_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/welcome',
  routes: [
    GoRoute(path: '/welcome', builder: (context, state) => const WelcomeScreen()),
    GoRoute(path: '/auth', builder: (context, state) => const AuthScreen()),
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
      builder: (context, state) => PhysioScreen(providerId: int.parse(state.pathParameters['id']!)),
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
    GoRoute(path: '/provider/notifications', builder: (context, state) => const ProviderNotifsScreen()),
  ],
);
