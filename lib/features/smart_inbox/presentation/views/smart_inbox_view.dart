import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/priority_badge.dart';
import '../../../../core/widgets/shimmer_skeletons.dart';
import '../../../agent_activity/presentation/viewmodels/agent_activity_viewmodel.dart';
import '../../../approval_center/presentation/viewmodels/approval_center_viewmodel.dart';
import '../viewmodels/smart_inbox_viewmodel.dart';

class SmartInboxView extends ConsumerStatefulWidget {
  const SmartInboxView({super.key});

  @override
  ConsumerState<SmartInboxView> createState() => _SmartInboxViewState();
}

class _SmartInboxViewState extends ConsumerState<SmartInboxView> {
  final _textCtrl = TextEditingController();

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) return;

    final session = await ref
        .read(smartInboxViewModelProvider.notifier)
        .processText(text);
    if (session != null && mounted) {
      await Future.wait([
        ref.read(approvalCenterViewModelProvider.notifier).loadPending(),
        ref.read(agentActivityViewModelProvider.notifier).loadSessions(),
      ]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(smartInboxViewModelProvider);
    final semantic = context.semanticColors;

    return SingleChildScrollView(
      padding: AppSpacing.pagePadding,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 880),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: AppSpacing.cardPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.sm,
                        children: [
                          Text(
                            AppStrings.inboxTitle,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          TextButton.icon(
                            onPressed: state.isProcessing
                                ? null
                                : () =>
                                      _textCtrl.text = AppStrings.sampleMessage,
                            icon: const Icon(Icons.lightbulb_outline),
                            label: const Text(AppStrings.inboxLoadSample),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextField(
                        controller: _textCtrl,
                        minLines: 5,
                        maxLines: 10,
                        decoration: const InputDecoration(
                          hintText: AppStrings.inboxHint,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (state.errorMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: semantic.dangerContainer,
                            borderRadius: AppRadius.card,
                          ),
                          child: Text(
                            state.errorMessage!,
                            style: TextStyle(color: semantic.danger),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      FilledButton.icon(
                        onPressed: state.isProcessing ? null : _submit,
                        icon: state.isProcessing
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.auto_awesome),
                        label: Text(
                          state.isProcessing
                              ? AppStrings.inboxProcessing
                              : AppStrings.inboxProcessButton,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (state.isProcessing) ...[
                const SizedBox(height: AppSpacing.lg),
                const SmartInboxProcessingSkeleton(),
              ] else if (state.lastSession != null) ...[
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
                                state.lastSession!.summary ??
                                    AppStrings.appName,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ),
                            StatusBadge(status: state.lastSession!.status),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ...state.lastSession!.suggestions.map(
                          (sug) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(sug.title),
                            subtitle: Text(sug.dueDate ?? AppStrings.noDueDate),
                            trailing: PriorityBadge(priority: sug.priority),
                          ),
                        ),
                        if (state.lastSession!.suggestions.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          FilledButton.tonalIcon(
                            onPressed: () => context.go('/approvals'),
                            icon: const Icon(Icons.fact_check_outlined),
                            label: const Text(AppStrings.approvalTitle),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
