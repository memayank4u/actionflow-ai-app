import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/adaptive_overlay.dart';
import '../../../../core/widgets/priority_badge.dart';
import '../../../../core/widgets/shimmer_skeletons.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../smart_inbox/domain/entities/agent_entities.dart';
import '../viewmodels/approval_center_viewmodel.dart';

class ApprovalCenterView extends ConsumerWidget {
  const ApprovalCenterView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(approvalCenterViewModelProvider);
    final semantic = context.semanticColors;

    if (state.isLoading && state.pendingSessions.isEmpty) {
      return const CardListSkeleton();
    }
    if (state.errorMessage != null && state.pendingSessions.isEmpty) {
      return ErrorStateView(
        message: state.errorMessage!,
        onRetry: () =>
            ref.read(approvalCenterViewModelProvider.notifier).loadPending(),
      );
    }

    final pending = <AgentSuggestionEntity>[];
    for (final s in state.pendingSessions) {
      pending.addAll(s.suggestions.where((item) => item.status == 'pending'));
    }

    if (pending.isEmpty) {
      return EmptyStateView(
        icon: Icons.verified_outlined,
        title: AppStrings.approvalEmptyTitle,
        subtitle: AppStrings.approvalEmptySubtitle,
        action: FilledButton.icon(
          onPressed: () => context.go('/inbox'),
          icon: const Icon(Icons.auto_awesome),
          label: const Text(AppStrings.navInbox),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(approvalCenterViewModelProvider.notifier).loadPending(),
      child: ListView(
        padding: AppSpacing.pagePadding,
        children: [
          if (state.errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              decoration: BoxDecoration(
                color: semantic.dangerContainer,
                borderRadius: AppRadius.card,
              ),
              child: Text(
                state.errorMessage!,
                style: TextStyle(color: semantic.danger),
              ),
            ),
          ],
          ...pending.map(
            (suggestion) => _SuggestionCard(
              suggestion: suggestion,
              isBusy: state.busySuggestionId == suggestion.id,
            ),
          ),
        ],
      ),
    );
  }
}

class _SuggestionCard extends ConsumerWidget {
  const _SuggestionCard({required this.suggestion, required this.isBusy});

  final AgentSuggestionEntity suggestion;
  final bool isBusy;

  Future<void> _handleApprove(BuildContext context, WidgetRef ref) async {
    var confirmDestructive = false;
    if (suggestion.actionType == 'delete_task') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text(AppStrings.confirmDeleteTitle),
          content: const Text(AppStrings.confirmDeleteBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(AppStrings.cancelButton),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(AppStrings.approveButton),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      confirmDestructive = true;
    }

    await ref
        .read(approvalCenterViewModelProvider.notifier)
        .approveSuggestion(
          suggestion.id,
          confirmDestructive: confirmDestructive,
        );
  }

  Future<void> _handleEdit(BuildContext context, WidgetRef ref) async {
    final titleCtrl = TextEditingController(text: suggestion.title);
    final descCtrl = TextEditingController(text: suggestion.description ?? '');
    String priority = suggestion.priority;
    String? dueDateStr = suggestion.dueDate;

    final saved = await showAdaptiveFormDialog<bool>(
      context: context,
      title: AppStrings.editButton,
      contentBuilder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: AppStrings.taskTitleLabel,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(
                labelText: AppStrings.taskDescriptionLabel,
              ),
              maxLines: 3,
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              initialValue: priority,
              decoration: const InputDecoration(
                labelText: AppStrings.priorityLabel,
              ),
              items: const [
                DropdownMenuItem(
                  value: 'low',
                  child: Text(AppStrings.priorityLow),
                ),
                DropdownMenuItem(
                  value: 'medium',
                  child: Text(AppStrings.priorityMedium),
                ),
                DropdownMenuItem(
                  value: 'high',
                  child: Text(AppStrings.priorityHigh),
                ),
              ],
              onChanged: (v) {
                if (v != null) {
                  setState(() => priority = v);
                }
              },
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(child: Text(dueDateStr ?? AppStrings.noDueDate)),
                TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: dueDateStr != null
                          ? DateTime.parse(dueDateStr!)
                          : DateTime.now(),
                      firstDate: DateTime(2024),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) {
                      setState(() {
                        dueDateStr = picked.toIso8601String().split('T').first;
                      });
                    }
                  },
                  child: const Text(AppStrings.pickDateButton),
                ),
                if (dueDateStr != null)
                  TextButton(
                    onPressed: () => setState(() => dueDateStr = null),
                    child: const Text(AppStrings.clearDateButton),
                  ),
              ],
            ),
          ],
        ),
      ),
      actionsBuilder: (ctx) => [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text(AppStrings.cancelButton),
        ),
        const SizedBox(width: AppSpacing.sm),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text(AppStrings.saveApproveButton),
        ),
      ],
    );

    if (saved == true) {
      await ref
          .read(approvalCenterViewModelProvider.notifier)
          .approveSuggestion(
            suggestion.id,
            editedPayload: {
              'title': titleCtrl.text.trim(),
              'description': descCtrl.text.trim(),
              'priority': priority,
              if (dueDateStr != null)
                'due_date': dueDateStr
              else
                'clear_due_date': true,
            },
          );
    }

    titleCtrl.dispose();
    descCtrl.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final semantic = context.semanticColors;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                PriorityBadge(priority: suggestion.priority),
                StatusBadge(status: suggestion.actionType),
                Text(
                  '${AppStrings.confidenceLabel}: ${(suggestion.confidence * 100).round()}%',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              suggestion.title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${AppStrings.dueDateLabel}: ${suggestion.dueDate ?? AppStrings.noDueDate}',
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${AppStrings.sourceSnippetLabel}: "${suggestion.sourceText}"',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (suggestion.requiresClarification &&
                suggestion.clarificationQuestion != null) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: semantic.warningContainer,
                  borderRadius: AppRadius.card,
                ),
                child: Row(
                  children: [
                    Icon(Icons.help_outline, color: semantic.warning),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        '${AppStrings.clarificationNeeded}: ${suggestion.clarificationQuestion!}',
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                FilledButton.icon(
                  onPressed: isBusy ? null : () => _handleApprove(context, ref),
                  icon: const Icon(Icons.check),
                  label: const Text(AppStrings.approveButton),
                ),
                OutlinedButton.icon(
                  onPressed: isBusy ? null : () => _handleEdit(context, ref),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text(AppStrings.editButton),
                ),
                TextButton.icon(
                  onPressed: isBusy
                      ? null
                      : () => ref
                            .read(approvalCenterViewModelProvider.notifier)
                            .rejectSuggestion(suggestion.id),
                  icon: const Icon(Icons.close),
                  label: const Text(AppStrings.rejectButton),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
