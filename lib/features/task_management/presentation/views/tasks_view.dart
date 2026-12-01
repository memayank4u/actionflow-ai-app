import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/adaptive_overlay.dart';
import '../../../../core/widgets/priority_badge.dart';
import '../../../../core/widgets/shimmer_skeletons.dart';
import '../../../../core/widgets/state_views.dart';
import '../viewmodels/tasks_viewmodel.dart';

class TasksView extends ConsumerStatefulWidget {
  const TasksView({super.key});

  @override
  ConsumerState<TasksView> createState() => _TasksViewState();
}

class _TasksViewState extends ConsumerState<TasksView> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _showCreateDialog() async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String priority = 'medium';
    DateTime? dueDate;

    final created = await showAdaptiveFormDialog<bool>(
      context: context,
      title: AppStrings.newTaskButton,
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
              maxLines: 2,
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
                Expanded(
                  child: Text(
                    dueDate != null
                        ? DateFormat('yyyy-MM-dd').format(dueDate!)
                        : AppStrings.noDueDate,
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: dueDate ?? DateTime.now(),
                      firstDate: DateTime(2024),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null) {
                      setState(() => dueDate = picked);
                    }
                  },
                  child: const Text(AppStrings.pickDateButton),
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
          onPressed: () {
            if (titleCtrl.text.trim().isNotEmpty) {
              Navigator.pop(ctx, true);
            }
          },
          child: const Text(AppStrings.saveButton),
        ),
      ],
    );

    if (created == true) {
      await ref
          .read(tasksViewModelProvider.notifier)
          .createTask(
            title: titleCtrl.text.trim(),
            description: descCtrl.text.trim().isEmpty
                ? null
                : descCtrl.text.trim(),
            priority: priority,
            dueDate: dueDate,
          );
    }
    titleCtrl.dispose();
    descCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tasksViewModelProvider);
    final dateFmt = DateFormat('MMM d, yyyy');

    return Column(
      children: [
        Padding(
          padding: AppSpacing.pagePadding,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      decoration: const InputDecoration(
                        hintText: AppStrings.searchTasksHint,
                        prefixIcon: Icon(Icons.search),
                      ),
                      onSubmitted: (val) => ref
                          .read(tasksViewModelProvider.notifier)
                          .setFilters(search: val),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  FilledButton.icon(
                    onPressed: _showCreateDialog,
                    icon: const Icon(Icons.add),
                    label: const Text(AppStrings.newTaskButton),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text(AppStrings.filterAll),
                      selected:
                          state.statusFilter == null && state.dueFilter == null,
                      onSelected: (_) => ref
                          .read(tasksViewModelProvider.notifier)
                          .setFilters(status: null, dueFilter: null),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    FilterChip(
                      label: const Text(AppStrings.filterPending),
                      selected: state.statusFilter == 'pending',
                      onSelected: (_) => ref
                          .read(tasksViewModelProvider.notifier)
                          .setFilters(status: 'pending'),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    FilterChip(
                      label: const Text(AppStrings.filterToday),
                      selected: state.dueFilter == 'today',
                      onSelected: (_) => ref
                          .read(tasksViewModelProvider.notifier)
                          .setFilters(dueFilter: 'today'),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    FilterChip(
                      label: const Text(AppStrings.filterCompleted),
                      selected: state.statusFilter == 'completed',
                      onSelected: (_) => ref
                          .read(tasksViewModelProvider.notifier)
                          .setFilters(status: 'completed'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Builder(
            builder: (context) {
              if (state.isLoading && state.items.isEmpty) {
                return const CardListSkeleton();
              }
              if (state.errorMessage != null && state.items.isEmpty) {
                return ErrorStateView(
                  message: state.errorMessage!,
                  onRetry: () =>
                      ref.read(tasksViewModelProvider.notifier).loadTasks(),
                );
              }
              if (state.items.isEmpty) {
                return const EmptyStateView(
                  icon: Icons.task_alt,
                  title: AppStrings.tasksEmptyTitle,
                  subtitle: AppStrings.tasksEmptySubtitle,
                );
              }
              return RefreshIndicator(
                onRefresh: () =>
                    ref.read(tasksViewModelProvider.notifier).loadTasks(),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  itemCount: state.items.length,
                  itemBuilder: (context, idx) {
                    final task = state.items[idx];
                    return Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: ListTile(
                        onTap: () => context.go('/tasks/${task.id}'),
                        leading: Checkbox(
                          value: task.status == 'completed',
                          onChanged: task.status == 'completed'
                              ? null
                              : (_) => ref
                                    .read(tasksViewModelProvider.notifier)
                                    .completeTask(task.id),
                        ),
                        title: Text(
                          task.title,
                          style: task.status == 'completed'
                              ? const TextStyle(
                                  decoration: TextDecoration.lineThrough,
                                )
                              : null,
                        ),
                        subtitle: Text(
                          task.dueDate != null
                              ? dateFmt.format(task.dueDate!)
                              : AppStrings.noDueDate,
                        ),
                        trailing: PriorityBadge(priority: task.priority),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
