import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/bookmark.dart';
import '../../../domain/usecases/katha_bookmark_usecase.dart';
import 'katha_bookmark_event.dart';
import 'katha_bookmark_state.dart';

class KathaBookmarkBloc extends Bloc<KathaBookmarkEvent, KathaBookmarkState> {
  final KathaBookmarkUseCase bookmarkUseCase;

  KathaBookmarkBloc({required this.bookmarkUseCase})
      : super(const KathaBookmarkInitial()) {
    on<LoadKathaBookmarksEvent>(_onLoadBookmarks);
    on<AddKathaBookmarkEvent>(_onAddBookmark);
    on<RemoveKathaBookmarkEvent>(_onRemoveBookmark);
  }

  Future<void> _onLoadBookmarks(
    LoadKathaBookmarksEvent event,
    Emitter<KathaBookmarkState> emit,
  ) async {
    emit(const KathaBookmarkLoading());
    final result = await bookmarkUseCase.getBookmarks();
    result.when(
      success: (bookmarks) {
        final stories = bookmarks
            .where((b) => b.type == KathaBookmarkType.story)
            .toList();
        final segments = bookmarks
            .where((b) => b.type == KathaBookmarkType.segment)
            .toList();
        emit(KathaBookmarkLoaded(
          storyBookmarks: stories,
          segmentBookmarks: segments,
          lessonBookmarks: bookmarks
              .where((b) => b.type == KathaBookmarkType.lesson)
              .toList(),
        ));
      },
      failure: (failure) => emit(KathaBookmarkError(failure.message)),
    );
  }

  Future<void> _onAddBookmark(
    AddKathaBookmarkEvent event,
    Emitter<KathaBookmarkState> emit,
  ) async {
    await bookmarkUseCase.addBookmark(event.bookmark);
    add(const LoadKathaBookmarksEvent());
  }

  Future<void> _onRemoveBookmark(
    RemoveKathaBookmarkEvent event,
    Emitter<KathaBookmarkState> emit,
  ) async {
    await bookmarkUseCase.removeBookmark(event.bookmarkId);
    add(const LoadKathaBookmarksEvent());
  }
}
