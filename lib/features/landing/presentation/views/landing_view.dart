import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/external_link.dart';
import '../../../../core/widgets/priority_badge.dart';

class _DemoSuggestion {
  const _DemoSuggestion({
    required this.id,
    required this.title,
    required this.priority,
    required this.dueDate,
    this.status = 'pending',
  });

  final String id;
  final String title;
  final String priority;
  final String dueDate;
  final String status;

  _DemoSuggestion copyWith({String? status}) {
    return _DemoSuggestion(
      id: id,
      title: title,
      priority: priority,
      dueDate: dueDate,
      status: status ?? this.status,
    );
  }
}

class LandingView extends StatefulWidget {
  const LandingView({super.key});

  @override
  State<LandingView> createState() => _LandingViewState();
}

class _LandingViewState extends State<LandingView> {
  final _scrollCtrl = ScrollController();
  final _workflowKey = GlobalKey();
  final _featuresKey = GlobalKey();
  final _stackKey = GlobalKey();

  bool _previewExtracted = true;
  late List<_DemoSuggestion> _demoItems = _initialDemoItems();

  static List<_DemoSuggestion> _initialDemoItems() => const [
    _DemoSuggestion(
      id: 'd1',
      title: 'Finish the homepage',
      priority: 'high',
      dueDate: '2026-12-04',
    ),
    _DemoSuggestion(
      id: 'd2',
      title: 'Send updated quotation to client',
      priority: 'medium',
      dueDate: AppStrings.noDueDate,
    ),
    _DemoSuggestion(
      id: 'd3',
      title: 'Arrange a meeting',
      priority: 'medium',
      dueDate: '2026-12-07',
    ),
  ];

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _setDemoStatus(String id, String status) {
    setState(() {
      _demoItems = _demoItems
          .map((item) => item.id == id ? item.copyWith(status: status) : item)
          .toList();
    });
  }

  void _resetDemo() {
    setState(() {
      _previewExtracted = true;
      _demoItems = _initialDemoItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 920;

    return Scaffold(
      appBar: _LandingNavBar(
        isWide: isWide,
        onWorkflowTap: () => _scrollTo(_workflowKey),
        onFeaturesTap: () => _scrollTo(_featuresKey),
        onStackTap: () => _scrollTo(_stackKey),
      ),
      body: SingleChildScrollView(
        controller: _scrollCtrl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _HeroSection(
              isWide: isWide,
              previewExtracted: _previewExtracted,
              demoItems: _demoItems,
              onTriggerPreview: _resetDemo,
              onUpdateStatus: _setDemoStatus,
            ),
            _SectionContainer(
              key: _workflowKey,
              backgroundColor: scheme.surface,
              child: const _WorkflowSection(),
            ),
            _SectionContainer(
              key: _featuresKey,
              backgroundColor: scheme.surfaceContainerLow,
              child: const _FeaturesSection(),
            ),
            _SectionContainer(
              key: _stackKey,
              backgroundColor: scheme.surface,
              child: const _TechAndFooterSection(),
            ),
          ],
        ),
      ),
    );
  }
}

class _LandingNavBar extends StatelessWidget implements PreferredSizeWidget {
  const _LandingNavBar({
    required this.isWide,
    required this.onWorkflowTap,
    required this.onFeaturesTap,
    required this.onStackTap,
  });

