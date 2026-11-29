import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/story.dart';
import '../../../domain/usecases/get_katha_universe_usecase.dart';
import 'katha_universe_event.dart';
import 'katha_universe_state.dart';

class KathaUniverseBloc extends Bloc<KathaUniverseEvent, KathaUniverseState> {
  final GetKathaUniverseUseCase getKathaUniverseUseCase;

  KathaUniverseBloc({required this.getKathaUniverseUseCase})
      : super(const KathaUniverseInitial()) {
    on<LoadKathaUniverseEvent>(_onLoadUniverse);
    on<LoadMoreKathaStoriesEvent>(_onLoadMoreStories);
  }

  Future<void> _onLoadUniverse(
    LoadKathaUniverseEvent event,
    Emitter<KathaUniverseState> emit,
  ) async {
    emit(const KathaUniverseLoading());
    final result = await getKathaUniverseUseCase(event.universeId);
    result.when(
      success: (details) => emit(KathaUniverseLoaded(details)),
      failure: (failure) => emit(KathaUniverseError(failure.message)),
    );
  }

  Future<void> _onLoadMoreStories(
    LoadMoreKathaStoriesEvent event,
    Emitter<KathaUniverseState> emit,
  ) async {
    final currentState = state;
    if (currentState is! KathaUniverseLoaded) return;
    if (currentState.isLoadingMore || !currentState.details.hasMore) return;

    emit(currentState.copyWith(isLoadingMore: true));

    final nextPage = currentState.details.currentPage + 1;
    final result = await getKathaUniverseUseCase.loadMoreStories(
      event.universeId,
      page: nextPage,
    );

    result.when(
      success: (newStories) {
        if (newStories.isEmpty) {
          emit(KathaUniverseLoaded(
            currentState.details.copyWith(hasMore: false),
            isLoadingMore: false,
          ));
          return;
        }

        final existingIds = currentState.details.stories.map((s) => s.id).toSet();
        final uniqueNewStories = newStories.where((s) => !existingIds.contains(s.id)).toList();

        if (uniqueNewStories.isEmpty) {
          emit(KathaUniverseLoaded(
            currentState.details.copyWith(hasMore: false),
            isLoadingMore: false,
          ));
          return;
        }

        final updatedStories = List<KathaStory>.from(currentState.details.stories)
          ..addAll(uniqueNewStories);

        final totalCount = currentState.details.universe.storiesCount;
        final reachedUniverseCount = totalCount > 0 && updatedStories.length >= totalCount;
        final hasMore = !reachedUniverseCount && newStories.length >= GetKathaUniverseUseCase.pageSize;

        emit(KathaUniverseLoaded(
          currentState.details.copyWith(
            stories: updatedStories,
            currentPage: nextPage,
            hasMore: hasMore,
          ),
          isLoadingMore: false,
        ));
      },
      failure: (_) {
        emit(currentState.copyWith(isLoadingMore: false));
      },
    );
  }
}
