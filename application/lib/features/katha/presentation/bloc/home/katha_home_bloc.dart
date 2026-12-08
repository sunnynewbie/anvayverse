import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/universe.dart';
import '../../../domain/usecases/get_katha_home_usecase.dart';
import 'katha_home_event.dart';
import 'katha_home_state.dart';

class KathaHomeBloc extends Bloc<KathaHomeEvent, KathaHomeState> {
  final GetKathaHomeUseCase getKathaHomeUseCase;

  KathaHomeBloc({required this.getKathaHomeUseCase}) : super(const KathaHomeInitial()) {
    on<LoadKathaHomeEvent>(_onLoadHome);
    on<LoadMoreKathaUniversesEvent>(_onLoadMoreUniverses);
    on<SelectKathaWorldEvent>(_onSelectWorld);
  }

  Future<void> _onSelectWorld(
    SelectKathaWorldEvent event,
    Emitter<KathaHomeState> emit,
  ) async {
    final current = state;
    if (current is! KathaHomeLoaded) return;
    // Light the chip at once; its stories follow.
    emit(current.copyWith(
      data: current.data.copyWith(selectedUniverseId: event.universeId),
    ));
    final stories = await getKathaHomeUseCase.storiesOf(event.universeId);
    final latest = state;
    if (latest is! KathaHomeLoaded ||
        latest.data.selectedUniverseId != event.universeId) {
      return;
    }
    emit(latest.copyWith(data: latest.data.copyWith(worldStories: stories)));
  }

  Future<void> _onLoadHome(
    LoadKathaHomeEvent event,
    Emitter<KathaHomeState> emit,
  ) async {
    final current = state;
    final loaded = current is KathaHomeLoaded ? current : null;
    if (!event.silent || loaded == null) emit(const KathaHomeLoading());
    final result = await getKathaHomeUseCase(
      page: 1,
      universeId: loaded?.data.selectedUniverseId,
    );
    result.when(
      success: (data) => emit(KathaHomeLoaded(data)),
      failure: (failure) => emit(KathaHomeError(failure.message)),
    );
  }

  Future<void> _onLoadMoreUniverses(
    LoadMoreKathaUniversesEvent event,
    Emitter<KathaHomeState> emit,
  ) async {
    final currentState = state;
    if (currentState is! KathaHomeLoaded) return;
    if (currentState.isLoadingMore || !currentState.data.hasMore) return;

    emit(currentState.copyWith(isLoadingMore: true));

    final nextPage = currentState.data.currentPage + 1;
    final result = await getKathaHomeUseCase.loadMoreUniverses(page: nextPage);

    result.when(
      success: (newUniverses) {
        if (newUniverses.isEmpty) {
          emit(KathaHomeLoaded(
            currentState.data.copyWith(hasMore: false),
            isLoadingMore: false,
          ));
          return;
        }

        final existingIds = currentState.data.universes.map((u) => u.id).toSet();
        final uniqueNewUniverses = newUniverses.where((u) => !existingIds.contains(u.id)).toList();

        if (uniqueNewUniverses.isEmpty) {
          emit(KathaHomeLoaded(
            currentState.data.copyWith(hasMore: false),
            isLoadingMore: false,
          ));
          return;
        }

        final updatedUniverses = List<KathaUniverse>.from(currentState.data.universes)
          ..addAll(uniqueNewUniverses);
        final hasMore = newUniverses.length >= GetKathaHomeUseCase.pageSize;

        emit(KathaHomeLoaded(
          currentState.data.copyWith(
            universes: updatedUniverses,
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
