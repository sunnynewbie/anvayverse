import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';

/// Reusable, production-grade Checkbox component following SOLID principles:
/// - Single Responsibility (SRP): Manages devotional rounded checkbox representation, animations, and touch targets.
/// - Open/Closed (OCP): Usable standalone or as a labeled tile with title, subtitle, and custom colors without modifying core logic.
/// - Liskov Substitution (LSP): Fully interchangeable with Flutter selection components.
/// - Interface Segregation (ISP): Decoupled, intuitive property contract.
/// - Dependency Inversion (DIP): Depends strictly on `ValueChanged<bool>?` callback abstraction.
class AppCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? title;
  final String? subtitle;
  final String? semanticLabel;
  final String? semanticHint;
  final bool enabled;

  const AppCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.title,
    this.subtitle,
    this.semanticLabel,
    this.semanticHint,
    this.enabled = true,
  });

  /// Factory for a standalone checkbox
  factory AppCheckbox.standalone({
    Key? key,
    required bool value,
    required ValueChanged<bool>? onChanged,
    String? semanticLabel,
    String? semanticHint,
    bool enabled = true,
  }) {
    return AppCheckbox(
      key: key,
      value: value,
      onChanged: onChanged,
      semanticLabel: semanticLabel,
      semanticHint: semanticHint,
      enabled: enabled,
    );
  }

  /// Factory for a labeled checkbox tile with title and optional subtitle
  factory AppCheckbox.tile({
    Key? key,
    required bool value,
    required ValueChanged<bool>? onChanged,
    required String title,
    String? subtitle,
    String? semanticLabel,
    String? semanticHint,
    bool enabled = true,
  }) {
    return AppCheckbox(
      key: key,
      value: value,
      onChanged: onChanged,
      title: title,
      subtitle: subtitle,
      semanticLabel: semanticLabel,
      semanticHint: semanticHint,
      enabled: enabled,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isInteractive = enabled && onChanged != null;

    final Widget checkboxBox = ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: value
                ? (isInteractive ? AppColors.saffron : AppColors.borderAlt)
                : Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: value
                  ? (isInteractive ? AppColors.saffron : AppColors.borderAlt)
                  : (isInteractive ? AppColors.border : AppColors.border.withValues(alpha: 0.5)),
              width: 1.5,
            ),
          ),
          child: value
              ? const Icon(
                  Icons.check,
                  size: 14,
                  color: Colors.white,
                )
              : null,
        ),
      ),
    );

    if (title == null) {
      return Semantics(
        checked: value,
        enabled: isInteractive,
        label: semanticLabel ?? 'Checkbox',
        hint: semanticHint,
        child: GestureDetector(
          onTap: isInteractive ? () => onChanged!(!value) : null,
          behavior: HitTestBehavior.opaque,
          child: checkboxBox,
        ),
      );
    }

    return Semantics(
      checked: value,
      enabled: isInteractive,
      label: semanticLabel ?? '$title, ${subtitle ?? ""}',
      hint: semanticHint ?? 'Double tap to select',
      child: InkWell(
        onTap: isInteractive ? () => onChanged!(!value) : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              checkboxBox,
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title!,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isInteractive ? AppColors.textPrimary : AppColors.textMuted,
                        fontFamilyFallback: AppTypography.fontFallbacks,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textMuted,
                          fontFamilyFallback: AppTypography.fontFallbacks,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

