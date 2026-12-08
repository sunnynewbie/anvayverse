import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_typography.dart';
import '../../../../../core/localization/app_localizations.dart';
import '../../../../../shared/widgets/paper/paper.dart';
import '../../../../reader/presentation/services/sacred_share_service.dart';
import '../../../domain/entities/story.dart';
import '../katha_progressive_image.dart';

/// What follows the last scene: the lesson, and where to go next.
class KathaStoryComplete extends StatefulWidget {
  const KathaStoryComplete({
    super.key,
    required this.story,
    required this.languageCode,
    required this.world,
    required this.sceneCount,
    required this.moral,
    required this.nativeMoral,
    required this.lessonSaved,
    required this.nextStory,
    required this.onClose,
    required this.onReadAgain,
    required this.onToggleSaveLesson,
    required this.onStartNext,
    required this.onBackToWorld,
    required this.onSources,
  });

  final KathaStory story;
  final String languageCode;
  final String world;
  final int sceneCount;

  /// The lesson in the reading language. No lesson card without one.
  final String? moral;

  /// The same lesson in another script, shown smaller underneath.
  final String? nativeMoral;
  final bool lessonSaved;
  final KathaStory? nextStory;
  final VoidCallback onClose;
  final VoidCallback onReadAgain;
  final VoidCallback onToggleSaveLesson;
  final VoidCallback onStartNext;
  final VoidCallback onBackToWorld;
  final VoidCallback onSources;

  @override
  State<KathaStoryComplete> createState() => _KathaStoryCompleteState();
}

class _KathaStoryCompleteState extends State<KathaStoryComplete> {
  static const _languageNames = {'gu': 'ગુજરાતી', 'hi': 'हिन्दी', 'en': 'English'};

  /// Marks the part of the lesson card that is shared as a picture.
  final _cardKey = GlobalKey();

  Future<void> _shareLesson() async {
    const service = SacredShareService();
    final title = widget.story.getTitle(widget.languageCode);
    final failed = AppLocalizations.of(context).story('shareFailed');
    final messenger = ScaffoldMessenger.of(context);

    final bytes = await service.capturePng(_cardKey);
    final file = bytes == null
        ? null
        : await service.writeTempPng(bytes, prefix: 'anvay_lesson');
    if (file == null) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
      return;
    }
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        text: '${widget.moral}\n— $title · ANVAY',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final story = widget.story;
    final link = AppTypography.body(
      14,
      weight: FontWeight.w700,
      color: AppColors.saffronText,
    );

