import '../../../../core/utils/result.dart';
import '../entities/story.dart';
import '../entities/universe.dart';
import '../repositories/katha_repository.dart';

class KathaUniverseDetails {
  final KathaUniverse universe;
  final List<KathaStory> stories;

  const KathaUniverseDetails({
    required this.universe,
    required this.stories,
  });
}

class GetKathaUniverseUseCase {
  final KathaRepository repository;

  GetKathaUniverseUseCase(this.repository);

  Future<Result<KathaUniverseDetails>> call(String universeId) async {
    final universeResult = await repository.getUniverse(universeId);
    if (universeResult.isFailure) {
      return Error(universeResult.failureOrNull!);
    }

    final storiesResult = await repository.getStories(universeId);
    if (storiesResult.isFailure) {
      return Error(storiesResult.failureOrNull!);
    }

    return Success(KathaUniverseDetails(
      universe: universeResult.dataOrNull!,
      stories: storiesResult.dataOrNull!,
    ));
  }
}
