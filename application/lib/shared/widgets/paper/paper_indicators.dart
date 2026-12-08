import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';

/// One 4 px segment per scene; the first [done] are filled.
class SceneProgressBar extends StatelessWidget {
  const SceneProgressBar({
    super.key,
    required this.total,
    required this.done,
    required this.semanticLabel,
    this.todoColor = AppColors.track,
  });

  final int total;
  final int done;
  final String semanticLabel;
  final Color todoColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: Row(
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: i < done ? AppColors.progress : todoColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

enum StoryStatus {
  unread(AppColors.chip, AppColors.inkSoft),
  read(AppColors.forestTint, AppColors.onForestTint),
  inProgress(AppColors.saffronTint, AppColors.onSaffronTint);

  const StoryStatus(this.background, this.foreground);

  final Color background;
  final Color foreground;
}

/// A small pill showing where the reader is with a story.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status, required this.label});

  final StoryStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: status.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: AppTypography.body(
          12,
          weight: FontWeight.w700,
          color: status.foreground,
          height: 1.3,
        ),
      ),
    );
  }
}

/// A 52×32 switch inside a 44 px tall touch target.
class PaperSwitch extends StatelessWidget {
  const PaperSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    void toggle() => onChanged(!value);
    return Semantics(
      label: semanticLabel,
      toggled: value,
      onTap: toggle,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: toggle,
        child: SizedBox(
          width: 52,
          height: 44,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 52,
              height: 32,
              padding: const EdgeInsets.all(3),
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              decoration: BoxDecoration(
                color: value ? AppColors.forest : AppColors.switchOff,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const SizedBox.square(
                dimension: 26,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
