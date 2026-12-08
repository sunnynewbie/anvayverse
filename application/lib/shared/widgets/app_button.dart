import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';

/// Button visual variants adhering to Open/Closed Principle
enum AppButtonVariant {
  primary,
  secondary,
  outlined,
  ghost,
  destructive,
}

/// Button size scales adhering to Open/Closed Principle
enum AppButtonSize {
  small,
  medium,
  large,
}

/// Reusable, production-grade Button component following SOLID principles:
/// - Single Responsibility (SRP): Handles devotional button presentation, states, and accessibility.
/// - Open/Closed (OCP): Extensible via [AppButtonVariant], [AppButtonSize], and custom parameters without modifying core logic.
/// - Liskov Substitution (LSP): Fully interchangeable stateless widget for any interactive CTA.
/// - Interface Segregation (ISP): Focused, decoupled parameters with sensible defaults.
/// - Dependency Inversion (DIP): Relies on abstractions (callbacks, design tokens) rather than feature-specific classes.
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool isLoading;
  final bool isFullWidth;
  final Widget? icon;
  final bool isIconTrailing;
  final String? semanticLabel;
  final String? semanticHint;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.isLoading = false,
    this.isFullWidth = false,
    this.icon,
    this.isIconTrailing = false,
    this.semanticLabel,
    this.semanticHint,
  });

  /// Factory for a primary button (Saffron theme)
  factory AppButton.primary({
    Key? key,
    required String label,
    required VoidCallback? onPressed,
    AppButtonSize size = AppButtonSize.medium,
    bool isLoading = false,
    bool isFullWidth = false,
    Widget? icon,
    bool isIconTrailing = false,
    String? semanticLabel,
    String? semanticHint,
  }) {
    return AppButton(
      key: key,
      label: label,
      onPressed: onPressed,
      variant: AppButtonVariant.primary,
      size: size,
      isLoading: isLoading,
      isFullWidth: isFullWidth,
      icon: icon,
      isIconTrailing: isIconTrailing,
      semanticLabel: semanticLabel,
      semanticHint: semanticHint,
    );
  }

  /// Factory for an outlined button (Bordered with Saffron accent)
  factory AppButton.outlined({
    Key? key,
    required String label,
    required VoidCallback? onPressed,
    AppButtonSize size = AppButtonSize.medium,
    bool isLoading = false,
    bool isFullWidth = false,
    Widget? icon,
    bool isIconTrailing = false,
    String? semanticLabel,
    String? semanticHint,
  }) {
    return AppButton(
      key: key,
      label: label,
      onPressed: onPressed,
      variant: AppButtonVariant.outlined,
      size: size,
      isLoading: isLoading,
      isFullWidth: isFullWidth,
      icon: icon,
      isIconTrailing: isIconTrailing,
      semanticLabel: semanticLabel,
      semanticHint: semanticHint,
    );
  }

  /// Factory for a secondary subtle button (CardAlt background)
  factory AppButton.secondary({
    Key? key,
    required String label,
    required VoidCallback? onPressed,
    AppButtonSize size = AppButtonSize.medium,
    bool isLoading = false,
    bool isFullWidth = false,
    Widget? icon,
    bool isIconTrailing = false,
    String? semanticLabel,
    String? semanticHint,
  }) {
    return AppButton(
      key: key,
      label: label,
      onPressed: onPressed,
      variant: AppButtonVariant.secondary,
      size: size,
      isLoading: isLoading,
      isFullWidth: isFullWidth,
      icon: icon,
      isIconTrailing: isIconTrailing,
      semanticLabel: semanticLabel,
      semanticHint: semanticHint,
    );
  }

  /// Factory for a destructive / warning button
  factory AppButton.destructive({
    Key? key,
    required String label,
    required VoidCallback? onPressed,
    AppButtonSize size = AppButtonSize.medium,
    bool isLoading = false,
    bool isFullWidth = false,
    Widget? icon,
    bool isIconTrailing = false,
    String? semanticLabel,
    String? semanticHint,
  }) {
    return AppButton(
      key: key,
      label: label,
      onPressed: onPressed,
      variant: AppButtonVariant.destructive,
      size: size,
      isLoading: isLoading,
      isFullWidth: isFullWidth,
      icon: icon,
      isIconTrailing: isIconTrailing,
      semanticLabel: semanticLabel,
      semanticHint: semanticHint,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = onPressed != null && !isLoading;
    final buttonPadding = _getPadding(size);
    final minHeight = _getMinHeight(size);
    final fontSize = _getFontSize(size);

    final Color backgroundColor = _getBackgroundColor(variant, isEnabled);
    final Color foregroundColor = _getForegroundColor(variant, isEnabled);
    final BorderSide borderSide = _getBorderSide(variant, isEnabled);

    final Widget content = Row(
      mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: fontSize,
            height: fontSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
            ),
          ),
          const SizedBox(width: 8),
        ] else if (icon != null && !isIconTrailing) ...[
          icon!,
          const SizedBox(width: 8),
        ],
        Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: foregroundColor,
            fontFamilyFallback: AppTypography.fontFallbacks,
          ),
        ),
        if (!isLoading && icon != null && isIconTrailing) ...[
          const SizedBox(width: 8),
          icon!,
        ],
      ],
    );

    return Semantics(
      button: true,
      enabled: isEnabled,
      label: semanticLabel ?? label,
      hint: semanticHint,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: minHeight,
          minWidth: isFullWidth ? double.infinity : 48.0,
        ),
        child: Material(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: isEnabled ? onPressed : null,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: buttonPadding,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.fromBorderSide(borderSide),
              ),
              alignment: Alignment.center,
              child: content,
            ),
          ),
        ),
      ),
    );
  }

  EdgeInsets _getPadding(AppButtonSize size) {
    switch (size) {
      case AppButtonSize.small:
        return const EdgeInsets.symmetric(horizontal: 12, vertical: 8);
      case AppButtonSize.medium:
        return const EdgeInsets.symmetric(horizontal: 16, vertical: 12);
      case AppButtonSize.large:
        return const EdgeInsets.symmetric(horizontal: 20, vertical: 14);
    }
  }

  double _getMinHeight(AppButtonSize size) {
    switch (size) {
      case AppButtonSize.small:
        return 48.0; // Enforces minimum 48dp touch target rule
      case AppButtonSize.medium:
        return 48.0;
      case AppButtonSize.large:
        return 54.0;
    }
  }

  double _getFontSize(AppButtonSize size) {
    switch (size) {
      case AppButtonSize.small:
        return 12.0;
      case AppButtonSize.medium:
        return 14.0;
      case AppButtonSize.large:
        return 16.0;
    }
  }

  Color _getBackgroundColor(AppButtonVariant variant, bool isEnabled) {
    if (!isEnabled) {
      return AppColors.border.withValues(alpha: 0.5);
    }
    switch (variant) {
      case AppButtonVariant.primary:
        return AppColors.saffron;
      case AppButtonVariant.secondary:
        return AppColors.saffronLight;
      case AppButtonVariant.outlined:
        return Colors.transparent;
      case AppButtonVariant.ghost:
        return Colors.transparent;
      case AppButtonVariant.destructive:
        return AppColors.destructive;
    }
  }

  Color _getForegroundColor(AppButtonVariant variant, bool isEnabled) {
    if (!isEnabled) {
      return AppColors.textMuted;
    }
    switch (variant) {
      case AppButtonVariant.primary:
        return AppColors.textOnSaffron;
      case AppButtonVariant.secondary:
        return AppColors.saffron;
      case AppButtonVariant.outlined:
        return AppColors.saffron;
      case AppButtonVariant.ghost:
        return AppColors.textPrimary;
      case AppButtonVariant.destructive:
        return Colors.white;
    }
  }

  BorderSide _getBorderSide(AppButtonVariant variant, bool isEnabled) {
    if (!isEnabled) {
      return BorderSide.none;
    }
    switch (variant) {
      case AppButtonVariant.outlined:
        return const BorderSide(color: AppColors.saffron, width: 1.2);
      case AppButtonVariant.secondary:
        return BorderSide(color: AppColors.saffron.withValues(alpha: 0.2), width: 1);
      default:
        return BorderSide.none;
    }
  }
}

