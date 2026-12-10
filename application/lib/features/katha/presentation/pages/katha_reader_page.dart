import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/bloc/locale_bloc.dart';
import '../../../../core/router/app_router.dart';
import '../../data/narration/narration_player.dart';
import '../../domain/entities/bookmark.dart';
import '../../domain/entities/scene_helpers.dart';
import '../../domain/entities/story.dart';
import '../../../reader/presentation/services/sacred_share_service.dart';
import '../bloc/bookmark/katha_bookmark_bloc.dart';
import '../bloc/bookmark/katha_bookmark_event.dart';
import '../bloc/bookmark/katha_bookmark_state.dart';
import '../bloc/narration/katha_narration_cubit.dart';
import '../bloc/reader/katha_reader_bloc.dart';
import '../bloc/reader/katha_reader_event.dart';
import '../bloc/reader/katha_reader_state.dart';
import '../widgets/katha_progressive_image.dart';
import '../widgets/reader/katha_betaal_riddle.dart';
import '../widgets/reader/katha_reader_chrome.dart';
import '../widgets/reader/katha_reading_settings_sheet.dart';
import '../widgets/reader/katha_scene_view.dart';
import '../widgets/reader/katha_story_complete.dart';

class KathaReaderPage extends StatefulWidget {
  final String storyId;

  /// The scene to open on.
  final String? segmentId;

  /// Start the narration as the story opens.
  final bool listen;

  /// Builds the audio player; tests pass their own.
  final NarrationPlayer Function() createPlayer;

  const KathaReaderPage({
    super.key,
    required this.storyId,
    this.listen = false,
    this.segmentId,
    this.createPlayer = JustAudioNarrationPlayer.new,
  });

  @override
  State<KathaReaderPage> createState() => _KathaReaderPageState();
}

class _KathaReaderPageState extends State<KathaReaderPage> {
  // Built once the story is loaded, so it can open on the saved scene.
  PageController? _pageController;
  late String _activeStoryId;

  /// Past the last scene.
  bool _finished = false;

  /// Past Betaal's riddle too, for the stories that have one.
  bool _riddleDone = false;

  late final KathaNarrationCubit _narration;
  late final StreamSubscription<void> _sceneFinished;
  bool _screenKeptOn = false;

  /// The story, scene and language whose audio is loaded.
  String? _narrationKey;

  /// Set when the voice turned the page, so it carries on reading.
  bool _turnedByVoice = false;

  String _resolveInitialLanguage(BuildContext context) {
    final rawLang = context.read<LocaleBloc>().state.storyLanguage;
    return (rawLang == 'gu' || rawLang == 'hi' || rawLang == 'en')
        ? rawLang
        : (rawLang == 'sa' || rawLang == 'mr' ? 'hi' : 'gu');
  }

  @override
  void initState() {
    super.initState();
    _activeStoryId = widget.storyId;
    _turnedByVoice = widget.listen;
    _narration = KathaNarrationCubit(player: widget.createPlayer());
    _sceneFinished = _narration.sceneFinished.listen((_) => _onNarrationFinished());
    final lang = _resolveInitialLanguage(context);
    context.read<KathaReaderBloc>().add(
          StartStoryReaderEvent(
            storyId: _activeStoryId,
            languageCode: lang,
            segmentId: widget.segmentId,
          ),
        );
  }

