import 'package:equatable/equatable.dart';
import '../../../library/domain/entities/work_entity.dart';

enum SearchStatus { initial, loading, success, failure }

class SearchState extends Equatable {
  final SearchStatus status;
  final String query;
  final List<WorkEntity> searchResults;
  final List<WorkEntity> allWorks;
  final List<String> suggestions;
  final bool isLoadingSuggestions;
  final String? errorMessage;

  const SearchState({
    this.status = SearchStatus.initial,
    this.query = '',
    this.searchResults = const [],
    this.allWorks = const [],
    this.suggestions = const [],
    this.isLoadingSuggestions = false,
    this.errorMessage,
  });

  SearchState copyWith({
    SearchStatus? status,
    String? query,
    List<WorkEntity>? searchResults,
    List<WorkEntity>? allWorks,
    List<String>? suggestions,
    bool? isLoadingSuggestions,
    String? errorMessage,
  }) {
    return SearchState(
      status: status ?? this.status,
      query: query ?? this.query,
      searchResults: searchResults ?? this.searchResults,
      allWorks: allWorks ?? this.allWorks,
      suggestions: suggestions ?? this.suggestions,
      isLoadingSuggestions: isLoadingSuggestions ?? this.isLoadingSuggestions,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        query,
        searchResults,
        allWorks,
        suggestions,
        isLoadingSuggestions,
        errorMessage,
      ];
}
