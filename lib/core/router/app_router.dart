import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/agent_activity/presentation/views/agent_activity_view.dart';
import '../../features/approval_center/presentation/views/approval_center_view.dart';
import '../../features/authentication/presentation/viewmodels/auth_viewmodel.dart';
import '../../features/authentication/presentation/views/login_view.dart';
import '../../features/authentication/presentation/views/register_view.dart';
import '../../features/dashboard/presentation/views/dashboard_view.dart';
import '../../features/landing/presentation/views/landing_view.dart';
import '../../features/settings/presentation/views/settings_view.dart';
import '../../features/smart_inbox/presentation/views/smart_inbox_view.dart';
import '../../features/task_management/presentation/views/task_detail_view.dart';
import '../../features/task_management/presentation/views/tasks_view.dart';
import '../widgets/app_shell.dart';
import '../widgets/shimmer_skeletons.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.onDispose(refreshNotifier.dispose);
  ref.listen<AuthState>(
    authViewModelProvider,
    (previous, next) => refreshNotifier.refresh(),
  );

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authViewModelProvider);
      if (!authState.isInitialized) return '/splash';
      final loc = state.matchedLocation;
      final isAuthPage = loc == '/login' || loc == '/register';
      final isLanding = (kIsWeb && loc == '/') || loc == '/overview';

      if (!authState.isAuthenticated) {
        return (isAuthPage || isLanding) ? null : (kIsWeb ? '/' : '/login');
      }
      if (isAuthPage || loc == '/' || loc == '/overview' || loc == '/splash') {
        return '/dashboard';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const LandingView()),
      GoRoute(
        path: '/overview',
        builder: (context, state) => const LandingView(),
      ),
      GoRoute(
        path: '/splash',
        builder: (context, state) => const BrandedSplashView(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginView()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterView(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsView(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (context, state) => const DashboardView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/inbox',
                builder: (context, state) => const SmartInboxView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/approvals',
                builder: (context, state) => const ApprovalCenterView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tasks',
                builder: (context, state) => const TasksView(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) =>
                        TaskDetailView(taskId: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/activity',
                builder: (context, state) => const AgentActivityView(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
