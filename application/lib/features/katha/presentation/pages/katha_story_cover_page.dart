import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/paper/paper.dart';
import '../../domain/entities/bookmark.dart';
import '../../domain/entities/scene_helpers.dart';
import '../../domain/entities/segment.dart';
import '../../domain/entities/story.dart';
import '../../domain/repositories/katha_repository.dart';
import '../bloc/bookmark/katha_bookmark_bloc.dart';
import '../bloc/bookmark/katha_bookmark_event.dart';
import '../bloc/bookmark/katha_bookmark_state.dart';
import '../widgets/katha_progressive_image.dart';

class KathaStoryCoverPage extends StatefulWidget {
  final String storyId;
  final KathaStory? initialStory;
  final KathaRepository? repository;

  const KathaStoryCoverPage({
    super.key,
    required this.storyId,
    this.initialStory,
    this.repository,
  });

  @override
  State<KathaStoryCoverPage> createState() => _KathaStoryCoverPageState();
}

class _KathaStoryCoverPageState extends State<KathaStoryCoverPage> {
  late final KathaRepository _repository = widget.repository ?? sl<KathaRepository>();
  late KathaStory? _story = widget.initialStory;
  bool _failed = false;

  /// The language the scenes and world name below were fetched for.
  String? _language;
  List<KathaSegment> _segments = const [];
  String _worldName = '';

  @override
  void initState() {
    super.initState();
    context.read<KathaBookmarkBloc>().add(const LoadKathaBookmarksEvent());
    _loadStory();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = context.watch<LocaleBloc>().state.locale.languageCode;
    if (language != _language) {
      _language = language;
      _loadDetails(language);
    }
  }

  Future<void> _loadStory() async {
    setState(() => _failed = false);
    final story = (await _repository.getStory(widget.storyId)).dataOrNull;
    if (!mounted) return;
    setState(() {
      _story = story ?? _story;
      _failed = _story == null;
    });
    // The world is only known from the story when none was passed in.
    if (widget.initialStory == null && story != null) await _loadDetails(_language!);
  }

  Future<void> _loadDetails(String language) async {
    final segments =
        (await _repository.getStoryFeed(widget.storyId, languageCode: language)).dataOrNull;
    final universeId = _story?.universeId;
    final universe = universeId == null
        ? null
        : (await _repository.getUniverse(universeId)).dataOrNull;
    if (!mounted || language != _language) return;
    setState(() {
      _segments = segments ?? const [];
      _worldName = universe?.getShortTitle(language) ?? '';
    });
  }

