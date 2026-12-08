import 'package:material_ui/material_ui.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_typography.dart';
import '../../../../../core/localization/app_localizations.dart';
import '../../../../../shared/widgets/paper/paper.dart';

/// Close, the story title over the scene progress, share and reading settings.
class KathaReaderTopBar extends StatelessWidget {
  const KathaReaderTopBar({
    super.key,
    required this.theme,
    required this.title,
    required this.index,
    required this.total,
    required this.onClose,
    required this.onShare,
    required this.onSettings,
  });

  final ReaderTheme theme;
  final String title;
  final int index;
  final int total;
  final VoidCallback onClose;
  final VoidCallback onShare;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    Widget button(Widget icon, String label, VoidCallback onPressed) =>
        CircleIconButton(
          icon: icon,
          semanticLabel: label,
          onPressed: onPressed,
          background: theme.surface,
          foreground: theme.text,
          borderColor: theme.line,
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      child: Row(
        spacing: 10,
        children: [
          button(
            const PaperIcon(PaperIcons.close, size: 18),
            l10n.story('closeStory'),
            onClose,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 5,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(
                    13,
                    weight: FontWeight.w700,
                    color: theme.text,
                    height: 1.3,
                  ),
                ),
                SceneProgressBar(
                  total: total,
                  done: index + 1,
                  todoColor: theme.line,
                  semanticLabel: l10n.story(
                    'sceneProgress',
                    {'n': index + 1, 'total': total},
                  ),
                ),
              ],
            ),
          ),
          button(
            const PaperIcon(PaperIcons.share, size: 18),
            l10n.story('shareScene'),
            onShare,
          ),
          button(
            Text('Aa', style: AppTypography.display(17, color: theme.text)),
            l10n.story('readingSettings'),
            onSettings,
          ),
        ],
      ),
    );
  }
}

/// Save, story language, previous and next.
class KathaReaderBottomBar extends StatelessWidget {
  const KathaReaderBottomBar({
    super.key,
    required this.theme,
    required this.saved,
    required this.languageCode,
    required this.isLast,
    required this.onToggleSave,
    required this.onChangeLanguage,
    required this.onPrevious,
    required this.onNext,
  });

  final ReaderTheme theme;
  final bool saved;
  final String languageCode;
  final bool isLast;
  final VoidCallback onToggleSave;
  final ValueChanged<String> onChangeLanguage;

  /// Null on the first scene.
  final VoidCallback? onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        spacing: 8,
        children: [
          CircleIconButton(
            icon: PaperIcon(PaperIcons.saved, size: 18, filled: saved),
            semanticLabel: l10n.story(saved ? 'unsaveScene' : 'saveScene'),
            background: saved ? AppColors.saffronTint : theme.surface,
            foreground: saved ? AppColors.saffronText : theme.text,
            borderColor: saved ? AppColors.saffron : theme.line,
            onPressed: onToggleSave,
          ),
          LanguageSegment(languageCode: languageCode, onChanged: onChangeLanguage),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: 8,
              children: [
                CircleIconButton(
                  icon: const PaperIcon(PaperIcons.chevronLeft, size: 18),
                  semanticLabel: l10n.story('previousScene'),
                  background: theme.surface,
                  foreground: onPrevious == null ? theme.line : theme.text,
                  borderColor: theme.line,
                  onPressed: onPrevious,
                ),
                Flexible(
                  child: PrimaryPillButton(
                    label: l10n.story(isLast ? 'finish' : 'next'),
                    height: 44,
                    horizontalPadding: 14,
                    trailingIcon: isLast
                        ? null
                        : const PaperIcon(
                            PaperIcons.chevronRight,
                            size: 16,
                            color: Colors.white,
                          ),
                    onPressed: onNext,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
