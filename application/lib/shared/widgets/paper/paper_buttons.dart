import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';

/// A 44 px round icon button on a card background.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.background = AppColors.card,
    this.foreground = AppColors.ink,
    this.borderColor = AppColors.line,
  });

  final Widget icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final Color background;
  final Color foreground;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: semanticLabel,
      button: true,
      enabled: onPressed != null,
      onTap: onPressed,
      excludeSemantics: true,
      child: Material(
        color: background,
        shape: CircleBorder(side: BorderSide(color: borderColor)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox.square(
            dimension: 44,
            child: Center(
              child: IconTheme.merge(
                data: IconThemeData(color: foreground, size: 20),
                child: icon,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The saffron main action, 48–52 px tall.
class PrimaryPillButton extends StatelessWidget {
  const PrimaryPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.height = 48,
    this.horizontalPadding = 20,
  });

  final double horizontalPadding;
  final Widget? trailingIcon;
  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.saffron,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.chip,
        disabledForegroundColor: AppColors.muted,
        minimumSize: Size(48, height),
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        shape: const StadiumBorder(),
        textStyle: AppTypography.body(16, weight: FontWeight.w700, height: 1.2),
      ),
      child: _PillContent(label: label, icon: icon, trailingIcon: trailingIcon),
    );
  }
}

/// A secondary action with a 1.5 px forest or saffron border.
class OutlinePillButton extends StatelessWidget {
  const OutlinePillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = AppColors.forest,
    this.height = 48,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color, width: 1.5),
        minimumSize: Size(48, height),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: const StadiumBorder(),
        textStyle: AppTypography.body(16, weight: FontWeight.w700, height: 1.2),
      ),
      child: _PillContent(label: label, icon: icon),
    );
  }
}

class _PillContent extends StatelessWidget {
  const _PillContent({required this.label, this.icon, this.trailingIcon});

  final Widget? trailingIcon;

  final String label;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[icon!, const SizedBox(width: 8)],
        Flexible(child: Text(label, textAlign: TextAlign.center)),
        if (trailingIcon != null) ...[const SizedBox(width: 6), trailingIcon!],
      ],
    );
  }
}
