import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/dashboard/dashboard_screen.dart';
import '../shared/widgets/placeholder_screen.dart';
import 'app_shell.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const DashboardScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/activity',
              builder: (context, state) => const PlaceholderScreen(
                title: 'Activity',
                description: 'Every transaction, all in one place.',
                icon: Icons.swap_horiz_rounded,
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/wallet',
              builder: (context, state) => const PlaceholderScreen(
                title: 'Wallet',
                description: 'Know where your money lives.',
                icon: Icons.account_balance_wallet_outlined,
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/plan',
              builder: (context, state) => const PlaceholderScreen(
                title: 'Plan',
                description: 'Give every rupee a purpose.',
                icon: Icons.pie_chart_outline_rounded,
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/insights',
              builder: (context, state) => const PlaceholderScreen(
                title: 'Insights',
                description: 'Understand your money habits.',
                icon: Icons.insights_rounded,
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);
