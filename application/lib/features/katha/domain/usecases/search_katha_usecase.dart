import '../../../../core/utils/result.dart';
import '../entities/story.dart';
import '../repositories/katha_repository.dart';

class SearchKathaUseCase {
  final KathaRepository repository;

  SearchKathaUseCase(this.repository);

  Future<Result<List<KathaStory>>> call(String query, {String languageCode = 'gu'}) {
    return repository.searchStories(query, languageCode: languageCode);
  }
}