  void _back() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.katha);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final story = _story;

    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: AppColors.paper,
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: SafeArea(
            bottom: false,
            child: story != null
                ? _content(l10n, story, _language!)
                : SafeArea(
                    child: Stack(
                      children: [
                        Positioned(top: 12, left: 12, child: _backButton(l10n)),
                        Center(
                          child: _failed
                              ? Column(
                                  mainAxisSize: MainAxisSize.min,
                                  spacing: 12,
                                  children: [
                                    Text(
                                      l10n.story('storyUnavailable'),
                                      style: AppTypography.body(15),
                                    ),
                                    PrimaryPillButton(
                                      label: l10n.kathaRetry,
                                      onPressed: _loadStory,
                                    ),
                                  ],
                                )
                              : const CircularProgressIndicator(color: AppColors.saffron),
                        ),
                      ],
                    ),
                  ),
          ),
        ),

        bottomNavigationBar: story == null ? null : _actions(l10n, story),
      ),
    );
  }

  Widget _backButton(AppLocalizations l10n) => CircleIconButton(
        icon: const PaperIcon(PaperIcons.chevronLeft, size: 18),
        semanticLabel: l10n.story('goBack'),
        onPressed: _back,
      );

  Widget _saveButton(AppLocalizations l10n, KathaStory story) {
    final state = context.watch<KathaBookmarkBloc>().state;
    final saved = state is KathaBookmarkLoaded
        ? state.storyBookmarks.where((b) => b.storyId == story.id).firstOrNull
        : null;
    return CircleIconButton(
      icon: PaperIcon(PaperIcons.saved, size: 20, filled: saved != null),
      semanticLabel: l10n.story(saved == null ? 'saveStory' : 'unsaveStory'),
      foreground: saved == null ? AppColors.ink : AppColors.saffronText,
      onPressed: () => context.read<KathaBookmarkBloc>().add(
            saved != null
                ? RemoveKathaBookmarkEvent(saved.id)
                : AddKathaBookmarkEvent(
                    KathaBookmark(
                      id: 'bm-story-${story.id}',
                      type: KathaBookmarkType.story,
                      storyId: story.id,
                      storyTitle: story.getTitle(_language!),
                      universeId: story.universeId,
                      createdAt: DateTime.now(),
                    ),
                  ),
          ),
    );
  }

  Widget _content(AppLocalizations l10n, KathaStory story, String language) {
    final title = story.getTitle(language);
    final otherTitles = {story.titleGu, story.titleHi, story.titleEn}
        .where((t) => t.isNotEmpty && t != title)
        // The interface language is already shown; offer the Indic names first.
        .take(2)
        .join(' · ');
    final intro = story.getIntroduction(language);

    return ListView(
      padding: const EdgeInsets.only(bottom: 12),
      children: [
        Stack(
          children: [
            KathaProgressiveImage(
              assetUrl: story.coverAssetUrl,
              images: story.images,
              version: story.contentVersion,
              altText: title,
            ),
            Positioned(top: 12, left: 12, child: _backButton(l10n)),
            Positioned(top: 12, right: 12, child: _saveButton(l10n, story)),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  if (_worldName.isNotEmpty)
                    Text(
                      l10n
                          .story('coverEyebrow', {'world': _worldName, 'n': story.displayOrder})
                          .toUpperCase(),
                      style: AppTypography.eyebrow(
                        color: AppColors.forest,
                        languageCode: language,
                      ),
                    ),
                  Text(title, style: AppTypography.display(28, height: 1.15)),
                  if (otherTitles.isNotEmpty)
                    Text(otherTitles, style: AppTypography.body(15, color: AppColors.muted)),
                ],
              ),
              _chips(l10n, story),
              if (intro.isNotEmpty)
                Text(
                  intro,
                  style: AppTypography.body(16, color: AppColors.inkSoft, height: 1.55),
                ),
              if (_segments.isNotEmpty) ..._sceneStrip(l10n, story, language),
              _sourcesCard(l10n, story),
            ],
          ),
        ),
      ],
    );
  }

  Widget _chips(AppLocalizations l10n, KathaStory story) {
    const marks = {'gu': 'ગુ', 'hi': 'हि', 'en': 'EN'};
    final languages = [
      for (final entry in marks.entries)
        if (story.availableLanguages.contains(entry.key)) entry.value,
    ].join(' · ');
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (story.totalSegments > 0)
          _chip(l10n.story('scenes', {'n': story.totalSegments})),
        if (story.readingMinutes != null)
          _chip(l10n.story('minutes', {'n': story.readingMinutes!})),
        if (languages.isNotEmpty) _chip(languages),
        if (story.hasNarration)
          _chip(
            l10n.story('narrated'),
            icon: PaperIcons.headphones,
            background: AppColors.forestTint,
            foreground: AppColors.onForestTint,
          ),
      ],
    );
  }

  Widget _chip(
    String label, {
    String? icon,
    Color background = AppColors.chip,
    Color foreground = AppColors.inkSoft,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          if (icon != null) PaperIcon(icon, size: 13, color: foreground),
          Text(
            label,
            style: AppTypography.body(
              13,
              weight: FontWeight.w700,
              color: foreground,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _sceneStrip(AppLocalizations l10n, KathaStory story, String language) {
    return [
      Text(l10n.story('inThisStory'), style: AppTypography.display(17)),
      LayoutBuilder(
        builder: (context, constraints) {
          final width = (constraints.maxWidth - 16) / 3;
          return Wrap(
            spacing: 8,
            runSpacing: 10,
            children: [
              for (final (i, segment) in _segments.indexed)
                SizedBox(
                  width: width,
                  child: _scene(story, segment, i, language),
                ),
            ],
          );
        },
      ),
    ];
  }

  Widget _scene(KathaStory story, KathaSegment segment, int index, String language) {
    final art = sceneArt(story, segment, language);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Container(
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.line),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: ExcludeSemantics(
              child: KathaProgressiveImage(
                assetUrl: art.url,
                images: art.images,
                version: story.contentVersion,
              ),
            ),
          ),
        ),
        Text(
          '${index + 1} · ${sceneTitle(story, segment, language)}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.body(
            12,
            weight: FontWeight.w600,
            color: AppColors.inkSoft,
            height: 1.3,
          ),
        ),
      ],
    );
  }

  Widget _sourcesCard(AppLocalizations l10n, KathaStory story) {
    return PaperCard(
      radius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: () => context.push('/katha/story/${story.id}/sources'),
      child: Row(
        spacing: 10,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.story('sourcesCardTitle'),
                  style: AppTypography.body(14, weight: FontWeight.w700),
                ),
                Text(l10n.story('sourcesCardSub'), style: AppTypography.meta()),
              ],
            ),
          ),
          const PaperIcon(PaperIcons.chevronRight, size: 18, color: AppColors.muted),
        ],
      ),
    );
  }

  Widget _actions(AppLocalizations l10n, KathaStory story) {
    final read = '/katha/story/${story.id}/read';
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: PrimaryPillButton(
                label: l10n.story('beginReading'),
                icon: const PaperIcon(PaperIcons.play, size: 16, filled: true),
                height: 52,
                onPressed: () => context.push(read),
              ),
            ),
            if (story.hasNarration)
              CircleIconButton(
                icon: const PaperIcon(PaperIcons.headphones, size: 22),
                semanticLabel: l10n.story('listenStory'),
                foreground: AppColors.forest,
                borderColor: AppColors.forest,
                onPressed: () => context.push('$read?listen=1'),
              ),
          ],
        ),
      ),
    );
  }
}
