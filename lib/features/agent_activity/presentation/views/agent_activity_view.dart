import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/priority_badge.dart';
import '../../../../core/widgets/shimmer_skeletons.dart';
import '../../../../core/widgets/state_views.dart';
import '../viewmodels/agent_activity_viewmodel.dart';

class AgentActivityView extends ConsumerWidget {
  const AgentActivityView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(agentActivityViewModelProvider);
    final dateFmt = DateFormat('MMM d, HH:mm');

    if (state.isLoading && state.sessions.isEmpty) {
      return const CardListSkeleton();
    }
    if (state.errorMessage != null && state.sessions.isEmpty) {
      return ErrorStateView(
        message: state.errorMessage!,
        onRetry: () =>
            ref.read(agentActivityViewModelProvider.notifier).loadSessions(),
      );
    }
    if (state.sessions.isEmpty) {
      return const EmptyStateView(
        icon: Icons.history,
        title: AppStrings.activityEmptyTitle,
        subtitle: AppStrings.activityEmptySubtitle,
      );
    }

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(agentActivityViewModelProvider.notifier).loadSessions(),
      child: ListView(
        padding: AppSpacing.pagePadding,
        children: [
          ...state.sessions.map(
            (sess) => Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: ListTile(
                onTap: () => ref
                    .read(agentActivityViewModelProvider.notifier)
                    .selectSession(sess.id),
                title: Text(sess.summary ?? sess.providerUsed),
                subtitle: Text(
                  '${sess.providerUsed} • ${sess.suggestionCount} • ${dateFmt.format(sess.createdAt.toLocal())}',
                ),
                trailing: StatusBadge(status: sess.status),
              ),
            ),
          ),
          if (state.selectedSession != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Card(
              child: Padding(
                padding: AppSpacing.cardPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            state.selectedSession!.summary ??
                                AppStrings.activityTitle,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        StatusBadge(status: state.selectedSession!.status),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      state.selectedSession!.inputText,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const Divider(height: AppSpacing.xl),
                    ...state.selectedSession!.suggestions.map(
                      (sug) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    sug.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                StatusBadge(status: sug.status),
                              ],
                            ),
                            ...sug.executions.map(
                              (exec) => Padding(
                                padding: const EdgeInsets.only(
                                  top: AppSpacing.xs,
                                ),
                                child: Text(
                                  'Tool: ${exec.toolName} -> ${exec.status} (${exec.result ?? exec.errorMessage ?? ''})',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
