import 'package:go_router/go_router.dart';

import 'screens/breathing_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/panic_screen.dart';
import 'screens/settings_screen.dart';

final GoRouter appRouter = GoRouter(
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/panic',
      builder: (context, state) => const PanicScreen(),
    ),
    GoRoute(
      path: '/breathing',
      builder: (context, state) => const BreathingScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/history',
      builder: (context, state) => const HistoryScreen(),
    ),
  ],
);