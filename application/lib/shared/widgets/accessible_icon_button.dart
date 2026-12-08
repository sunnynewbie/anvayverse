import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';

/// Accessibility-compliant button enforcing minimum 48x48 dp touch target
/// and TalkBack/VoiceOver semantics.
class AccessibleIconButton extends StatelessWidget {
  final Widget icon;
  final String semanticLabel;
  final String? semanticHint;
  final VoidCallback onTap;
  final double size;
  final Color? backgroundColor;
  final Color? borderColor;

  const AccessibleIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    this.semanticHint,
    required this.onTap,
    this.size = 36,
    this.backgroundColor = Colors.white,
    this.borderColor = AppColors.border,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      hint: semanticHint,
      button: true,
      container: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(size),
          child: Container(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            alignment: Alignment.center,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: backgroundColor,
                shape: BoxShape.circle,
                border: borderColor != null
                    ? Border.all(color: borderColor!)
                    : null,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: icon,
            ),
          ),
        ),
      ),
    );
  }
}

