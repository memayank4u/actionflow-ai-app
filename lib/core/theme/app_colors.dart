import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  // Brand Palette (Clean Productivity SaaS)
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryDark = Color(0xFF1D4ED8);
  static const Color secondary = Color(0xFF0F766E);
  static const Color accent = Color(0xFF7C3AED);

  // Light Neutrals & M3 Tonal Surfaces
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceLow = Color(0xFFF8FAFC);
  static const Color lightSurfaceContainer = Color(0xFFF1F5F9);
  static const Color lightSurfaceHigh = Color(0xFFE2E8F0);
  static const Color lightSurfaceHighest = Color(0xFFCBD5E1);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);

  // Dark Neutrals & M3 Tonal Surfaces
  static const Color darkBackground = Color(0xFF0B1120);
  static const Color darkSurface = Color(0xFF111827);
  static const Color darkSurfaceLow = Color(0xFF131C2E);
  static const Color darkSurfaceContainer = Color(0xFF1E293B);
  static const Color darkSurfaceHigh = Color(0xFF283548);
  static const Color darkSurfaceHighest = Color(0xFF334155);
  static const Color darkBorder = Color(0xFF334155);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);

  // Semantic Tokens
  static const Color success = Color(0xFF16A34A);
  static const Color successContainer = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFD97706);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerContainer = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF0284C7);
  static const Color infoContainer = Color(0xFFE0F2FE);
}

@immutable
class ActionFlowColors extends ThemeExtension<ActionFlowColors> {
  const ActionFlowColors({
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
    required this.danger,
    required this.dangerContainer,
    required this.info,
    required this.infoContainer,
    required this.border,
  });

  final Color success;
  final Color successContainer;
  final Color warning;
  final Color warningContainer;
  final Color danger;
  final Color dangerContainer;
  final Color info;
  final Color infoContainer;
  final Color border;

  static const light = ActionFlowColors(
    success: AppColors.success,
    successContainer: AppColors.successContainer,
    warning: AppColors.warning,
    warningContainer: AppColors.warningContainer,
    danger: AppColors.danger,
    dangerContainer: AppColors.dangerContainer,
    info: AppColors.info,
    infoContainer: AppColors.infoContainer,
    border: AppColors.lightBorder,
  );

  static const dark = ActionFlowColors(
    success: Color(0xFF4ADE80),
    successContainer: Color(0xFF14532D),
    warning: Color(0xFFFBBF24),
    warningContainer: Color(0xFF78350F),
    danger: Color(0xFFF87171),
    dangerContainer: Color(0xFF7F1D1D),
    info: Color(0xFF38BDF8),
    infoContainer: Color(0xFF0C4A6E),
    border: AppColors.darkBorder,
  );

  @override
  ActionFlowColors copyWith({
    Color? success,
    Color? successContainer,
    Color? warning,
    Color? warningContainer,
    Color? danger,
    Color? dangerContainer,
    Color? info,
    Color? infoContainer,
    Color? border,
  }) {
    return ActionFlowColors(
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      danger: danger ?? this.danger,
      dangerContainer: dangerContainer ?? this.dangerContainer,
      info: info ?? this.info,
      infoContainer: infoContainer ?? this.infoContainer,
      border: border ?? this.border,
    );
  }

  @override
  ActionFlowColors lerp(ThemeExtension<ActionFlowColors>? other, double t) {
    if (other is! ActionFlowColors) return this;
    return ActionFlowColors(
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerContainer: Color.lerp(dangerContainer, other.dangerContainer, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      border: Color.lerp(border, other.border, t)!,
    );
  }
}

extension ActionFlowThemeContext on BuildContext {
  ActionFlowColors get semanticColors =>
      Theme.of(this).extension<ActionFlowColors>() ?? ActionFlowColors.light;
}
