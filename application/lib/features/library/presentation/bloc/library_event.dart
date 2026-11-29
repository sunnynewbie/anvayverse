import 'package:equatable/equatable.dart';

abstract class LibraryEvent extends Equatable {
  const LibraryEvent();

  @override
  List<Object?> get props => [];
}

class LoadWorksEvent extends LibraryEvent {
  final String? initialCategory;
  final String? initialDeityId;
  final String? languageCode;

  const LoadWorksEvent({
    this.initialCategory,
    this.initialDeityId,
    this.languageCode,
  });

  @override
  List<Object?> get props => [initialCategory, initialDeityId, languageCode];
}

class FilterCategoryEvent extends LibraryEvent {
  final String categoryId;

  const FilterCategoryEvent(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

class FilterByDeityEvent extends LibraryEvent {
  final String deityId;

  const FilterByDeityEvent(this.deityId);

  @override
  List<Object?> get props => [deityId];
}

class SearchQueryEvent extends LibraryEvent {
  final String query;

  const SearchQueryEvent(this.query);

  @override
  List<Object?> get props => [query];
}

