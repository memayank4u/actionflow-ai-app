import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../theme/app_spacing.dart';

class ShimmerScope extends StatefulWidget {
  const ShimmerScope({super.key, required this.child});

  final Widget child;

  @override
  State<ShimmerScope> createState() => _ShimmerScopeState();
}

class _ShimmerScopeState extends State<ShimmerScope>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ShimmerAnimation(animation: _controller, child: widget.child);
  }
}

class _ShimmerAnimation extends InheritedWidget {
  const _ShimmerAnimation({required this.animation, required super.child});

  final Animation<double> animation;

  static Animation<double>? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ShimmerAnimation>()
        ?.animation;
  }

  @override
  bool updateShouldNotify(_ShimmerAnimation oldWidget) =>
      animation != oldWidget.animation;
}

class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    required this.height,
    this.width,
    this.borderRadius,
  });

  final double height;
  final double? width;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final baseColor = scheme.surfaceContainerHigh;
    final highlightColor = scheme.surfaceContainerLowest;
    final animation = _ShimmerAnimation.maybeOf(context);

    Widget buildRect(double slide) {
      return Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          borderRadius: borderRadius ?? BorderRadius.circular(AppRadius.sm),
          gradient: LinearGradient(
            begin: Alignment(-1.5 + slide * 3.0, -0.2),
            end: Alignment(-0.5 + slide * 3.0, 0.2),
            colors: [baseColor, highlightColor, baseColor],
          ),
        ),
      );
    }

    if (animation == null) {
      return buildRect(0.35);
    }

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) => buildRect(animation.value),
    );
  }
}

class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerScope(
      child: ListView(
        padding: AppSpacing.pagePadding,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              ShimmerBox(height: 28, width: 200),
              ShimmerBox(height: 40, width: 140),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 900 ? 4 : 2;
              final cardWidth =
                  (constraints.maxWidth - (AppSpacing.md * (columns - 1))) /
                  columns;
              return Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: List.generate(
                  4,
                  (_) => SizedBox(
                    width: cardWidth,
                    child: const Card(
                      child: Padding(
                        padding: AppSpacing.cardPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ShimmerBox(height: 24, width: 24),
                            SizedBox(height: AppSpacing.md),
                            ShimmerBox(height: 30, width: 52),
                            SizedBox(height: AppSpacing.xs),
                            ShimmerBox(height: 14, width: 88),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.xl),
          const ShimmerBox(height: 20, width: 160),
          const SizedBox(height: AppSpacing.sm),
          ...List.generate(
            3,
            (_) => const Card(
              margin: EdgeInsets.only(bottom: AppSpacing.sm),
              child: Padding(
                padding: AppSpacing.cardPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBox(height: 16, width: 210),
                    SizedBox(height: AppSpacing.sm),
                    ShimmerBox(height: 12, width: 130),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CardListSkeleton extends StatelessWidget {
  const CardListSkeleton({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ShimmerScope(
      child: ListView.builder(
        padding: AppSpacing.pagePadding,
        itemCount: itemCount,
        itemBuilder: (context, _) => const Card(
          margin: EdgeInsets.only(bottom: AppSpacing.md),
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ShimmerBox(height: 20, width: 64),
                    SizedBox(width: AppSpacing.sm),
                    ShimmerBox(height: 20, width: 96),
                  ],
                ),
                SizedBox(height: AppSpacing.md),
                ShimmerBox(height: 18, width: 240),
                SizedBox(height: AppSpacing.sm),
                ShimmerBox(height: 14, width: 150),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SmartInboxProcessingSkeleton extends StatelessWidget {
  const SmartInboxProcessingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShimmerScope(
      child: Card(
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ShimmerBox(height: 20, width: 180),
                  ShimmerBox(height: 20, width: 90),
                ],
              ),
              SizedBox(height: AppSpacing.lg),
              ShimmerBox(height: 16, width: 260),
              SizedBox(height: AppSpacing.sm),
              ShimmerBox(height: 16, width: 220),
              SizedBox(height: AppSpacing.sm),
              ShimmerBox(height: 16, width: 190),
            ],
          ),
        ),
      ),
    );
  }
}

class TaskDetailSkeleton extends StatelessWidget {
  const TaskDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerScope(
      child: Padding(
        padding: AppSpacing.pagePadding,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: const Card(
              child: Padding(
                padding: AppSpacing.cardPadding,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShimmerBox(height: 22, width: 90),
                    SizedBox(height: AppSpacing.lg),
                    ShimmerBox(height: 48),
                    SizedBox(height: AppSpacing.md),
                    ShimmerBox(height: 96),
                    SizedBox(height: AppSpacing.md),
                    ShimmerBox(height: 48),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BrandedSplashView extends StatelessWidget {
  const BrandedSplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ShimmerScope(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/images/app_icon.png', width: 72, height: 72),
              const SizedBox(height: AppSpacing.md),
              Text(
                AppStrings.appName,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const ShimmerBox(height: 6, width: 140),
            ],
          ),
        ),
      ),
    );
  }
}