  @override
  void didUpdateWidget(KathaReaderPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.storyId != widget.storyId) {
      _activeStoryId = widget.storyId;
      _finished = false;
      _riddleDone = false;
      final lang = _resolveInitialLanguage(context);
      context.read<KathaReaderBloc>().add(
            StartStoryReaderEvent(storyId: _activeStoryId, languageCode: lang),
          );
    }
  }

  @override
  void dispose() {
    _sceneFinished.cancel();
    if (_screenKeptOn) const SacredShareService().setWakelock(false);
    _narration.close();
    _pageController?.dispose();
    super.dispose();
  }

  void _releasePageController() {
    final old = _pageController;
    if (old == null) return;
    _pageController = null;
    // The outgoing PageView still holds it until this frame ends.
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.katha);
    }
  }

  void _openNextStory(KathaStory nextStory, String languageCode) {
    setState(() {
      _activeStoryId = nextStory.id;
      _finished = false;
      _riddleDone = false;
      _narrationKey = null;
    });
    context.read<KathaReaderBloc>().add(
          StartStoryReaderEvent(
            storyId: nextStory.id,
            languageCode: languageCode,
            initialStory: nextStory,
          ),
        );
  }

  /// Loads the next scene's picture under the key the scene itself will ask for.
  void _precacheArt(({String? url, Map<String, dynamic>? images, String? alt}) art) {
    if (!mounted) return;
    final source = KathaProgressiveImage.cacheSource(assetUrl: art.url, images: art.images);
    if (source == null) return;
    precacheImage(CachedNetworkImageProvider(source.url, cacheKey: source.key), context);
  }

  void _goToScene(int index) {
    _pageController?.animateToPage(
      index,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  /// Leaves the scenes for what follows the last one.
  void _finish() {
    if (_finished) return;
    _narration.stop();
    context.read<KathaReaderBloc>().add(const CompleteStoryReaderEvent());
    context.read<KathaBookmarkBloc>().add(const LoadKathaBookmarksEvent());
    setState(() => _finished = true);
  }

  void _keepScreenOn(bool on) {
    if (on == _screenKeptOn) return;
    _screenKeptOn = on;
    const SacredShareService().setWakelock(on);
  }

  void _loadNarration(KathaReaderState state) {
    if (state is! KathaReaderLoaded ||
        state.story.id != _activeStoryId ||
        state.segments.isEmpty) {
      return;
    }
    _keepScreenOn(state.prefs.keepScreenOn);
    final index = state.currentSegmentIndex.clamp(0, state.segments.length - 1);
    final segment = state.segments[index];
    final key = '${state.story.id}/${segment.id}/${state.activeLanguage}';
    if (key == _narrationKey) return;
    _narrationKey = key;
    final autoPlay = state.prefs.autoPlayNarration || _turnedByVoice;
    _turnedByVoice = false;
    _narration.loadScene(segment, state.activeLanguage, autoPlay: autoPlay);
  }

  void _onNarrationFinished() {
    final state = context.read<KathaReaderBloc>().state;
    if (state is! KathaReaderLoaded || !state.prefs.autoAdvance || _finished) return;
    final index = state.currentSegmentIndex;
    if (index >= state.segments.length - 1) {
      _finish();
      return;
    }
    _turnedByVoice = true;
    _goToScene(index + 1);
  }

  void _onSceneChanged(KathaReaderLoaded state, int index) {
    context.read<KathaReaderBloc>().add(UpdateVisibleSegmentEvent(index));
    final next = index + 1 < state.segments.length ? state.segments[index + 1] : null;
    if (next != null) {
      _precacheArt(sceneArt(state.story, next, state.activeLanguage));
    }
  }

  void _shareScene(KathaReaderLoaded state, int index) {
    final story = state.story;
    final lang = state.activeLanguage;
    final segment = state.segments[index];
    final title = sceneTitle(story, segment, lang);
    final excerpt = shareExcerpt(segment.getBlocksForLanguage(lang));
    SharePlus.instance.share(
      ShareParams(
        text: [
          '$title · ${story.getTitle(lang)}',
          if (excerpt != null) '“$excerpt”',
          '— ANVAY',
        ].join('\n\n'),
      ),
    );
  }

  /// The lesson in the reading language, else the editors' English note.
  String? _moral(KathaReaderLoaded state, String languageCode) {
    // A riddle tale closes on a quote holding both the question and the answer;
    // the lesson is the answer.
    final riddle = BetaalRiddle.of(state.story, languageCode);
    if (riddle != null) return riddle.verdict;
    final block = lessonBlock(state.segments, languageCode);
    if (block?.text?.isNotEmpty ?? false) return block!.text;
    if (languageCode != 'en') return null;
    return state.story.fidelityNotes['moral_lesson'] as String?;
  }

  void _toggleLesson(KathaReaderLoaded state, String moral, bool saved) {
    final story = state.story;
    final id = 'bm-lesson-${story.id}';
    context.read<KathaBookmarkBloc>().add(
          saved
              ? RemoveKathaBookmarkEvent(id)
              : AddKathaBookmarkEvent(
                  KathaBookmark(
                    id: id,
                    type: KathaBookmarkType.lesson,
                    storyId: story.id,
                    storyTitle: story.getTitle(state.activeLanguage),
                    universeId: story.universeId,
                    snippet: moral,
                    createdAt: DateTime.now(),
                  ),
                ),
        );
  }

  Widget _buildComplete(BuildContext context, KathaReaderLoaded state) {
    final story = state.story;
    final language = state.activeLanguage;
    final nextStory = state.nextStory;
    final moral = _moral(state, language) ?? _moral(state, 'en');
    // English readers also see the lesson in Gujarati, unless the story's
    // Gujarati text is still the English one.
    final gujarati = language == 'en' ? _moral(state, 'gu') : null;
    final nativeMoral = gujarati == moral ? null : gujarati;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.paper,
        body: SafeArea(
          child: BlocBuilder<KathaBookmarkBloc, KathaBookmarkState>(
            builder: (context, bookmarks) {
              final saved = bookmarks is KathaBookmarkLoaded &&
                  bookmarks.lessonBookmarks.any((b) => b.storyId == story.id);
              return KathaStoryComplete(
                story: story,
                languageCode: language,
                // The Katha section stands in until the world has loaded.
                world: state.universe?.getTitle(language) ??
                    AppLocalizations.of(context).kathaTitle,
                sceneCount: state.segments.length,
                moral: moral,
                nativeMoral: nativeMoral,
                lessonSaved: saved,
                nextStory: nextStory,
                onClose: () => _handleBack(context),
                onReadAgain: () {
                  _releasePageController();
                  context.read<KathaReaderBloc>().add(const UpdateVisibleSegmentEvent(0));
                  setState(() {
                    _finished = false;
                    _riddleDone = false;
                  });
                },
                onToggleSaveLesson: () => _toggleLesson(state, moral!, saved),
                onStartNext: () => _openNextStory(nextStory!, language),
                onBackToWorld: () => context.go('/katha/universe/${story.universeId}'),
                onSources: () => context.push('/katha/story/${story.id}/sources'),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildRiddle(
    BuildContext context,
    KathaReaderLoaded state,
    BetaalRiddle riddle,
  ) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: SafeArea(
          child: KathaBetaalRiddle(
            key: ValueKey(state.story.id),
            story: state.story,
            segment: state.segments.lastOrNull,
            languageCode: state.activeLanguage,
            riddle: riddle,
            onClose: () => _handleBack(context),
            onContinue: () => setState(() => _riddleDone = true),
          ),
        ),
      ),
    );
  }

  Widget _buildLoaded(BuildContext context, KathaReaderLoaded state) {
    final story = state.story;
    final segments = state.segments;
    final theme = state.prefs.theme;

    if (_finished || segments.isEmpty) {
      final riddle = BetaalRiddle.of(story, state.activeLanguage);
      if (riddle != null && !_riddleDone) return _buildRiddle(context, state, riddle);
      return _buildComplete(context, state);
    }

    final index = state.currentSegmentIndex.clamp(0, segments.length - 1);
    final isLast = index == segments.length - 1;
    final pageController = _pageController ??= PageController(
      initialPage: index,
      keepPage: false,
    );
    final lesson = lessonBlock(segments, state.activeLanguage);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: theme == ReaderTheme.night
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: theme.background,
        body: SafeArea(
          child: Column(
            children: [
              KathaReaderTopBar(
                theme: theme,
                title: story.getTitle(state.activeLanguage),
                index: index,
                total: segments.length,
                onClose: () => _handleBack(context),
                onShare: () => _shareScene(state, index),
                onSettings: () =>
                    showReadingSettings(context, context.read<KathaReaderBloc>()),
              ),
              Expanded(
                // Swiping on past the last scene finishes the story.
                child: NotificationListener<OverscrollNotification>(
                  onNotification: (notification) {
                    if (notification.depth == 0 && notification.overscroll > 0 && isLast) {
                      _finish();
                    }
                    return false;
                  },
                  child: PageView.builder(
                    controller: pageController,
                    physics: const ClampingScrollPhysics(),
                    itemCount: segments.length,
                    onPageChanged: (i) => _onSceneChanged(state, i),
                    itemBuilder: (context, i) => KathaSceneView(
                      key: ValueKey(segments[i].id),
                      story: story,
                      segment: segments[i],
                      index: i,
                      total: segments.length,
                      languageCode: state.activeLanguage,
                      prefs: state.prefs,
                      lesson: lesson,
                    ),
                  ),
                ),
              ),
              BlocBuilder<KathaNarrationCubit, KathaNarrationState>(
                bloc: _narration,
                builder: (context, narration) => KathaNarrationBar(
                  theme: theme,
                  state: narration,
                  languageCode: state.activeLanguage,
                  onToggle: _narration.toggle,
                  onCycleSpeed: _narration.cycleSpeed,
                ),
              ),
              KathaReaderBottomBar(
                theme: theme,
                saved: state.bookmarkedSegmentIds.contains(segments[index].id),
                languageCode: state.activeLanguage,
                isLast: isLast,
                onToggleSave: () => context
                    .read<KathaReaderBloc>()
                    .add(BookmarkCurrentSegmentEvent(segments[index].id)),
                onChangeLanguage: (language) {
                  // The reader's language is the story language, apart from the app's.
                  context.read<LocaleBloc>().add(ChangeStoryLanguageEvent(language));
                  context.read<KathaReaderBloc>().add(ChangeReaderLanguageEvent(language));
                },
                onPrevious: index == 0 ? null : () => _goToScene(index - 1),
                onNext: isLast ? _finish : () => _goToScene(index + 1),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBack(context);
      },
      child: BlocConsumer<KathaReaderBloc, KathaReaderState>(
        listener: (context, state) {
          if (state is KathaReaderLoaded && state.unavailableLanguage != null) {
            // The switch could not be made: the story language goes back too.
            context.read<LocaleBloc>().add(ChangeStoryLanguageEvent(state.activeLanguage));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.story('languageOffline'))),
            );
          }
          _loadNarration(state);
        },
        builder: (context, state) {
          if (state is KathaReaderLoading ||
              state is KathaReaderInitial ||
              (state is KathaReaderLoaded && state.story.id != _activeStoryId)) {
            _releasePageController();
            return const Scaffold(
              backgroundColor: AppColors.paper,
              body: Center(child: CircularProgressIndicator(color: AppColors.saffron)),
            );
          }

          if (state is KathaReaderError) {
            return Scaffold(
              backgroundColor: AppColors.paper,
              appBar: AppBar(
                backgroundColor: AppColors.paper,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.saffron),
                  onPressed: () => _handleBack(context),
                ),
              ),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline_rounded, size: 48, color: AppColors.saffron),
                      const SizedBox(height: 12),
                      Text(
                        state.message,
                        style: AppTypography.body(16, weight: FontWeight.w700),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.saffron,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          final lang = _resolveInitialLanguage(context);
                          context.read<KathaReaderBloc>().add(
                                StartStoryReaderEvent(
                                  storyId: _activeStoryId,
                                  languageCode: lang,
                                  // The scene that was asked for, if one was.
                                  segmentId: widget.segmentId,
                                ),
                              );
                        },
                        child: Text(l10n.kathaRetry),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          // The labels follow the language of the story on the page, so that
          // "Next" and "Scene 2" do not come in another language than the text.
          if (state is KathaReaderLoaded) {
            return Localizations.override(
              context: context,
              locale: Locale(state.activeLanguage),
              child: Builder(builder: (context) => _buildLoaded(context, state)),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
