import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/approval_center/presentation/viewmodels/approval_center_viewmodel.dart';
import '../constants/app_strings.dart';
import '../theme/app_spacing.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingCount = ref
        .watch(approvalCenterViewModelProvider)
        .pendingSuggestionCount;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 720;

    final destinations = [
      (
        icon: Icons.dashboard_outlined,
        selectedIcon: Icons.dashboard,
        label: AppStrings.navDashboard,
        badgeCount: 0,
      ),
      (
        icon: Icons.auto_awesome_outlined,
        selectedIcon: Icons.auto_awesome,
        label: AppStrings.navInbox,
        badgeCount: 0,
      ),
      (
        icon: Icons.fact_check_outlined,
        selectedIcon: Icons.fact_check,
        label: AppStrings.navApprovals,
        badgeCount: pendingCount,
      ),
      (
        icon: Icons.checklist_outlined,
        selectedIcon: Icons.checklist,
        label: AppStrings.navTasks,
        badgeCount: 0,
      ),
      (
        icon: Icons.history_outlined,
        selectedIcon: Icons.history,
        label: AppStrings.navActivity,
        badgeCount: 0,
      ),
    ];

    Widget buildIcon(IconData icon, int count) {
      if (count <= 0) return Icon(icon);
      return Badge.count(count: count, child: Icon(icon));
    }

    if (isWide) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.appName),
          actions: [
            IconButton(
              tooltip: AppStrings.navSettings,
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => context.go('/settings'),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
        ),
        body: Row(
          children: [
            NavigationRail(
              extended: width >= 1080,
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: (index) => navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              ),
              destinations: [
                for (final d in destinations)
                  NavigationRailDestination(
                    icon: buildIcon(d.icon, d.badgeCount),
                    selectedIcon: buildIcon(d.selectedIcon, d.badgeCount),
                    label: Text(d.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(destinations[navigationShell.currentIndex].label),
        actions: [
          IconButton(
            tooltip: AppStrings.navSettings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.go('/settings'),
          ),
        ],
      ),
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: [
          for (final d in destinations)
            NavigationDestination(
              icon: buildIcon(d.icon, d.badgeCount),
              selectedIcon: buildIcon(d.selectedIcon, d.badgeCount),
              label: d.label,
            ),
        ],
      ),
    );
  }
}
