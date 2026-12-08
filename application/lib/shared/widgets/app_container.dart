import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';

/// Container surface style variants adhering to Open/Closed Principle
enum AppContainerVariant {
  surface,
  alt,
  pearl,
  outlined,
  gradient,
}

/// Reusable, production-grade Container / Card component following SOLID principles:
/// - Single Responsibility (SRP): Standardizes card layout, elevation, border radii, and optional tap feedback.
/// - Open/Closed (OCP): Stylable via [AppContainerVariant] and overrides without modifying the widget internals.
/// - Liskov Substitution (LSP): Universal wrapper applicable to any UI content.
/// - Interface Segregation (ISP): Concise, decoupled attributes with sensible defaults.
/// - Dependency Inversion (DIP): Decoupled from specific screens or domain entities.
class AppContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final AppContainerVariant variant;
  final double borderRadius;
  final Color? customColor;
  final Color? borderColor;
  final double? borderWidth;
  final List<BoxShadow>? customShadows;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final String? semanticHint;
  final double? width;
  final double? height;
  final AlignmentGeometry? alignment;

  const AppContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.margin,
    this.variant = AppContainerVariant.surface,
    this.borderRadius = 16.0,
    this.customColor,
    this.borderColor,
    this.borderWidth,
    this.customShadows,
    this.onTap,
    this.semanticLabel,
    this.semanticHint,
    this.width,
    this.height,
    this.alignment,
  });

  /// Factory for standard white elevated devotional card
  factory AppContainer.card({
    Key? key,
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(14),
    EdgeInsetsGeometry? margin,
    double borderRadius = 16.0,
    VoidCallback? onTap,
    String? semanticLabel,
    String? semanticHint,
  }) {
    return AppContainer(
      key: key,
      padding: padding,
      margin: margin,
      borderRadius: borderRadius,
      variant: AppContainerVariant.surface,
      onTap: onTap,
      semanticLabel: semanticLabel,
      semanticHint: semanticHint,
      child: child,
    );
  }

  /// Factory for subtle warm tinted devotional card (cardAlt)
  factory AppContainer.alt({
    Key? key,
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(14),
    EdgeInsetsGeometry? margin,
    double borderRadius = 16.0,
    VoidCallback? onTap,
    String? semanticLabel,
    String? semanticHint,
  }) {
    return AppContainer(
      key: key,
      padding: padding,
      margin: margin,
      borderRadius: borderRadius,
      variant: AppContainerVariant.alt,
      onTap: onTap,
      semanticLabel: semanticLabel,
      semanticHint: semanticHint,
      child: child,
    );
  }

  /// Factory for sacred saffron hero gradient card
  factory AppContainer.gradient({
    Key? key,
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
    EdgeInsetsGeometry? margin,
    double borderRadius = 20.0,
    VoidCallback? onTap,
    String? semanticLabel,
    String? semanticHint,
  }) {
    return AppContainer(
      key: key,
      padding: padding,
      margin: margin,
      borderRadius: borderRadius,
      variant: AppContainerVariant.gradient,
      onTap: onTap,
      semanticLabel: semanticLabel,
      semanticHint: semanticHint,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final decoration = _getDecoration();
    final radius = BorderRadius.circular(borderRadius);

    Widget containerWidget = Container(
      width: width,
      height: height,
      margin: margin,
      alignment: alignment,
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: Padding(
                  padding: padding,
                  child: child,
                ),
              )
            : Padding(
                padding: padding,
                child: child,
              ),
      ),
    );

    if (onTap != null || semanticLabel != null) {
      return Semantics(
        button: onTap != null,
        label: semanticLabel,
        hint: semanticHint,
        child: containerWidget,
      );
    }

    return containerWidget;
  }

  BoxDecoration _getDecoration() {
    final radius = BorderRadius.circular(borderRadius);
    final effectiveBorderColor = borderColor ?? _getDefaultBorderColor(variant);
    final effectiveBorderWidth = borderWidth ?? 1.0;

    final border = effectiveBorderColor != Colors.transparent
        ? Border.all(color: effectiveBorderColor, width: effectiveBorderWidth)
        : null;

    final shadows = customShadows ?? _getDefaultShadows(variant);

    switch (variant) {
      case AppContainerVariant.surface:
        return BoxDecoration(
          color: customColor ?? AppColors.cardSurface,
          borderRadius: radius,
          border: border,
          boxShadow: shadows,
        );
      case AppContainerVariant.alt:
        return BoxDecoration(
          color: customColor ?? AppColors.cardAlt,
          borderRadius: radius,
          border: border,
          boxShadow: shadows,
        );
      case AppContainerVariant.pearl:
        return BoxDecoration(
          color: customColor ?? AppColors.pearlSurface,
          borderRadius: radius,
          border: border,
          boxShadow: shadows,
        );
      case AppContainerVariant.outlined:
        return BoxDecoration(
          color: customColor ?? Colors.transparent,
          borderRadius: radius,
          border: Border.all(
            color: borderColor ?? AppColors.border,
            width: effectiveBorderWidth,
          ),
        );
      case AppContainerVariant.gradient:
        return BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.cardAlt, AppColors.saffronLight],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: radius,
          border: Border.all(
            color: borderColor ?? AppColors.borderAlt,
            width: effectiveBorderWidth,
          ),
          boxShadow: shadows,
        );
    }
  }

  Color _getDefaultBorderColor(AppContainerVariant variant) {
    switch (variant) {
      case AppContainerVariant.surface:
      case AppContainerVariant.alt:
      case AppContainerVariant.outlined:
        return AppColors.border;
      case AppContainerVariant.pearl:
        return Colors.transparent;
      case AppContainerVariant.gradient:
        return AppColors.borderAlt;
    }
  }

  List<BoxShadow>? _getDefaultShadows(AppContainerVariant variant) {
    if (variant == AppContainerVariant.surface || variant == AppContainerVariant.gradient) {
      return const [
        BoxShadow(
          color: Color(0x08000000),
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
      ];
    }
    return null;
  }
}

