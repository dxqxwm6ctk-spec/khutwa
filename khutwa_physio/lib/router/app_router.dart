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
  ],
);
