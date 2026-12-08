import 'package:material_ui/material_ui.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_typography.dart';
import '../../../../../core/localization/app_localizations.dart';
import '../../../../../shared/widgets/paper/paper.dart';
import '../../../domain/entities/content_block.dart';
import '../../../domain/entities/reader_prefs.dart';
import '../../../domain/entities/scene_helpers.dart';
import '../../../domain/entities/segment.dart';
import '../../../domain/entities/story.dart';
import '../katha_progressive_image.dart';

/// One scene: the artwork above its text, which scrolls on its own.
class KathaSceneView extends StatelessWidget {
  const KathaSceneView({
    super.key,
    required this.story,
    required this.segment,
    required this.index,
    required this.total,
    required this.languageCode,
    required this.prefs,
    this.lesson,
  });

  final KathaStory story;
  final KathaSegment segment;
  final int index;
  final int total;
  final String languageCode;
  final KathaReaderPrefs prefs;

  /// The story's moral, drawn as a lesson card when it is in this scene.
  final KathaContentBlock? lesson;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = prefs.theme;
    final art = sceneArt(story, segment, languageCode);
    final title = sceneTitle(story, segment, languageCode);

    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Full width and uncropped, unless the screen is too short for it.
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: constraints.maxHeight * 0.55),
              child: _SceneArt(
                url: art.url,
                images: art.images,
                alt: art.alt ?? title,
                version: story.contentVersion,
                borderColor: theme.line,
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 10,
                  children: [
                    Text(
                      l10n.story('sceneEyebrow', {'n': index + 1, 'total': total}),
                      style: AppTypography.eyebrow(
                        color: theme.success,
                        languageCode: l10n.locale.languageCode,
                      ),
                    ),
                    Text(title, style: AppTypography.display(24, color: theme.text)),
                    for (final block in segment.getBlocksForLanguage(languageCode))
                      if (block.type != ContentBlockType.illustration &&
                          (block.text?.isNotEmpty ?? false))
                        _block(l10n, block),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _block(AppLocalizations l10n, KathaContentBlock block) {
    final theme = prefs.theme;
    final text = block.text!;
    final body = AppTypography.body(
      prefs.fontSize,
      color: theme.text,
      height: prefs.lineHeight,
    );

    if (block == lesson || block.type == ContentBlockType.moral) {
      return _LessonInScene(
        eyebrow: l10n.story('lesson'),
        eyebrowLanguage: l10n.locale.languageCode,
        text: text,
        source: block.attribution,
        fontSize: prefs.fontSize,
      );
    }
    switch (block.type) {
      case ContentBlockType.heading:
        return Text(
          text,
          style: AppTypography.display(prefs.fontSize + 2, color: theme.text),
        );
      case ContentBlockType.verse:
        return Text(
          text,
          textAlign: TextAlign.center,
          style: body.copyWith(fontStyle: FontStyle.italic),
        );
      case ContentBlockType.dialogue:
      case ContentBlockType.quote:
        final isDialogue = block.type == ContentBlockType.dialogue;
        return PaperCard(
          color: theme.surface,
          borderColor: theme.line,
          radius: 16,
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 4,
            children: [
              if (isDialogue && block.speaker != null)
                Text(
                  block.speaker!,
                  style: AppTypography.body(
                    12,
                    weight: FontWeight.w700,
                    color: theme.accent,
                  ),
                ),
              Text('“$text”', style: body.copyWith(fontWeight: FontWeight.w600)),
              if (!isDialogue && block.attribution != null)
                Text(
                  '— ${block.attribution}',
                  style: AppTypography.meta(color: theme.muted),
                ),
            ],
          ),
        );
      case ContentBlockType.paragraph:
      case ContentBlockType.moral:
      case ContentBlockType.illustration:
        return Text(text, style: body);
    }
  }
}

class _LessonInScene extends StatelessWidget {
  const _LessonInScene({
    required this.eyebrow,
    required this.eyebrowLanguage,
    required this.text,
    required this.source,
    required this.fontSize,
  });

  final String eyebrow;
  final String eyebrowLanguage;
  final String text;
  final String? source;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.forest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Text(
            eyebrow,
            style: AppTypography.eyebrow(
              color: AppColors.forestOnDark,
              languageCode: eyebrowLanguage,
            ),
          ),
          Text(
            text,
            style: AppTypography.body(
              fontSize,
              weight: FontWeight.w600,
              color: AppColors.paper,
            ),
          ),
          if (source != null)
            Text(
              '— $source',
              style: AppTypography.meta(color: AppColors.forestOnDark),
            ),
        ],
      ),
    );
  }
}

class _SceneArt extends StatelessWidget {
  const _SceneArt({
    required this.url,
    required this.images,
    required this.alt,
    required this.version,
    required this.borderColor,
  });

  final String? url;
  final Map<String, dynamic>? images;
  final String alt;
  final int version;
  final Color borderColor;

  Widget _image({BoxFit fit = BoxFit.cover}) => KathaProgressiveImage(
        assetUrl: url,
        images: images,
        version: version,
        altText: alt,
        fit: fit,
      );

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.symmetric(horizontal: BorderSide(color: borderColor)),
      ),
      child: Center(
        heightFactor: 1,
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Semantics(
                container: true,
                image: true,
                label: alt,
                excludeSemantics: true,
                child: _image(),
              ),
              Positioned(
                right: 10,
                bottom: 10,
                child: CircleIconButton(
                  icon: const PaperIcon(PaperIcons.expand, size: 18),
                  semanticLabel: AppLocalizations.of(context).story('viewArt'),
                  background: const Color(0xC72A1E14),
                  foreground: AppColors.card,
                  borderColor: Colors.transparent,
                  onPressed: () => _openViewer(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openViewer(BuildContext context) {
    final closeLabel = AppLocalizations.of(context).story('closeArt');
    showDialog<void>(
      context: context,
      builder: (context) => Dialog.fullscreen(
        backgroundColor: AppColors.night,
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: CircleIconButton(
                    icon: const PaperIcon(PaperIcons.close, size: 18),
                    semanticLabel: closeLabel,
                    background: AppColors.nightCard,
                    foreground: AppColors.nightText,
                    borderColor: AppColors.nightLine,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
              Expanded(
                child: InteractiveViewer(
                  maxScale: 4,
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: _image(fit: BoxFit.contain),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  alt,
                  textAlign: TextAlign.center,
                  style: AppTypography.body(15, color: AppColors.nightText),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
