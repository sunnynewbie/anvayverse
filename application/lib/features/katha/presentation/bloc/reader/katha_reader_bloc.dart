import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/bookmark.dart';
import '../../../domain/entities/reading_position.dart';
import '../../../domain/usecases/get_katha_feed_usecase.dart';
import '../../../domain/usecases/get_katha_story_usecase.dart';
import '../../../domain/usecases/katha_bookmark_usecase.dart';
import '../../../domain/usecases/katha_reading_position_usecase.dart';
import 'katha_reader_event.dart';
import 'katha_reader_state.dart';

class KathaReaderBloc extends Bloc<KathaReaderEvent, KathaReaderState> {
  final GetKathaStoryUseCase getKathaStoryUseCase;
  final GetKathaFeedUseCase getKathaFeedUseCase;
  final KathaReadingPositionUseCase readingPositionUseCase;
  final KathaBookmarkUseCase bookmarkUseCase;

  KathaReaderBloc({
    required this.getKathaStoryUseCase,
    required this.getKathaFeedUseCase,
    required this.readingPositionUseCase,
    required this.bookmarkUseCase,
  }) : super(const KathaReaderInitial()) {
    on<StartStoryReaderEvent>(_onStartReader);
    on<ChangeReaderLanguageEvent>(_onChangeLanguage);
    on<StepReaderFontSizeEvent>(_onStepFontSize);
    on<UpdateVisibleSegmentEvent>(_onUpdateVisibleSegment);
    on<BookmarkCurrentSegmentEvent>(_onBookmarkCurrentSegment);
  }

  Future<void> _onStartReader(
    StartStoryReaderEvent event,
    Emitter<KathaReaderState> emit,
  ) async {
    emit(const KathaReaderLoading());

    final storyResult = await getKathaStoryUseCase(event.storyId);
    if (storyResult.isFailure) {
      emit(KathaReaderError(storyResult.failureOrNull!.message));
      return;
    }

    final feedResult = await getKathaFeedUseCase(
      event.storyId,
      languageCode: event.languageCode,
    );
    if (feedResult.isFailure) {
      emit(KathaReaderError(feedResult.failureOrNull!.message));
      return;
    }

    final story = storyResult.dataOrNull!;
    final segments = feedResult.dataOrNull!;

    // Check existing bookmarks for this story's segments
    final bookmarksResult = await bookmarkUseCase.getBookmarks();
    final bookmarkedIds = <String>{};
    if (bookmarksResult.isSuccess) {
      for (final b in bookmarksResult.dataOrNull!) {
        if (b.storyId == story.id && b.segmentId != null) {
          bookmarkedIds.add(b.segmentId!);
        }
      }
    }

    emit(KathaReaderLoaded(
      story: story,
      segments: segments,
      activeLanguage: event.languageCode,
      bookmarkedSegmentIds: bookmarkedIds,
    ));

    // Save initial reading position
    if (segments.isNotEmpty) {
      await readingPositionUseCase.savePosition(
        KathaReadingPosition(
          storyId: story.id,
          storyTitle: story.getTitle(event.languageCode),
          universeId: story.universeId,
          universeTitle: 'Ramayana',
          languageCode: event.languageCode,
          segmentId: segments.first.id,
          segmentIndex: 0,
          totalSegments: segments.length,
          updatedAt: DateTime.now(),
        ),
      );
    }
  }

  void _onChangeLanguage(
    ChangeReaderLanguageEvent event,
    Emitter<KathaReaderState> emit,
  ) {
    if (state is! KathaReaderLoaded) return;
    final current = state as KathaReaderLoaded;
    emit(current.copyWith(activeLanguage: event.languageCode));
  }

  void _onStepFontSize(
    StepReaderFontSizeEvent event,
    Emitter<KathaReaderState> emit,
  ) {
    if (state is! KathaReaderLoaded) return;
    final current = state as KathaReaderLoaded;
    final newSize = (current.fontSize + event.delta).clamp(14.0, 30.0);
    emit(current.copyWith(fontSize: newSize));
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
        universeTitle: 'Universe',
        languageCode: current.activeLanguage,
        segmentId: seg.id,
        segmentIndex: event.segmentIndex,
        totalSegments: current.segments.length,
        updatedAt: DateTime.now(),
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
      await bookmarkUseCase.addBookmark(
        KathaBookmark(
          id: 'bm-seg-${event.segmentId}',
          type: KathaBookmarkType.segment,
          storyId: current.story.id,
          storyTitle: current.story.getTitle(current.activeLanguage),
          universeId: current.story.universeId,
          segmentId: seg.id,
          segmentTitle: seg.getTitle(current.activeLanguage),
          createdAt: DateTime.now(),
        ),
      );
    }

    emit(current.copyWith(bookmarkedSegmentIds: updatedBookmarks));
  }
}
