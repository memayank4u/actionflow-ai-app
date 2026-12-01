import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class PriorityBadge extends StatelessWidget {
  const PriorityBadge({super.key, required this.priority});

  final String priority;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final (label, fg, bg) = switch (priority) {
      'high' => (
        AppStrings.priorityHigh,
        semantic.danger,
        semantic.dangerContainer,
      ),
      'low' => (AppStrings.priorityLow, semantic.info, semantic.infoContainer),
      _ => (
        AppStrings.priorityMedium,
        semantic.warning,
        semantic.warningContainer,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.chip),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: fg,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final (fg, bg) = switch (status) {
      'completed' ||
      'succeeded' ||
      'executed' => (semantic.success, semantic.successContainer),
      'failed' || 'rejected' => (semantic.danger, semantic.dangerContainer),
      'awaiting_approval' ||
      'pending' => (semantic.warning, semantic.warningContainer),
      _ => (semantic.info, semantic.infoContainer),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.chip),
      child: Text(
        status.replaceAll('_', ' ').toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: fg,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
