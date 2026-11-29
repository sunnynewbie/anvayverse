import '../../../../core/utils/result.dart';
import '../entities/segment.dart';
import '../repositories/katha_repository.dart';

class GetKathaFeedUseCase {
  final KathaRepository repository;

  GetKathaFeedUseCase(this.repository);

  Future<Result<List<KathaSegment>>> call(String storyId, {String languageCode = 'gu'}) {
    return repository.getStoryFeed(storyId, languageCode: languageCode);
  }
}