    Widget textLink(String label, VoidCallback onTap, TextStyle style) => TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            minimumSize: const Size(44, 44),
            padding: EdgeInsets.zero,
            foregroundColor: style.color,
            textStyle: style,
          ),
          child: Text(label),
        );

    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    CircleIconButton(
                      icon: const PaperIcon(PaperIcons.close, size: 18),
                      semanticLabel: l10n.story('closeStory'),
                      onPressed: widget.onClose,
                    ),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 6,
                        children: [
                          const PaperIcon(
                            PaperIcons.checkCircle,
                            size: 18,
                            color: AppColors.forest,
                          ),
                          Flexible(
                            child: Text(
                              l10n.story('storyComplete'),
                              style: AppTypography.body(
                                13,
                                weight: FontWeight.w700,
                                color: AppColors.forest,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    textLink(l10n.story('readAgain'), widget.onReadAgain, link),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 2,
                  children: [
                    Text(
                      story.getTitle(widget.languageCode),
                      style: AppTypography.display(30),
                    ),
                    Text(
                      l10n.story('completeMeta', {
                        'world': widget.world,
                        'n': widget.sceneCount,
                        'language': _languageNames[widget.languageCode] ??
                            widget.languageCode,
                      }),
                      style: AppTypography.meta(),
                    ),
                  ],
                ),
                if (widget.moral != null) _lessonCard(l10n),
                if (widget.nextStory != null) _upNext(l10n, widget.nextStory!),
                const Spacer(),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 12,
                  children: [
                    textLink(
                      l10n.story('backTo', {'world': widget.world}),
                      widget.onBackToWorld,
                      link,
                    ),
                    textLink(
                      l10n.story('sourcesNote'),
                      widget.onSources,
                      link.copyWith(
                        color: AppColors.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _lessonCard(AppLocalizations l10n) {
    final eyebrow = l10n.story('lesson');
    return Material(
      color: AppColors.forest,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RepaintBoundary(
            key: _cardKey,
            child: ColoredBox(
              color: AppColors.forest,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: eyebrow,
                        children: [
                          if (l10n.locale.languageCode != 'gu')
                            const TextSpan(
                              text: ' · બોધ',
                              style: TextStyle(letterSpacing: 0),
                            ),
                        ],
                      ),
                      style: AppTypography.eyebrow(
                        color: AppColors.forestOnDark,
                        languageCode: l10n.locale.languageCode,
                      ),
                    ),
                    Text(
                      widget.moral!,
                      style: AppTypography.display(
                        // Some lessons run to a paragraph.
                        widget.moral!.length > 160 ? 19 : 24,
                        weight: FontWeight.w600,
                        color: AppColors.paper,
                        height: 1.3,
                      ),
                    ),
                    if (widget.nativeMoral != null)
                      Text(
                        widget.nativeMoral!,
                        style: AppTypography.body(16, color: AppColors.forestTint),
                      ),
                    Text(
                      '${widget.story.getTitle(widget.languageCode)} · ANVAY',
                      style: AppTypography.meta(color: AppColors.forestOnDark),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Row(
              spacing: 10,
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _shareLesson,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.paper,
                      foregroundColor: AppColors.forest,
                      minimumSize: const Size(48, 44),
                      textStyle: AppTypography.body(
                        14,
                        weight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        const PaperIcon(
                          PaperIcons.share,
                          size: 16,
                          color: AppColors.forest,
                        ),
                        Flexible(child: Text(l10n.story('shareLesson'))),
                      ],
                    ),
                  ),
                ),
                CircleIconButton(
                  icon: PaperIcon(
                    PaperIcons.saved,
                    size: 18,
                    filled: widget.lessonSaved,
                  ),
                  semanticLabel: l10n.story(
                    widget.lessonSaved ? 'unsaveLesson' : 'saveLesson',
                  ),
                  background: Colors.transparent,
                  foreground: AppColors.paper,
                  borderColor: AppColors.forestOnDark,
                  onPressed: widget.onToggleSaveLesson,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _upNext(AppLocalizations l10n, KathaStory next) {
    final title = next.getTitle(widget.languageCode);
    final meta = [
      if (next.totalSegments > 0) l10n.story('scenes', {'n': next.totalSegments}),
      if (next.readingMinutes != null)
        l10n.story('minutes', {'n': next.readingMinutes!}),
    ].join(' · ');

    return PaperCard(
      radius: 22,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            l10n.story('upNext', {'world': widget.world.toUpperCase()}),
            style: AppTypography.eyebrow(
              color: AppColors.muted,
              languageCode: l10n.locale.languageCode,
            ),
          ),
          Row(
            spacing: 12,
            children: [
              SizedBox(
                width: 120,
                height: 68,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: KathaProgressiveImage(
                    assetUrl: next.coverAssetUrl,
                    images: next.images,
                    version: next.contentVersion,
                    altText: title,
                    aspectRatio: null,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.display(18, height: 1.2)),
                    if (meta.isNotEmpty) Text(meta, style: AppTypography.meta()),
                  ],
                ),
              ),
            ],
          ),
          PrimaryPillButton(
            label: l10n.story('startNext'),
            trailingIcon: const PaperIcon(
              PaperIcons.arrowRight,
              size: 16,
              color: Colors.white,
            ),
            onPressed: widget.onStartNext,
          ),
        ],
      ),
    );
  }
}
