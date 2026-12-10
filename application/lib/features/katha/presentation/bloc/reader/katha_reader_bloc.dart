import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/utils/result.dart';
import '../../../data/repositories/reader_prefs_repository.dart';
import '../../../domain/entities/bookmark.dart';
import '../../../domain/entities/reader_prefs.dart';
import '../../../domain/entities/reading_position.dart';
import '../../../domain/entities/segment.dart';
import '../../../domain/entities/story.dart';
import '../../../domain/entities/universe.dart';
import '../../../domain/usecases/get_katha_feed_usecase.dart';
import '../../../domain/usecases/get_katha_story_usecase.dart';
import '../../../domain/usecases/get_katha_universe_usecase.dart';
import '../../../domain/usecases/katha_bookmark_usecase.dart';
import '../../../domain/usecases/katha_reading_position_usecase.dart';
import 'katha_reader_event.dart';
import 'katha_reader_state.dart';

class KathaReaderBloc extends Bloc<KathaReaderEvent, KathaReaderState> {
  final GetKathaStoryUseCase getKathaStoryUseCase;
  final GetKathaFeedUseCase getKathaFeedUseCase;
  final GetKathaUniverseUseCase getKathaUniverseUseCase;
  final KathaReadingPositionUseCase readingPositionUseCase;
  final KathaBookmarkUseCase bookmarkUseCase;
  final KathaReaderPrefsRepository prefsRepository;

  KathaReaderBloc({
    required this.getKathaStoryUseCase,
    required this.getKathaFeedUseCase,
    required this.getKathaUniverseUseCase,
    required this.readingPositionUseCase,
    required this.bookmarkUseCase,
    KathaReaderPrefsRepository? prefsRepository,
  })  : prefsRepository = prefsRepository ?? KathaReaderPrefsRepository(),
        super(const KathaReaderInitial()) {
    on<StartStoryReaderEvent>(_onStartReader);
    on<ChangeReaderLanguageEvent>(_onChangeLanguage);
    on<StepReaderFontSizeEvent>(_onStepFontSize);
    on<UpdateReaderPrefsEvent>(_onUpdatePrefs);
    on<UpdateVisibleSegmentEvent>(_onUpdateVisibleSegment);
    on<CompleteStoryReaderEvent>(_onCompleteStory);
    on<BookmarkCurrentSegmentEvent>(_onBookmarkCurrentSegment);
  }

  Future<void> _onStartReader(
    StartStoryReaderEvent event,
    Emitter<KathaReaderState> emit,
  ) async {
    emit(const KathaReaderLoading());

    final rawLang = event.languageCode.toLowerCase();
    final effectiveLang = (rawLang == 'gu' || rawLang == 'hi' || rawLang == 'en')
        ? rawLang
        : (rawLang == 'sa' || rawLang == 'mr' ? 'hi' : 'gu');

    // Fetch story metadata (if not already provided), segments, and bookmarks in parallel
    final storyFuture = event.initialStory != null
        ? Future<Result<KathaStory>>.value(Success(event.initialStory!))
        : getKathaStoryUseCase(event.storyId);
    final feedFuture = getKathaFeedUseCase(
      event.storyId,
      languageCode: effectiveLang,
    );
    final bookmarksFuture = bookmarkUseCase.getBookmarks();
    final positionsFuture = readingPositionUseCase.getReadingPositions();
    final prefsFuture = prefsRepository.load();

    final results = await Future.wait(
      [storyFuture, feedFuture, bookmarksFuture, positionsFuture],
    );
    final storyResult = results[0] as Result<KathaStory>;
    final feedResult = results[1] as Result<List<KathaSegment>>;
    final bookmarksResult = results[2] as Result<List<KathaBookmark>>;
    final positionsResult = results[3] as Result<List<KathaReadingPosition>>;

    if (storyResult.isFailure) {
      emit(KathaReaderError(storyResult.failureOrNull!.message));
      return;
    }

    if (feedResult.isFailure) {
      emit(KathaReaderError(feedResult.failureOrNull!.message));
      return;
    }

    final prefs = await prefsFuture;
    final story = storyResult.dataOrNull!;
    final segments = feedResult.dataOrNull!;

    final bookmarkedIds = <String>{};
    if (bookmarksResult.isSuccess) {
      for (final b in bookmarksResult.dataOrNull!) {
        if (b.storyId == story.id && b.segmentId != null) {
          bookmarkedIds.add(b.segmentId!);
        }
      }
    }

    final asked = segments.indexWhere((s) => s.id == event.segmentId);
    final initialIndex = asked >= 0
        ? asked
        : _resumeIndex(positionsResult.dataOrNull ?? const [], story.id, segments);

    emit(KathaReaderLoaded(
      story: story,
      segments: segments,
      activeLanguage: effectiveLang,
      prefs: prefs,
      currentSegmentIndex: initialIndex,
      bookmarkedSegmentIds: bookmarkedIds,
    ));

    // Resolve universe details to obtain localized universeTitle and next story
    KathaUniverse? universe;
    final universeResult = await getKathaUniverseUseCase(
      story.universeId,
      page: 1,
      limit: 50,
    );

    KathaStory? nextStory;
    String? universeTitle;

    if (universeResult.isSuccess) {
      final details = universeResult.dataOrNull!;
      universe = details.universe;
      universeTitle = universe.getTitle(effectiveLang);

      final sortedStories = List<KathaStory>.from(details.stories)
        ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
      final currentIndex = sortedStories.indexWhere((s) => s.id == story.id);
      nextStory = (currentIndex >= 0 && currentIndex + 1 < sortedStories.length)
          ? sortedStories[currentIndex + 1]
          : null;

      if (!emit.isDone && state is KathaReaderLoaded && (state as KathaReaderLoaded).story.id == story.id) {
        final current = state as KathaReaderLoaded;
        emit(current.copyWith(
          universe: universe,
          universeTitle: universeTitle,
          nextStory: nextStory,
          clearNextStory: nextStory == null,
        ));
      }
    }

    // Record the story as recently read at the scene the reader is on now, which
    // is the resumed one unless they have already swiped.
    final latest = state;
    final index = latest is KathaReaderLoaded && latest.story.id == story.id
        ? latest.currentSegmentIndex
        : initialIndex;
    if (segments.isNotEmpty) {
      await readingPositionUseCase.savePosition(
        KathaReadingPosition(
          storyId: story.id,
          storyTitle: story.getTitle(effectiveLang),
          universeId: story.universeId,
          universeTitle: universeTitle ?? universe?.getTitle(effectiveLang) ?? story.universeId,
          languageCode: effectiveLang,
          segmentId: segments[index].id,
          segmentIndex: index,
          totalSegments: segments.length,
          updatedAt: DateTime.now(),
        ),
      );
    }
  }

