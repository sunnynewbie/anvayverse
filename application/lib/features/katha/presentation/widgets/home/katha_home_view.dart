import 'package:material_ui/material_ui.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_typography.dart';
import '../../../../../core/localization/app_localizations.dart';
import '../../../../../shared/widgets/paper/paper.dart';
import '../../../domain/entities/scene_helpers.dart';
import '../../../domain/entities/story.dart';
import '../../../domain/usecases/get_katha_home_usecase.dart';
import '../katha_progressive_image.dart';

const _languageMarks = {'gu': 'ગુ', 'hi': 'हि', 'en': 'EN'};

/// "3 scenes · 4 min · ગુ हि EN", leaving out what is not known.
String storyMeta(AppLocalizations l10n, KathaStory story) {
  final languages = [
    for (final entry in _languageMarks.entries)
      if (story.availableLanguages.contains(entry.key)) entry.value,
  ];
  return [
    if (story.totalSegments > 0) l10n.story('scenes', {'n': story.totalSegments}),
    if (story.readingMinutes != null)
      l10n.story('minutes', {'n': story.readingMinutes!}),
    if (languages.isNotEmpty) languages.join(' '),
  ].join(' · ');
}

/// The shortest [count] stories, unknown lengths last.
List<KathaStory> shortStories(
  List<KathaStory> stories, {
  String? excluding,
  int count = 3,
}) {
  const unknown = 1 << 20;
  final sorted = stories.where((s) => s.id != excluding).toList()
    ..sort((a, b) {
      final byLength =
          (a.readingMinutes ?? unknown).compareTo(b.readingMinutes ?? unknown);
      return byLength != 0 ? byLength : a.displayOrder.compareTo(b.displayOrder);
    });
  return sorted.take(count).toList();
}

/// The body of the Story Home screen.
class KathaHomeView extends StatelessWidget {
  const KathaHomeView({
    super.key,
    required this.data,
    required this.languageCode,
    required this.onSearch,
    required this.onSaved,
    required this.onRead,
    required this.onListen,
    required this.onSelectWorld,
    required this.onSeeAll,
    this.onBack,
    this.bottomPadding = 16,
  });

  final KathaHomeData data;
  final String languageCode;
  final VoidCallback onSearch;
  final VoidCallback onSaved;
  final ValueChanged<String> onRead;
  final ValueChanged<String> onListen;
  final ValueChanged<String> onSelectWorld;
  final ValueChanged<String> onSeeAll;

