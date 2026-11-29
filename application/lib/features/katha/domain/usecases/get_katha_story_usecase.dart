import '../../../../core/utils/result.dart';
import '../entities/story.dart';
import '../repositories/katha_repository.dart';

class GetKathaStoryUseCase {
  final KathaRepository repository;

  GetKathaStoryUseCase(this.repository);

  Future<Result<KathaStory>> call(String storyId) {
    return repository.getStory(storyId);
  }
}
