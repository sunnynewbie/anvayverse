import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/paper/paper.dart';
import '../../domain/entities/bookmark.dart';
import '../../domain/entities/reading_position.dart';
import '../../domain/entities/scene_helpers.dart';
import '../../domain/entities/segment.dart';
import '../../domain/entities/story.dart';
import '../../domain/entities/universe.dart';
import '../../domain/repositories/katha_repository.dart';
import '../bloc/bookmark/katha_bookmark_bloc.dart';
import '../bloc/bookmark/katha_bookmark_event.dart';
import '../bloc/bookmark/katha_bookmark_state.dart';
import '../widgets/katha_story_row.dart';

/// "Saved today", "Saved yesterday" and so on.
String savedWhen(AppLocalizations l10n, DateTime saved, DateTime now) {
  DateTime day(DateTime d) => DateTime.utc(d.year, d.month, d.day);
  final days = day(now).difference(day(saved)).inDays;
  if (days <= 0) return l10n.story('savedToday');
  if (days == 1) return l10n.story('savedYesterday');
  if (days < 7) return l10n.story('savedDaysAgo', {'n': days});
  if (days < 14) return l10n.story('savedLastWeek');
  return l10n.story('savedEarlier', {'date': '${saved.day}/${saved.month}/${saved.year}'});
}

enum _Tab { scenes, stories, lessons }

typedef _Details = ({KathaStory? story, List<KathaSegment> segments});

class KathaBookmarksPage extends StatefulWidget {
  final bool showAppBar;
  final KathaRepository? repository;
  final DateTime Function() now;

  const KathaBookmarksPage({
    super.key,
    this.showAppBar = true,
    this.repository,
    this.now = DateTime.now,
  });

  @override
  State<KathaBookmarksPage> createState() => _KathaBookmarksPageState();
}

class _KathaBookmarksPageState extends State<KathaBookmarksPage> {
  late final KathaRepository _repository = widget.repository ?? sl<KathaRepository>();
  final Map<(String, String, bool), Future<_Details>> _details = {};
  Map<String, KathaReadingPosition> _positions = const {};
  List<KathaUniverse> _universes = const [];
  _Tab _tab = _Tab.scenes;

  @override
  void initState() {
    super.initState();
    context.read<KathaBookmarkBloc>().add(const LoadKathaBookmarksEvent());
    _loadPositions();
    _repository.getUniverses().then((result) {
      if (mounted) setState(() => _universes = result.dataOrNull ?? const []);
    });
  }

  Future<void> _loadPositions() async {
    final saved = (await _repository.getReadingPositions()).dataOrNull ?? [];
    if (mounted) setState(() => _positions = {for (final p in saved) p.storyId: p});
  }

  /// The story, with its scenes when a picture of one is wanted.
  Future<_Details> _load(String storyId, String language, {required bool scenes}) {
    return _details.putIfAbsent((storyId, language, scenes), () async {
      final story = (await _repository.getStory(storyId)).dataOrNull;
      final feed = scenes
          ? (await _repository.getStoryFeed(storyId, languageCode: language)).dataOrNull
          : null;
      return (story: story, segments: feed ?? const <KathaSegment>[]);
    });
  }

  Future<void> _open(String location) async {
    await context.push(location);
    if (mounted) await _loadPositions();
  }

