import 'package:material_ui/material_ui.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_typography.dart';
import '../../../../../core/localization/app_localizations.dart';
import '../../../../../shared/widgets/paper/paper.dart';
import '../../../domain/entities/segment.dart';
import '../../../domain/entities/scene_helpers.dart';
import '../../../domain/entities/story.dart';
import '../katha_progressive_image.dart';

/// Betaal's question and Vikram's answer, in one language.
class BetaalRiddle {
  const BetaalRiddle({
    required this.question,
    required this.verdict,
    this.options = const [],
    this.answerIndex,
  });

  final String question;
  final String verdict;

  /// Empty when the story only offers to reveal the answer.
  final List<String> options;
  final int? answerIndex;

  /// Null when the story asks nothing. Falls back to English.
  static BetaalRiddle? of(KathaStory story, String languageCode) {
    final language = story.betaalRiddle[languageCode] != null &&
            story.vikramVerdict[languageCode] != null
        ? languageCode
        : 'en';
    final question = story.betaalRiddle[language];
    final verdict = story.vikramVerdict[language];
    if (question == null || verdict == null) return null;

    final options = story.betaalOptions?[language];
    final answer = (story.betaalOptions?['answerIndex'] as num?)?.toInt();
    final choices = options is List ? options.whereType<String>().toList() : <String>[];
    final usable = answer != null && answer >= 0 && answer < choices.length;
    return BetaalRiddle(
      question: question,
      verdict: verdict,
      options: usable ? choices : const [],
      answerIndex: usable ? answer : null,
    );
  }
}

class KathaBetaalRiddle extends StatefulWidget {
  const KathaBetaalRiddle({
    super.key,
    required this.story,
    required this.segment,
    required this.languageCode,
    required this.riddle,
    required this.onClose,
    required this.onContinue,
  });

  final KathaStory story;

  /// The scene whose artwork heads the page.
  final KathaSegment? segment;
  final String languageCode;
  final BetaalRiddle riddle;
  final VoidCallback onClose;
  final VoidCallback onContinue;

  @override
  State<KathaBetaalRiddle> createState() => _KathaBetaalRiddleState();
}

class _KathaBetaalRiddleState extends State<KathaBetaalRiddle> {
  static const _theme = ReaderTheme.night;

  bool _revealed = false;
  int? _picked;

  void _answer([int? option]) => setState(() {
        _picked = option;
        _revealed = true;
      });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = l10n.locale.languageCode;
    final story = widget.story;
    final title = story.getTitle(widget.languageCode);
    final art = sceneArt(story, widget.segment, widget.languageCode);
    final accent = AppTypography.eyebrow(color: _theme.accent, languageCode: language);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Row(
          spacing: 12,
          children: [
            CircleIconButton(
              icon: const PaperIcon(PaperIcons.close, size: 18),
              semanticLabel: l10n.story('closeStory'),
              background: Colors.transparent,
              foreground: _theme.text,
              borderColor: _theme.line,
              onPressed: widget.onClose,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.story('riddleEyebrow', {'n': story.displayOrder}),
                    style: accent,
                  ),
                  Text(
                    title,
                    style: AppTypography.body(
                      15,
                      weight: FontWeight.w700,
                      color: _theme.text,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _theme.line),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Semantics(
              container: true,
              image: true,
              label: art.alt ?? title,
              excludeSemantics: true,
              child: KathaProgressiveImage(
                assetUrl: art.url,
                images: art.images,
                version: story.contentVersion,
                altText: art.alt ?? title,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          spacing: 8,
          children: [
            PaperIcon(PaperIcons.question, size: 18, color: _theme.accent),
            Text(l10n.story('betaalAsks'), style: accent.copyWith(fontSize: 13)),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          widget.riddle.question,
          style: AppTypography.display(
            21,
            weight: FontWeight.w600,
            color: _theme.text,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 16),
        if (_revealed) _verdict(l10n) else ..._choices(l10n),
      ],
    );
  }

  List<Widget> _choices(AppLocalizations l10n) {
    final options = widget.riddle.options;
    if (options.isEmpty) {
      return [_optionButton(null, l10n.story('revealAnswer'), _answer)];
    }
    return [
      Text(
        l10n.story('yourAnswer'),
        style: AppTypography.body(13, weight: FontWeight.w700, color: _theme.muted),
      ),
      for (var i = 0; i < options.length; i++)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: _optionButton(
            String.fromCharCode('A'.codeUnitAt(0) + i),
            options[i],
            () => _answer(i),
          ),
        ),
    ];
  }

  Widget _optionButton(String? letter, String label, VoidCallback onTap) {
    return Material(
      color: _theme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: _theme.line, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Semantics(
          button: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                spacing: 12,
                children: [
                  if (letter != null)
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: _theme.accent, width: 1.5),
                      ),
                      child: Text(
                        letter,
                        style: AppTypography.body(
                          13,
                          weight: FontWeight.w700,
                          color: _theme.accent,
                          height: 1.1,
                        ),
                      ),
                    ),
                  Expanded(
                    child: Text(
                      label,
                      textAlign: letter == null ? TextAlign.center : TextAlign.start,
                      style: AppTypography.body(
                        16,
                        weight: FontWeight.w600,
                        color: _theme.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _verdict(AppLocalizations l10n) {
    final riddle = widget.riddle;
    final picked = _picked;
    final agrees = picked == riddle.answerIndex;
    return Semantics(
      container: true,
      liveRegion: true,
      explicitChildNodes: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.paper,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Text(
                  l10n.story('verdict'),
                  style: AppTypography.eyebrow(
                    languageCode: l10n.locale.languageCode,
                  ),
                ),
                if (picked != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: agrees ? AppColors.forest : AppColors.disagree,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      l10n.story(agrees ? 'sameAsVikram' : 'vikramDisagrees'),
                      style: AppTypography.body(
                        12,
                        weight: FontWeight.w700,
                        color: AppColors.card,
                      ),
                    ),
                  ),
              ],
            ),
            Text(riddle.verdict, style: AppTypography.display(19, height: 1.35)),
            if (picked != null)
              Text(
                l10n.story('youSaid', {'answer': riddle.options[picked]}),
                style: AppTypography.body(14, color: AppColors.muted),
              ),
            Row(
              spacing: 10,
              children: [
                OutlinePillButton(
                  label: l10n.story('tryAgain'),
                  height: 44,
                  color: AppColors.ink,
                  onPressed: () => setState(() {
                    _revealed = false;
                    _picked = null;
                  }),
                ),
                Expanded(
                  child: PrimaryPillButton(
                    label: l10n.story('continueTale'),
                    height: 44,
                    horizontalPadding: 12,
                    onPressed: widget.onContinue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
