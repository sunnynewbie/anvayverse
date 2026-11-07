import 'package:equatable/equatable.dart';

abstract class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object?> get props => [];
}

class InitSearchEvent extends SearchEvent {
  final String? languageCode;

  const InitSearchEvent({this.languageCode});

  @override
  List<Object?> get props => [languageCode];
}

class SearchQueryChangedEvent extends SearchEvent {
  final String query;

  const SearchQueryChangedEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class LoadSearchSuggestionsEvent extends SearchEvent {
  final String? languageCode;

  const LoadSearchSuggestionsEvent({this.languageCode});

  @override
  List<Object?> get props => [languageCode];
}

class ClearSearchEvent extends SearchEvent {
  const ClearSearchEvent();
}

