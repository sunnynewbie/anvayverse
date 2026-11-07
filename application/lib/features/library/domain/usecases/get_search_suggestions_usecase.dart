import '../../../../core/utils/result.dart';
import '../repositories/library_repository.dart';

class GetSearchSuggestionsUseCase {
  final LibraryRepository repository;

  const GetSearchSuggestionsUseCase(this.repository);

  Future<Result<List<String>>> call({String? language}) {
    return repository.getSearchSuggestions(language: language);
  }
}

