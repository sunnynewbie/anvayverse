import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../library/domain/usecases/get_search_suggestions_usecase.dart';
import '../../../library/domain/usecases/get_works_usecase.dart';
import '../../../library/domain/usecases/search_works_usecase.dart';
import 'search_event.dart';
import 'search_state.dart';

export 'search_event.dart';
export 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final GetSearchSuggestionsUseCase getSearchSuggestionsUseCase;
  final SearchWorksUseCase searchWorksUseCase;
  final GetWorksUseCase getWorksUseCase;

  SearchBloc({
    required this.getSearchSuggestionsUseCase,
    required this.searchWorksUseCase,
    required this.getWorksUseCase,
  }) : super(const SearchState()) {
    on<InitSearchEvent>(_onInitSearch);
    on<LoadSearchSuggestionsEvent>(_onLoadSuggestions);
    on<SearchQueryChangedEvent>(_onSearchQueryChanged);
    on<ClearSearchEvent>(_onClearSearch);
  }

  Future<void> _onInitSearch(
    InitSearchEvent event,
    Emitter<SearchState> emit,
  ) async {
    emit(state.copyWith(
      status: SearchStatus.loading,
      isLoadingSuggestions: true,
    ));

    // Parallelize search init requests
    final results = await Future.wait([
      getWorksUseCase(language: event.languageCode),
      getSearchSuggestionsUseCase(language: event.languageCode),
    ]);
    final worksRes = results[0] as dynamic;
    final suggestionsRes = results[1] as dynamic;

    final allWorks = worksRes.dataOrNull ?? [];
    final suggestions = suggestionsRes.dataOrNull ?? [];

    emit(state.copyWith(
      status: SearchStatus.success,
      allWorks: allWorks,
      searchResults: state.query.isEmpty ? allWorks : state.searchResults,
      suggestions: suggestions,
      isLoadingSuggestions: false,
    ));
  }

  Future<void> _onLoadSuggestions(
    LoadSearchSuggestionsEvent event,
    Emitter<SearchState> emit,
  ) async {
    emit(state.copyWith(isLoadingSuggestions: true));
    final res = await getSearchSuggestionsUseCase(language: event.languageCode);
    final suggestions = res.dataOrNull ?? [];
    emit(state.copyWith(
      suggestions: suggestions,
      isLoadingSuggestions: false,
    ));
  }

  Future<void> _onSearchQueryChanged(
    SearchQueryChangedEvent event,
    Emitter<SearchState> emit,
  ) async {
    final q = event.query.trim();
    if (q.isEmpty) {
      emit(state.copyWith(
        query: '',
        searchResults: state.allWorks,
        status: SearchStatus.success,
      ));
      return;
    }

    emit(state.copyWith(status: SearchStatus.loading, query: event.query));
    final res = await searchWorksUseCase(event.query);
    res.when(
      success: (data) => emit(state.copyWith(
        status: SearchStatus.success,
        searchResults: data,
        query: event.query,
      )),
      failure: (f) => emit(state.copyWith(
        status: SearchStatus.failure,
        errorMessage: f.message,
        query: event.query,
      )),
    );
  }

  Future<void> _onClearSearch(
    ClearSearchEvent event,
    Emitter<SearchState> emit,
  ) async {
    emit(state.copyWith(
      query: '',
      searchResults: state.allWorks,
      status: SearchStatus.success,
    ));
  }
}
