import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';

/// Reusable, production-grade Switch component following SOLID principles:
/// - Single Responsibility (SRP): Handles devotional boolean toggling, animation, touch target sizing, and semantics.
/// - Open/Closed (OCP): Works standalone or as a labeled tile with title, subtitle, and icon without internal modifications.
/// - Liskov Substitution (LSP): Seamless drop-in for boolean settings and toggles.
/// - Interface Segregation (ISP): Clear, minimal property definitions.
/// - Dependency Inversion (DIP): Depends strictly on `ValueChanged<bool>?` callback abstraction.
class AppSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? title;
  final String? subtitle;
  final Widget? leading;
  final String? semanticLabel;
  final String? semanticHint;
  final bool enabled;

  const AppSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.title,
    this.subtitle,
    this.leading,
    this.semanticLabel,
    this.semanticHint,
    this.enabled = true,
  });

  /// Factory for a standalone toggle switch
  factory AppSwitch.standalone({
    Key? key,
    required bool value,
    required ValueChanged<bool>? onChanged,
    String? semanticLabel,
    String? semanticHint,
    bool enabled = true,
  }) {
    return AppSwitch(
      key: key,
      value: value,
      onChanged: onChanged,
      semanticLabel: semanticLabel,
      semanticHint: semanticHint,
      enabled: enabled,
    );
  }

  /// Factory for a structured tile with leading icon, title, subtitle, and switch
  factory AppSwitch.tile({
    Key? key,
    required bool value,
    required ValueChanged<bool>? onChanged,
    required String title,
    String? subtitle,
    Widget? leading,
    String? semanticLabel,
    String? semanticHint,
    bool enabled = true,
  }) {
    return AppSwitch(
      key: key,
      value: value,
      onChanged: onChanged,
      title: title,
      subtitle: subtitle,
      leading: leading,
      semanticLabel: semanticLabel,
      semanticHint: semanticHint,
      enabled: enabled,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isInteractive = enabled && onChanged != null;

    final Widget switchWidget = ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      child: Center(
        child: Switch.adaptive(
          value: value,
          onChanged: isInteractive ? onChanged : null,
          activeThumbColor: AppColors.saffron,
          activeTrackColor: AppColors.saffron.withValues(alpha: 0.3),
          inactiveThumbColor: AppColors.borderAlt,
          inactiveTrackColor: AppColors.border,
        ),
      ),
    );

    if (title == null) {
      return Semantics(
        toggled: value,
        enabled: isInteractive,
        label: semanticLabel ?? 'Switch',
        hint: semanticHint,
        child: switchWidget,
      );
    }

    return Semantics(
      toggled: value,
      enabled: isInteractive,
      label: semanticLabel ?? '$title, ${subtitle ?? ""}',
      hint: semanticHint ?? 'Double tap to toggle',
      child: InkWell(
        onTap: isInteractive ? () => onChanged!(!value) : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: 12),
              ],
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
              const SizedBox(width: 8),
              switchWidget,
            ],
          ),
        ),
      ),
    );
  }
}
