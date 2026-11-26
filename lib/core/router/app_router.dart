import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/dashboard/dashboard_screen.dart';
import '../../features/envelopes/envelope_detail_screen.dart';
import '../../features/history_recap/activity_recap_screen.dart';
import '../../features/onboarding_payday/payday_ritual_screen.dart';
import '../../features/self_reward/self_reward_screen.dart';
import '../../features/settings_backup/settings_screen.dart';
import '../../features/shell/app_shell.dart';
import '../../features/transaction_entry/receipt_camera_screen.dart';
import '../design_system/catalog/neo_catalog_screen.dart';
import '../providers/domain_providers.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();

  ref.listen(activePeriodStreamProvider, (_, _) {
    refreshNotifier.notify();
  });

  final router = GoRouter(
    initialLocation: '/home',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final location = state.matchedLocation;
      if (kDebugMode && location == '/dev/catalog') {
        return null;
      }

      final periodAsync = ref.read(activePeriodStreamProvider);
      if (periodAsync.isLoading || periodAsync.hasError) {
        return null;
      }

      final activePeriod = periodAsync.value;
      final onPaydaySetup = location == '/payday-setup';

      if (activePeriod == null && !onPaydaySetup) {
        return '/payday-setup';
      }
      if (activePeriod != null && onPaydaySetup) {
        return '/home';
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/payday-setup',
        builder: (context, state) => const PaydayRitualScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/home',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/history',
                builder: (context, state) => const ActivityRecapScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/rewards',
                builder: (context, state) => const SelfRewardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/envelopes/:id',
        builder: (context, state) => EnvelopeDetailScreen(
          envelopeId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/scan',
        builder: (context, state) => const ReceiptCameraScreen(),
      ),
      if (kDebugMode)
        GoRoute(
          path: '/dev/catalog',
          builder: (context, state) => const NeoCatalogScreen(),
        ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refreshNotifier.dispose();
  });

  return router;
});