  /// The saved scene for [storyId], matched by id first so that added or
  /// removed scenes don't shift the reader.
  int _resumeIndex(
    List<KathaReadingPosition> positions,
    String storyId,
    List<KathaSegment> segments,
  ) {
    final saved = positions.where((p) => p.storyId == storyId).firstOrNull;
    if (saved == null || segments.isEmpty) return 0;
    final byId = segments.indexWhere((s) => s.id == saved.segmentId);
    return byId >= 0 ? byId : saved.segmentIndex.clamp(0, segments.length - 1);
  }

  Future<void> _onChangeLanguage(
    ChangeReaderLanguageEvent event,
    Emitter<KathaReaderState> emit,
  ) async {
    if (state is! KathaReaderLoaded) return;
    final current = state as KathaReaderLoaded;
    final newLang = event.languageCode.toLowerCase();
    if (current.activeLanguage == newLang) return;

    final newUniverseTitle = current.universe?.getTitle(newLang) ?? current.universeTitle;

    // Check if in-memory segments already have non-empty blocks for newLang
    final hasInMemoryBlocks = current.segments.isNotEmpty &&
        current.segments.every((s) => s.localizedBlocks.containsKey(newLang) && s.localizedBlocks[newLang]!.isNotEmpty);

    emit(current.copyWith(
      activeLanguage: newLang,
      universeTitle: newUniverseTitle,
      clearUnavailableLanguage: true,
    ));

    // Only fetch remote feed if in-memory blocks are missing for this language
    if (!hasInMemoryBlocks) {
      final feedResult = await getKathaFeedUseCase(
        current.story.id,
        languageCode: newLang,
      );
      if (emit.isDone || state is! KathaReaderLoaded) return;
      final latest = state as KathaReaderLoaded;
      if (latest.story.id != current.story.id || latest.activeLanguage != newLang) return;
      final served = feedResult.dataOrNull;
      final hasText = served != null &&
          served.isNotEmpty &&
          served.every((s) => s.localizedBlocks[newLang]?.isNotEmpty ?? false);
      // The story is told in this language, yet its text did not come: there is
      // no connection, and none of it was saved. (A cached copy of another
      // language comes back as a success, so the text itself is checked.)
      final told = current.story.availableLanguages;
      if (!hasText && (told.isEmpty || told.contains(newLang))) {
        // Stay with the language being read rather than show another one's text.
        emit(latest.copyWith(
          activeLanguage: current.activeLanguage,
          universeTitle: current.universeTitle,
          unavailableLanguage: newLang,
        ));
        return;
      }
      if (served != null) emit(latest.copyWith(segments: served));
    }

    // Update reading position with new language and localized titles
    final latest = state;
    if (latest is KathaReaderLoaded &&
        latest.segments.isNotEmpty &&
        latest.currentSegmentIndex < latest.segments.length) {
      final seg = latest.segments[latest.currentSegmentIndex];
      await readingPositionUseCase.savePosition(
        KathaReadingPosition(
          storyId: latest.story.id,
          storyTitle: latest.story.getTitle(newLang),
          universeId: latest.story.universeId,
          universeTitle: newUniverseTitle ?? latest.story.universeId,
          languageCode: newLang,
          segmentId: seg.id,
          segmentIndex: latest.currentSegmentIndex,
          totalSegments: latest.segments.length,
          updatedAt: DateTime.now(),
        ),
      );
    }
  }