  final bool isWide;
  final VoidCallback onWorkflowTap;
  final VoidCallback onFeaturesTap;
  final VoidCallback onStackTap;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final showCompactActions = MediaQuery.sizeOf(context).width < 520;
    return AppBar(
      backgroundColor: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      titleSpacing: AppSpacing.lg,
      title: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: Image.asset(
              'assets/images/app_icon.png',
              width: 34,
              height: 34,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              AppStrings.appName,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          if (isWide) ...[
            const SizedBox(width: AppSpacing.xl),
            TextButton(
              onPressed: onWorkflowTap,
              child: const Text(AppStrings.landingNavWorkflow),
            ),
            TextButton(
              onPressed: onFeaturesTap,
              child: const Text(AppStrings.landingNavFeatures),
            ),
            TextButton(
              onPressed: onStackTap,
              child: const Text(AppStrings.landingNavStack),
            ),
          ],
        ],
      ),
      actions: [
        if (showCompactActions)
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: FilledButton(
              onPressed: () => context.go('/login'),
              child: const Text(AppStrings.signInButton),
            ),
          )
        else ...[
          TextButton(
            onPressed: () => context.go('/login'),
            child: const Text(AppStrings.signInButton),
          ),
          const SizedBox(width: AppSpacing.xs),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.lg),
            child: FilledButton(
              onPressed: () => context.go('/register'),
              child: const Text(AppStrings.landingGetStarted),
            ),
          ),
        ],
      ],
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({
    required this.isWide,
    required this.previewExtracted,
    required this.demoItems,
    required this.onTriggerPreview,
    required this.onUpdateStatus,
  });

  final bool isWide;
  final bool previewExtracted;
  final List<_DemoSuggestion> demoItems;
  final VoidCallback onTriggerPreview;
  final void Function(String id, String status) onUpdateStatus;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.darkBackground, AppColors.darkSurfaceContainer],
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xxl,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
          child: isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 6,
                      child: _HeroCopy(onTriggerPreview: onTriggerPreview),
                    ),
                    const SizedBox(width: AppSpacing.xl),
                    Expanded(
                      flex: 5,
                      child: _InteractivePreviewCard(
                        previewExtracted: previewExtracted,
                        demoItems: demoItems,
                        onReset: onTriggerPreview,
                        onUpdateStatus: onUpdateStatus,
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _HeroCopy(onTriggerPreview: onTriggerPreview),
                    const SizedBox(height: AppSpacing.xl),
                    _InteractivePreviewCard(
                      previewExtracted: previewExtracted,
                      demoItems: demoItems,
                      onReset: onTriggerPreview,
                      onUpdateStatus: onUpdateStatus,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({required this.onTriggerPreview});

  final VoidCallback onTriggerPreview;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.18),
            borderRadius: AppRadius.chip,
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.45),
            ),
          ),
          child: Text(
            AppStrings.landingBadge,
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.darkTextPrimary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          AppStrings.landingHeroTitle,
          style: textTheme.displaySmall?.copyWith(
            color: AppColors.darkTextPrimary,
            fontWeight: FontWeight.bold,
            height: 1.15,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          AppStrings.landingHeroSubtitle,
          style: textTheme.bodyLarge?.copyWith(
            color: AppColors.darkTextSecondary,
            height: 1.5,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: [
            FilledButton.icon(
              onPressed: () => context.go('/login'),
              icon: const Icon(Icons.login),
              label: const Text(AppStrings.landingSignInWorkspace),
            ),
            OutlinedButton.icon(
              onPressed: onTriggerPreview,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.darkTextPrimary,
                side: const BorderSide(color: AppColors.darkBorder),
              ),
              icon: const Icon(Icons.auto_awesome),
              label: const Text(AppStrings.landingTryPreview),
            ),
          ],
        ),
      ],
    );
  }
}

class _InteractivePreviewCard extends StatelessWidget {
  const _InteractivePreviewCard({
    required this.previewExtracted,
    required this.demoItems,
    required this.onReset,
    required this.onUpdateStatus,
  });

  final bool previewExtracted;
  final List<_DemoSuggestion> demoItems;
  final VoidCallback onReset;
  final void Function(String id, String status) onUpdateStatus;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final semantic = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: scheme.surfaceContainerLowest,
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, color: scheme.primary, size: 18),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    AppStrings.landingPreviewHeader,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onReset,
                  child: const Text(AppStrings.landingPreviewReset),
                ),
              ],
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: AppRadius.card,
              ),
              child: Text(
                '"${AppStrings.landingPreviewNote}"',
                style: textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (previewExtracted)
              ...demoItems.map(
                (item) => Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: AppRadius.card,
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          PriorityBadge(priority: item.priority),
                          StatusBadge(status: item.status),
                          Text(item.dueDate, style: textTheme.labelSmall),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        item.title,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (item.status == 'pending') ...[
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            FilledButton.tonal(
                              onPressed: () =>
                                  onUpdateStatus(item.id, 'approved'),
                              child: const Text(AppStrings.approveButton),
                            ),
                            TextButton(
                              onPressed: () =>
                                  onUpdateStatus(item.id, 'rejected'),
                              child: const Text(AppStrings.rejectButton),
                            ),
                          ],
                        ),
                      ] else ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          item.status == 'approved'
                              ? 'Approved in preview'
                              : 'Rejected in preview',
                          style: textTheme.labelSmall?.copyWith(
                            color: item.status == 'approved'
                                ? semantic.success
                                : semantic.danger,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            Text(
              AppStrings.landingPreviewHint,
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionContainer extends StatelessWidget {
  const _SectionContainer({
    super.key,
    required this.backgroundColor,
    required this.child,
  });

  final Color backgroundColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundColor,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xxl,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
          child: child,
        ),
      ),
    );
  }
}

