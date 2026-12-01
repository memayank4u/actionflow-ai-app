import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

Future<T?> showAdaptiveFormDialog<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder contentBuilder,
  required List<Widget> Function(BuildContext ctx) actionsBuilder,
}) {
  final isMobile = MediaQuery.sizeOf(context).width < 600;
  if (isMobile) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          bottom: MediaQuery.viewInsetsOf(ctx).bottom + AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            Flexible(child: SingleChildScrollView(child: contentBuilder(ctx))),
            const SizedBox(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: actionsBuilder(ctx),
            ),
          ],
        ),
      ),
    );
  }
  return showDialog<T>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(child: contentBuilder(ctx)),
      actions: actionsBuilder(ctx),
    ),
  );
}
