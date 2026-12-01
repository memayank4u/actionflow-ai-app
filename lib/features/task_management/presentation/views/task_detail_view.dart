import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/priority_badge.dart';
import '../../../../core/widgets/shimmer_skeletons.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../notifications/presentation/viewmodels/reminders_viewmodel.dart';
import '../../domain/entities/task_entity.dart';
import '../viewmodels/tasks_viewmodel.dart';

class TaskDetailView extends ConsumerStatefulWidget {
  const TaskDetailView({super.key, required this.taskId});

  final String taskId;

  @override
  ConsumerState<TaskDetailView> createState() => _TaskDetailViewState();
}

class _TaskDetailViewState extends ConsumerState<TaskDetailView> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  TaskEntity? _task;
  String _priority = 'medium';
  DateTime? _dueDate;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final fetched = await ref
          .read(taskRepositoryProvider)
          .getTask(widget.taskId);
      if (!mounted) return;
      _titleCtrl.text = fetched.title;
      _descCtrl.text = fetched.description ?? '';
      setState(() {
        _task = fetched;
        _priority = fetched.priority;
        _dueDate = fetched.dueDate;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    final ok = await ref
        .read(tasksViewModelProvider.notifier)
        .updateTask(
          widget.taskId,
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          priority: _priority,
          dueDate: _dueDate,
          clearDueDate: _dueDate == null,
        );
    if (ok && mounted) {
      await _load();
    }
  }

  Future<void> _scheduleReminder() async {
    final task = _task;
    if (task == null) return;
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(hours: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );
    if (time == null || !mounted) return;

    final scheduled = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    final ok = await ref
        .read(remindersViewModelProvider.notifier)
        .scheduleReminder(
          taskId: task.id,
          taskTitle: task.title,
          scheduledAt: scheduled,
        );
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.reminderScheduledMsg)),
      );
    }
  }

  Future<void> _confirmDelete() async {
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
            child: const Text(AppStrings.deleteButton),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      final ok = await ref
          .read(tasksViewModelProvider.notifier)
          .deleteTask(widget.taskId);
      if (ok && mounted) context.go('/tasks');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const TaskDetailSkeleton();
    if (_error != null) return ErrorStateView(message: _error!, onRetry: _load);
    final task = _task!;

    return SingleChildScrollView(
      padding: AppSpacing.pagePadding,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Card(
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      StatusBadge(status: task.status),
                      TextButton.icon(
                        onPressed: () => context.go('/tasks'),
                        icon: const Icon(Icons.arrow_back),
                        label: const Text(AppStrings.tasksTitle),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(
                      labelText: AppStrings.taskTitleLabel,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _descCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: AppStrings.taskDescriptionLabel,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DropdownButtonFormField<String>(
                    initialValue: _priority,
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
                      if (v != null) setState(() => _priority = v);
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${AppStrings.dueDateLabel}: ${_dueDate != null ? DateFormat('yyyy-MM-dd').format(_dueDate!) : AppStrings.noDueDate}',
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _dueDate ?? DateTime.now(),
                            firstDate: DateTime(2024),
                            lastDate: DateTime(2035),
                          );
                          if (picked != null) setState(() => _dueDate = picked);
                        },
                        child: const Text(AppStrings.pickDateButton),
                      ),
                      if (_dueDate != null)
                        TextButton(
                          onPressed: () => setState(() => _dueDate = null),
                          child: const Text(AppStrings.clearDateButton),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      FilledButton.icon(
                        onPressed: _save,
                        icon: const Icon(Icons.save_outlined),
                        label: const Text(AppStrings.saveButton),
                      ),
                      if (task.status != 'completed')
                        FilledButton.tonalIcon(
                          onPressed: () async {
                            await ref
                                .read(tasksViewModelProvider.notifier)
                                .completeTask(task.id);
                            await _load();
                          },
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text(AppStrings.completeButton),
                        ),
                      OutlinedButton.icon(
                        onPressed: _scheduleReminder,
                        icon: const Icon(Icons.alarm_add_outlined),
                        label: const Text(AppStrings.scheduleReminderTitle),
                      ),
                      TextButton.icon(
                        onPressed: _confirmDelete,
                        icon: const Icon(Icons.delete_outline),
                        label: const Text(AppStrings.deleteButton),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