  Future<void> _onStepFontSize(
    StepReaderFontSizeEvent event,
    Emitter<KathaReaderState> emit,
  ) async {
    if (state is! KathaReaderLoaded) return;
    final current = state as KathaReaderLoaded;
    await _applyPrefs(
      current.prefs.copyWith(fontSize: current.fontSize + event.delta),
      emit,
    );
  }

  Future<void> _onUpdatePrefs(
    UpdateReaderPrefsEvent event,
    Emitter<KathaReaderState> emit,
  ) =>
      _applyPrefs(event.prefs, emit);

  Future<void> _applyPrefs(
    KathaReaderPrefs prefs,
    Emitter<KathaReaderState> emit,
  ) async {
    if (state is! KathaReaderLoaded) return;
    emit((state as KathaReaderLoaded).copyWith(prefs: prefs));
    await prefsRepository.save(prefs);
  }

  Future<void> _onUpdateVisibleSegment(
    UpdateVisibleSegmentEvent event,
    Emitter<KathaReaderState> emit,
  ) async {
    if (state is! KathaReaderLoaded) return;
    final current = state as KathaReaderLoaded;
    if (event.segmentIndex < 0 || event.segmentIndex >= current.segments.length) return;

    emit(current.copyWith(currentSegmentIndex: event.segmentIndex));

    final seg = current.segments[event.segmentIndex];
    await readingPositionUseCase.savePosition(
      KathaReadingPosition(
        storyId: current.story.id,
        storyTitle: current.story.getTitle(current.activeLanguage),
        universeId: current.story.universeId,
        universeTitle: current.universe?.getTitle(current.activeLanguage) ?? current.universeTitle ?? current.story.universeId,
        languageCode: current.activeLanguage,
        segmentId: seg.id,
        segmentIndex: event.segmentIndex,
        totalSegments: current.segments.length,
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> _onCompleteStory(
    CompleteStoryReaderEvent event,
    Emitter<KathaReaderState> emit,
  ) async {
    if (state is! KathaReaderLoaded) return;
    final current = state as KathaReaderLoaded;
    if (current.segments.isEmpty) return;
    final index = current.currentSegmentIndex.clamp(0, current.segments.length - 1);
    await readingPositionUseCase.savePosition(
      KathaReadingPosition(
        storyId: current.story.id,
        storyTitle: current.story.getTitle(current.activeLanguage),
        universeId: current.story.universeId,
        universeTitle: current.universe?.getTitle(current.activeLanguage) ??
            current.universeTitle ??
            current.story.universeId,
        languageCode: current.activeLanguage,
        segmentId: current.segments[index].id,
        segmentIndex: index,
        totalSegments: current.segments.length,
        updatedAt: DateTime.now(),
        completed: true,
      ),
    );
  }

  Future<void> _onBookmarkCurrentSegment(
    BookmarkCurrentSegmentEvent event,
    Emitter<KathaReaderState> emit,
  ) async {
    if (state is! KathaReaderLoaded) return;
    final current = state as KathaReaderLoaded;
    final updatedBookmarks = Set<String>.from(current.bookmarkedSegmentIds);

    if (updatedBookmarks.contains(event.segmentId)) {
      updatedBookmarks.remove(event.segmentId);
      await bookmarkUseCase.removeBookmark('bm-seg-${event.segmentId}');
    } else {
      updatedBookmarks.add(event.segmentId);
      final seg = current.segments.firstWhere((s) => s.id == event.segmentId);
      final segTitle = seg.getTitle(current.activeLanguage) ?? current.story.getTitle(current.activeLanguage);
      await bookmarkUseCase.addBookmark(
        KathaBookmark(
          id: 'bm-seg-${event.segmentId}',
          type: KathaBookmarkType.segment,
          storyId: current.story.id,
          storyTitle: current.story.getTitle(current.activeLanguage),
          universeId: current.story.universeId,
          segmentId: seg.id,
          segmentTitle: segTitle,
          createdAt: DateTime.now(),
        ),
      );
    }

    emit(current.copyWith(bookmarkedSegmentIds: updatedBookmarks));
  }
}