  /// Shown when the screen was pushed rather than being the home tab.
  final VoidCallback? onBack;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final position = data.continueReading.firstOrNull;
    // With nothing to resume, offer the first of the chosen world instead.
    final featured = position == null ? data.worldStories.firstOrNull : null;
    final selected = data.selectedUniverseId;
    // Picking a world offers its first story, so the page is named for it. The
    // story being read stays "tonight's".
    final heading = featured == null
        ? l10n.story('tonight')
        : data.universes
                .where((u) => u.id == selected)
                .firstOrNull
                ?.getTitle(languageCode) ??
            l10n.story('tonight');
    final rows = shortStories(
      data.worldStories,
      excluding: position?.storyId ?? featured?.id,
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(bottom: bottomPadding),
      children: [
        _header(l10n, heading),
        if (position != null || featured != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: _featuredCard(l10n, featured),
          ),
        if (data.universes.isNotEmpty) _worlds(),
        if (rows.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.story('shortTonight'),
                        style: AppTypography.display(18),
                      ),
                    ),
                    TextButton(
                      onPressed: () => onSeeAll(selected!),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(44, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        foregroundColor: AppColors.saffronText,
                        textStyle: AppTypography.body(14, weight: FontWeight.w600),
                      ),
                      child: Text(l10n.story('seeAll')),
                    ),
                  ],
                ),
                for (final story in rows) _row(l10n, story),
              ],
            ),
          ),
      ],
    );
  }

  Widget _header(AppLocalizations l10n, String heading) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
      child: Row(
        spacing: 8,
        children: [
          if (onBack != null)
            CircleIconButton(
              icon: const PaperIcon(PaperIcons.chevronLeft, size: 18),
              semanticLabel: l10n.story('closeStory'),
              onPressed: onBack,
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  const TextSpan(
                    text: 'ANVAY',
                    children: [
                      // Spacing would split the Gujarati letters apart.
                      TextSpan(
                        text: ' · કથા વિશ્વ',
                        style: TextStyle(letterSpacing: 0),
                      ),
                    ],
                  ),
                  style: AppTypography.eyebrow(color: AppColors.muted)
                      .copyWith(letterSpacing: 2),
                ),
                Text(
                  heading,
                  style: AppTypography.display(28, height: 1.15),
                ),
              ],
            ),
          ),
          CircleIconButton(
            icon: const PaperIcon(PaperIcons.search),
            semanticLabel: l10n.story('searchStories'),
            onPressed: onSearch,
          ),
          CircleIconButton(
            icon: const PaperIcon(PaperIcons.saved),
            semanticLabel: l10n.story('savedScenes'),
            onPressed: onSaved,
          ),
        ],
      ),
    );
  }

  /// The story to resume, or [featured] to start.
  Widget _featuredCard(AppLocalizations l10n, KathaStory? featured) {
    final position = featured == null ? data.continueReading.first : null;
    final story = featured ?? data.continueStory;
    final storyId = story?.id ?? position!.storyId;
    final title = story?.getTitle(languageCode) ?? position!.storyTitle;
    // English readers also see the Gujarati title.
    final nativeTitle = languageCode == 'en' ? story?.titleGu : null;
    final universeId = story?.universeId ?? position!.universeId;
    final world = data.universes
            .where((u) => u.id == universeId)
            .firstOrNull
            ?.getTitle(languageCode) ??
        position?.universeTitle ??
        '';
    final art = story == null
        ? null
        : sceneArt(
            story,
            featured == null ? data.continueSegment : null,
            languageCode,
          );

    return PaperCard(
      radius: 22,
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                Semantics(
                  container: true,
                  image: true,
                  label: art?.alt ?? title,
                  excludeSemantics: true,
                  child: KathaProgressiveImage(
                    assetUrl: art?.url,
                    images: art?.images,
                    version: story?.contentVersion,
                    altText: title,
                  ),
                ),
                if (position != null)
                  Positioned(
                    left: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.ink,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        l10n.story('continueScene', {
                          'n': position.segmentIndex + 1,
                          'total': position.totalSegments,
                        }),
                        style: AppTypography.body(
                          12,
                          weight: FontWeight.w700,
                          color: AppColors.card,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      if (world.isNotEmpty)
                        Text(
                          world.toUpperCase(),
                          style: AppTypography.eyebrow(languageCode: languageCode),
                        ),
                      Text.rich(
                        TextSpan(
                          text: title,
                          children: [
                            if (nativeTitle != null && nativeTitle != title)
                              TextSpan(
                                text: ' · $nativeTitle',
                                style: AppTypography.body(
                                  16,
                                  weight: FontWeight.w600,
                                  color: AppColors.muted,
                                ),
                              ),
                          ],
                        ),
                        style: AppTypography.display(22, height: 1.2),
                      ),
                    ],
                  ),
                  if (position != null)
                    SceneProgressBar(
                      total: position.totalSegments,
                      done: position.segmentIndex + 1,
                      semanticLabel: l10n.story('sceneProgress', {
                        'n': position.segmentIndex + 1,
                        'total': position.totalSegments,
                      }),
                    ),
                  Row(
                    spacing: 10,
                    children: [
                      Expanded(
                        child: PrimaryPillButton(
                          label: l10n.story(
                            position == null ? 'startReading' : 'resumeReading',
                          ),
                          height: 46,
                          icon: const PaperIcon(
                            PaperIcons.play,
                            size: 16,
                            color: Colors.white,
                            filled: true,
                          ),
                          onPressed: () => onRead(storyId),
                        ),
                      ),
                      if (story?.hasNarration ?? false)
                        CircleIconButton(
                          icon: const PaperIcon(PaperIcons.headphones),
                          semanticLabel: l10n.story('listen'),
                          background: Colors.transparent,
                          foreground: AppColors.forest,
                          borderColor: AppColors.forest,
                          onPressed: () => onListen(storyId),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _worlds() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
      child: Row(
        spacing: 8,
        children: [
          for (final universe in data.universes)
            ChoiceChip(
              label: Text(universe.getShortTitle(languageCode)),
              selected: universe.id == data.selectedUniverseId,
              onSelected: (_) => onSelectWorld(universe.id),
              showCheckmark: false,
              materialTapTargetSize: MaterialTapTargetSize.padded,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              backgroundColor: AppColors.card,
              selectedColor: AppColors.forest,
              shape: const StadiumBorder(),
              side: BorderSide(
                color: universe.id == data.selectedUniverseId
                    ? AppColors.forest
                    : AppColors.line,
                width: 1.5,
              ),
              labelStyle: AppTypography.body(
                14,
                weight: FontWeight.w700,
                color: universe.id == data.selectedUniverseId
                    ? AppColors.card
                    : AppColors.ink,
                height: 1.2,
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(AppLocalizations l10n, KathaStory story) {
    final title = story.getTitle(languageCode);
    final meta = storyMeta(l10n, story);
    return PaperCard(
      radius: 16,
      padding: const EdgeInsets.all(8),
      onTap: () => onRead(story.id),
      child: Row(
        spacing: 12,
        children: [
          SizedBox(
            width: 88,
            height: 50,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: KathaProgressiveImage(
                assetUrl: story.coverAssetUrl,
                images: story.images,
                version: story.contentVersion,
                aspectRatio: null,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(15, weight: FontWeight.w700, height: 1.3),
                ),
                if (meta.isNotEmpty)
                  Text(
                    meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.meta(),
                  ),
              ],
            ),
          ),
          const PaperIcon(PaperIcons.chevronRight, size: 18, color: AppColors.muted),
        ],
      ),
    );
  }
}