class _WorkflowSection extends StatelessWidget {
  const _WorkflowSection();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const steps = [
      (
        Icons.inbox_outlined,
        AppStrings.landingStep1Title,
        AppStrings.landingStep1Body,
      ),
      (
        Icons.auto_awesome_outlined,
        AppStrings.landingStep2Title,
        AppStrings.landingStep2Body,
      ),
      (
        Icons.fact_check_outlined,
        AppStrings.landingStep3Title,
        AppStrings.landingStep3Body,
      ),
      (
        Icons.sync_alt,
        AppStrings.landingStep4Title,
        AppStrings.landingStep4Body,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.landingWorkflowTitle,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          AppStrings.landingWorkflowSubtitle,
          style: textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        LayoutBuilder(
          builder: (context, constraints) {
            final colCount = constraints.maxWidth >= 960
                ? 4
                : (constraints.maxWidth >= 600 ? 2 : 1);
            final cardW =
                (constraints.maxWidth - AppSpacing.md * (colCount - 1)) /
                colCount;
            return Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: steps
                  .map(
                    (s) => SizedBox(
                      width: cardW,
                      child: _InfoCard(icon: s.$1, title: s.$2, body: s.$3),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _FeaturesSection extends StatelessWidget {
  const _FeaturesSection();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const features = [
      (
        Icons.layers_outlined,
        AppStrings.landingFeatureM3Title,
        AppStrings.landingFeatureM3Body,
      ),
      (
        Icons.verified_user_outlined,
        AppStrings.landingFeatureSafeTitle,
        AppStrings.landingFeatureSafeBody,
      ),
      (
        Icons.bolt_outlined,
        AppStrings.landingFeatureSyncTitle,
        AppStrings.landingFeatureSyncBody,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.landingFeaturesTitle,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppSpacing.xl),
        LayoutBuilder(
          builder: (context, constraints) {
            final colCount = constraints.maxWidth >= 880 ? 3 : 1;
            final cardW =
                (constraints.maxWidth - AppSpacing.md * (colCount - 1)) /
                colCount;
            return Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: features
                  .map(
                    (f) => SizedBox(
                      width: cardW,
                      child: _InfoCard(icon: f.$1, title: f.$2, body: f.$3),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _TechAndFooterSection extends StatelessWidget {
  const _TechAndFooterSection();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    const metrics = [
      (AppStrings.landingMetric1Val, AppStrings.landingMetric1Lbl),
      (AppStrings.landingMetric2Val, AppStrings.landingMetric2Lbl),
      (AppStrings.landingMetric3Val, AppStrings.landingMetric3Lbl),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          AppStrings.landingStackTitle,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          AppStrings.landingStackSubtitle,
          style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.xl),
        LayoutBuilder(
          builder: (context, constraints) {
            final colCount = constraints.maxWidth >= 720 ? 3 : 1;
            final cardW =
                (constraints.maxWidth - AppSpacing.md * (colCount - 1)) /
                colCount;
            return Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: metrics
                  .map(
                    (m) => SizedBox(
                      width: cardW,
                      child: Card(
                        child: Padding(
                          padding: AppSpacing.cardPadding,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.$1,
                                style: textTheme.headlineSmall?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(m.$2, style: textTheme.bodyMedium),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
        const SizedBox(height: AppSpacing.xxl),
        Card(
          color: scheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              children: [
                Text(
                  AppStrings.landingFooterCtaTitle,
                  textAlign: TextAlign.center,
                  style: textTheme.titleLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.sm,
                  alignment: WrapAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: () => context.go('/login'),
                      icon: const Icon(Icons.login),
                      label: const Text(AppStrings.signInButton),
                    ),
                    OutlinedButton(
                      onPressed: () => context.go('/register'),
                      child: const Text(AppStrings.signUpButton),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          AppStrings.landingCreatedBy,
          textAlign: TextAlign.center,
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          alignment: WrapAlignment.center,
          children: [
            ActionChip(
              avatar: Icon(Icons.work_outline, size: 16, color: scheme.primary),
              label: const Text(AppStrings.landingLinkedInLabel),
              onPressed: () => openExternalUrl(AppStrings.landingLinkedInUrl),
            ),
            ActionChip(
              avatar: Icon(Icons.code, size: 16, color: scheme.primary),
              label: const Text(AppStrings.landingGitHubProfileLabel),
              onPressed: () =>
                  openExternalUrl(AppStrings.landingGitHubProfileUrl),
            ),
            ActionChip(
              avatar: Icon(
                Icons.phone_android_outlined,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
              label: const Text(AppStrings.landingAppRepoLabel),
              onPressed: () => openExternalUrl(AppStrings.landingAppRepoUrl),
            ),
            ActionChip(
              avatar: Icon(
                Icons.dns_outlined,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
              label: const Text(AppStrings.landingApiRepoLabel),
              onPressed: () => openExternalUrl(AppStrings.landingApiRepoUrl),
            ),
          ],
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: scheme.primary),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              body,
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
