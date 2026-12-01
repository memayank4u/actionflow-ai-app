import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/priority_badge.dart';
import '../../../../core/widgets/shimmer_skeletons.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../agent_activity/presentation/viewmodels/agent_activity_viewmodel.dart';
import '../../../approval_center/presentation/viewmodels/approval_center_viewmodel.dart';
import '../../../notifications/presentation/viewmodels/reminders_viewmodel.dart';
import '../../../task_management/presentation/viewmodels/tasks_viewmodel.dart';

class DashboardView extends ConsumerWidget {
  const DashboardView({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    await Future.wait([
      ref.read(tasksViewModelProvider.notifier).loadTasks(),
      ref.read(approvalCenterViewModelProvider.notifier).loadPending(),
      ref.read(agentActivityViewModelProvider.notifier).loadSessions(),
      ref.read(remindersViewModelProvider.notifier).loadReminders(),
    ]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksState = ref.watch(tasksViewModelProvider);
    final approvalsState = ref.watch(approvalCenterViewModelProvider);
    final activityState = ref.watch(agentActivityViewModelProvider);
    final remindersState = ref.watch(remindersViewModelProvider);
    final semantic = context.semanticColors;

    if (tasksState.isLoading && tasksState.items.isEmpty) {
      return const DashboardSkeleton();
    }
    if (tasksState.errorMessage != null && tasksState.items.isEmpty) {
      return ErrorStateView(
        message: tasksState.errorMessage!,
        onRetry: () => _refresh(ref),
      );
    }

    final summary = tasksState.summary;
    final dateFmt = DateFormat('MMM d');

    return RefreshIndicator(
      onRefresh: () => _refresh(ref),
      child: ListView(
        padding: AppSpacing.pagePadding,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [
              Text(
                AppStrings.dashboardGreeting,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              FilledButton.icon(
                onPressed: () => context.go('/inbox'),
                icon: const Icon(Icons.auto_awesome),
                label: const Text(AppStrings.quickPasteAction),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 900
                  ? 4
                  : constraints.maxWidth >= 520
                  ? 2
                  : 2;
              final cardWidth =
                  (constraints.maxWidth - (AppSpacing.md * (columns - 1))) /
                  columns;
              return Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: [
                  _KpiCard(
                    width: cardWidth,
                    label: AppStrings.kpiTotalTasks,
                    value: '${summary.total}',
                    icon: Icons.list_alt,
                    accent: Theme.of(context).colorScheme.primary,
                  ),
                  _KpiCard(
                    width: cardWidth,
                    label: AppStrings.kpiDueToday,
                    value: '${summary.dueToday}',
                    icon: Icons.today,
                    accent: semantic.warning,
                  ),
                  _KpiCard(
                    width: cardWidth,
                    label: AppStrings.kpiUpcoming,
                    value: '${summary.upcoming}',
                    icon: Icons.upcoming,
                    accent: semantic.info,
                  ),
                  _KpiCard(
                    width: cardWidth,
                    label: AppStrings.kpiCompleted,
                    value: '${summary.completed}',
                    icon: Icons.check_circle_outline,
                    accent: semantic.success,
                  ),
                ],
              );
            },
          ),
          if (approvalsState.pendingSuggestionCount > 0) ...[
            const SizedBox(height: AppSpacing.lg),
            Card(
              color: semantic.warningContainer,
              child: ListTile(
                leading: Icon(Icons.fact_check, color: semantic.warning),
                title: Text(
                  '${approvalsState.pendingSuggestionCount} ${AppStrings.pendingApprovalsBanner}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                trailing: FilledButton(
                  onPressed: () => context.go('/approvals'),
                  child: const Text(AppStrings.navApprovals),
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          Text(
            AppStrings.dueRemindersTitle,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (remindersState.items.isEmpty)
            const Card(
              child: Padding(
                padding: AppSpacing.cardPadding,
                child: Text(AppStrings.noScheduledReminders),
              ),
            )
          else
            ...remindersState.items
                .take(3)
                .map(
                  (r) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.notifications_active_outlined),
                      title: Text(
                        DateFormat(
                          'MMM d, HH:mm',
                        ).format(r.scheduledAt.toLocal()),
                      ),
                      subtitle: Text(r.channel),
                      trailing: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => ref
                            .read(remindersViewModelProvider.notifier)
                            .deleteReminder(r.id),
                      ),
                    ),
                  ),
                ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            AppStrings.recentActivityTitle,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (activityState.sessions.isEmpty)
            const Card(
              child: Padding(
                padding: AppSpacing.cardPadding,
                child: Text(AppStrings.activityEmptySubtitle),
              ),
            )
          else
            ...activityState.sessions
                .take(4)
                .map(
                  (sess) => Card(
                    child: ListTile(
                      onTap: () => context.go('/activity'),
                      title: Text(sess.summary ?? sess.providerUsed),
                      subtitle: Text(
                        '${sess.suggestionCount} • ${dateFmt.format(sess.createdAt.toLocal())}',
                      ),
                      trailing: StatusBadge(status: sess.status),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.width,
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  final double width;
  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: accent),
              const SizedBox(height: AppSpacing.md),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