  void _remove(KathaBookmark bookmark) =>
      context.read<KathaBookmarkBloc>().add(RemoveKathaBookmarkEvent(bookmark.id));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = context.watch<LocaleBloc>().state.locale.languageCode;

    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<KathaBookmarkBloc, KathaBookmarkState>(
          // Reloading keeps the list on screen.
          buildWhen: (_, state) => state is! KathaBookmarkLoading,
          builder: (context, state) {
            if (state is! KathaBookmarkLoaded) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.saffron),
              );
            }
            final items = switch (_tab) {
              _Tab.scenes => state.segmentBookmarks,
              _Tab.stories => state.storyBookmarks,
              _Tab.lessons => state.lessonBookmarks,
            };

            return ListView(
              padding: EdgeInsets.fromLTRB(20, 18, 20, widget.showAppBar ? 24 : 96),
              children: [
                Row(
                  spacing: 8,
                  children: [
                    if (widget.showAppBar)
                      CircleIconButton(
                        icon: const PaperIcon(PaperIcons.chevronLeft, size: 18),
                        semanticLabel: l10n.story('goBack'),
                        onPressed: () => context.canPop()
                            ? context.pop()
                            : context.go(AppRoutes.katha),
                      ),
                    Text(
                      l10n.story('savedTitle'),
                      style: AppTypography.display(28, height: 1.15),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SegmentedPills<_Tab>(
                  values: _Tab.values,
                  selected: _tab,
                  expand: true,
                  labelOf: (tab) => switch (tab) {
                    _Tab.scenes =>
                      l10n.story('tabScenes', {'n': state.segmentBookmarks.length}),
                    _Tab.stories =>
                      l10n.story('tabStories', {'n': state.storyBookmarks.length}),
                    _Tab.lessons =>
                      l10n.story('tabLessons', {'n': state.lessonBookmarks.length}),
                  },
                  onChanged: (tab) => setState(() => _tab = tab),
                ),
                const SizedBox(height: 14),
                if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      l10n.story('nothingSaved'),
                      textAlign: TextAlign.center,
                      style: AppTypography.body(15, color: AppColors.muted),
                    ),
                  ),
                for (final bookmark in items)
                  Padding(
                    key: ValueKey(bookmark.id),
                    padding: const EdgeInsets.only(bottom: 10),
                    child: switch (_tab) {
                      _Tab.scenes => _scene(l10n, bookmark, language),
                      _Tab.stories => _story(l10n, bookmark, language),
                      _Tab.lessons => _lesson(l10n, bookmark, language),
                    },
                  ),
                const SizedBox(height: 4),
                Text(
                  l10n.story('savedFooter'),
                  textAlign: TextAlign.center,
                  style: AppTypography.meta(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _removeButton(AppLocalizations l10n, KathaBookmark bookmark, [Color? color]) =>
      IconButton(
        tooltip: l10n.story('removeSaved'),
        onPressed: () => _remove(bookmark),
        icon: PaperIcon(
          PaperIcons.saved,
          size: 20,
          filled: true,
          color: color ?? AppColors.saffronText,
        ),
      );

  Widget _scene(AppLocalizations l10n, KathaBookmark bookmark, String language) {
    return FutureBuilder<_Details>(
      future: _load(bookmark.storyId, language, scenes: true),
      builder: (context, snapshot) {
        final story = snapshot.data?.story;
        final segment = snapshot.data?.segments
            .where((s) => s.id == bookmark.segmentId)
            .firstOrNull;
        final art = story == null ? null : sceneArt(story, segment, language);
        final segmentId = bookmark.segmentId;
        return KathaStoryRow(
          thumb: KathaThumb(
            width: 120,
            url: art?.url,
            images: art?.images,
            version: story?.contentVersion,
          ),
          eyebrow: (story?.getTitle(language) ?? bookmark.storyTitle).toUpperCase(),
          title: story != null && segment != null
              ? sceneTitle(story, segment, language)
              : bookmark.segmentTitle ?? bookmark.storyTitle,
          titleLines: 2,
          meta: savedWhen(l10n, bookmark.createdAt, widget.now()),
          trailing: _removeButton(l10n, bookmark),
          onTap: () => _open(
            '/katha/story/${bookmark.storyId}/read'
            '${segmentId == null ? '' : '?segment=${Uri.encodeQueryComponent(segmentId)}'}',
          ),
        );
      },
    );
  }

  Widget _story(AppLocalizations l10n, KathaBookmark bookmark, String language) {
    final position = _positions[bookmark.storyId];
    final world = _universes
        .where((u) => u.id == bookmark.universeId)
        .firstOrNull
        ?.getShortTitle(language);
    final progress = position == null
        ? l10n.story('notStarted')
        : position.isFinished
            ? l10n.story('badgeRead')
            : l10n.story('sceneOf', {
                'n': position.segmentIndex + 1,
                'total': position.totalSegments,
              });
    return FutureBuilder<_Details>(
      future: _load(bookmark.storyId, language, scenes: false),
      builder: (context, snapshot) {
        final story = snapshot.data?.story;
        return KathaStoryRow(
          thumb: KathaThumb(
            width: 120,
            url: story?.coverAssetUrl,
            images: story?.images,
            version: story?.contentVersion,
          ),
          title: story?.getTitle(language) ?? bookmark.storyTitle,
          titleLines: 2,
          meta: [?world, progress].join(' · '),
          trailing: _removeButton(l10n, bookmark),
          onTap: () => _open('/katha/story/${bookmark.storyId}'),
        );
      },
    );
  }

  /// The lesson keeps the words it was saved with.
  Widget _lesson(AppLocalizations l10n, KathaBookmark bookmark, String language) {
    final text = bookmark.snippet ?? bookmark.storyTitle;
    return Material(
      color: AppColors.forest,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open('/katha/story/${bookmark.storyId}'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  text,
                  style: AppTypography.display(
                    18,
                    weight: FontWeight.w600,
                    color: AppColors.paper,
                    height: 1.35,
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      bookmark.storyTitle.toUpperCase(),
                      style: AppTypography.eyebrow(
                        color: AppColors.forestOnDark,
                        languageCode: language,
                      ),
                    ),
                  ),
                  _removeButton(l10n, bookmark, AppColors.forestOnDark),
                  TextButton(
                    onPressed: () => SharePlus.instance.share(
                      ShareParams(text: '“$text”\n${bookmark.storyTitle}\n\n— ANVAY'),
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.paper,
                      foregroundColor: AppColors.forest,
                      shape: const StadiumBorder(),
                      textStyle: AppTypography.body(13, weight: FontWeight.w700),
                    ),
                    child: Text(
                      l10n.story('share'),
                      semanticsLabel: l10n.story('shareThisLesson'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
