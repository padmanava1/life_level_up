import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/habits/screens/habits_screen.dart';
import '../../features/fitness/screens/fitness_screen.dart';
import '../../features/meals/screens/meals_screen.dart';
import '../../features/more/screens/more_screen.dart';
import '../../features/more/screens/notification_settings_screen.dart';
import '../../features/grocery/screens/grocery_screen.dart';
import '../../features/planner/screens/planner_screen.dart';
import '../../features/stats/screens/stats_screen.dart';
import '../../features/rewards/screens/rewards_screen.dart';
import '../../features/more/screens/backup_screen.dart';
import '../../shared/widgets/app_shell.dart';
import 'route_constants.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: RouteConstants.dashboard,
  // Auth guard slot: return '/login' when unauthenticated, null when ok.
  redirect: (context, state) => null,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(navigationShell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: RouteConstants.dashboard, builder: (_, __) => const DashboardScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: RouteConstants.habits,   builder: (_, __) => const HabitsScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: RouteConstants.fitness,  builder: (_, __) => const FitnessScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: RouteConstants.meals,    builder: (_, __) => const MealsScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: RouteConstants.more,
            builder: (_, __) => const MoreScreen(),
            routes: [
              GoRoute(
                path: 'planner',
                builder: (_, __) => const PlannerScreen(),
              ),
              GoRoute(
                path: 'notifications',
                builder: (_, __) => const NotificationSettingsScreen(),
              ),
              GoRoute(
                path: 'grocery',
                builder: (_, __) => const GroceryScreen(),
              ),
              GoRoute(
                path: 'stats',
                builder: (_, __) => const StatsScreen(),
              ),
              GoRoute(
                path: 'rewards',
                builder: (_, __) => const RewardsScreen(),
              ),
              GoRoute(
                path: 'backup',
                builder: (_, __) => const BackupScreen(),
              ),
            ],
          ),
        ]),
      ],
    ),
  ],
);
