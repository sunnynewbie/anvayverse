import '../../../../core/utils/result.dart';
import '../entities/story.dart';
import '../entities/universe.dart';
import '../repositories/katha_repository.dart';

class KathaUniverseDetails {
  final KathaUniverse universe;
  final List<KathaStory> stories;
  final int currentPage;
  final bool hasMore;

  const KathaUniverseDetails({
    required this.universe,
    required this.stories,
    this.currentPage = 1,
    this.hasMore = false,
  });

  KathaUniverseDetails copyWith({
    KathaUniverse? universe,
    List<KathaStory>? stories,
    int? currentPage,
    bool? hasMore,
  }) {
    return KathaUniverseDetails(
      universe: universe ?? this.universe,
      stories: stories ?? this.stories,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

class GetKathaUniverseUseCase {
  final KathaRepository repository;

  static const int pageSize = 10;

  GetKathaUniverseUseCase(this.repository);

  Future<Result<KathaUniverseDetails>> call(String universeId, {int page = 1, int limit = pageSize}) async {
    final universeResult = await repository.getUniverse(universeId);
    if (universeResult.isFailure) {
      return Error(universeResult.failureOrNull!);
    }

    final storiesResult = await repository.getStories(universeId, page: page, limit: limit);
    if (storiesResult.isFailure) {
      return Error(storiesResult.failureOrNull!);
    }

    final universe = universeResult.dataOrNull!;
    final stories = storiesResult.dataOrNull!;
    final totalCount = universe.storiesCount;
    final reachedTotal = totalCount > 0 && stories.length >= totalCount;
    final hasMore = !reachedTotal && stories.length >= limit;

    return Success(KathaUniverseDetails(
      universe: universe,
      stories: stories,
      currentPage: page,
      hasMore: hasMore,
    ));
  }

  Future<Result<List<KathaStory>>> loadMoreStories(String universeId, {required int page, int limit = pageSize}) async {
    return repository.getStories(universeId, page: page, limit: limit);
  }
}
