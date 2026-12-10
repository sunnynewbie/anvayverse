import '../../../../core/utils/result.dart';
import '../entities/reading_position.dart';
import '../entities/segment.dart';
import '../entities/story.dart';
import '../entities/universe.dart';
import '../repositories/katha_repository.dart';

class KathaHomeData {
  final List<KathaUniverse> universes;
  final List<KathaReadingPosition> continueReading;
  final int currentPage;
  final bool hasMore;

  /// The story and scene behind the first of [continueReading]. Null when
  /// there is none, or when it could not be fetched.
  final KathaStory? continueStory;
  final KathaSegment? continueSegment;

  /// The chosen story world and its stories.
  final String? selectedUniverseId;
  final List<KathaStory> worldStories;

  const KathaHomeData({
    required this.universes,
    required this.continueReading,
    this.currentPage = 1,
    this.hasMore = false,
    this.continueStory,
    this.continueSegment,
    this.selectedUniverseId,
    this.worldStories = const [],
  });

  KathaHomeData copyWith({
    List<KathaUniverse>? universes,
    List<KathaReadingPosition>? continueReading,
    int? currentPage,
    bool? hasMore,
    String? selectedUniverseId,
    List<KathaStory>? worldStories,
  }) {
    return KathaHomeData(
      universes: universes ?? this.universes,
      continueReading: continueReading ?? this.continueReading,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      continueStory: continueStory,
      continueSegment: continueSegment,
      selectedUniverseId: selectedUniverseId ?? this.selectedUniverseId,
      worldStories: worldStories ?? this.worldStories,
    );
  }
}

class GetKathaHomeUseCase {
  final KathaRepository repository;

  static const int pageSize = 10;

  GetKathaHomeUseCase(this.repository);

  Future<Result<KathaHomeData>> call({
    int page = 1,
    int limit = pageSize,
    String? universeId,
  }) async {
    final universesResult = await repository.getUniverses(page: page, limit: limit);
    if (universesResult.isFailure) {
      return Error(universesResult.failureOrNull!);
    }

    final readingPositionsResult = await repository.getReadingPositions();
    // A story that has been read to the end is not one to carry on with.
    final continueReading = readingPositionsResult.isSuccess
        ? readingPositionsResult.dataOrNull!.where((p) => !p.isFinished).toList()
        : <KathaReadingPosition>[];

    final universes = universesResult.dataOrNull!;
    final position = continueReading.firstOrNull;
    // The world asked for, else the one being read, else the first.
    final selected = [universeId, position?.universeId]
            .where((id) => universes.any((u) => u.id == id))
            .firstOrNull ??
        universes.firstOrNull?.id;

    KathaStory? continueStory;
    KathaSegment? continueSegment;
    if (position != null) {
      continueStory = (await repository.getStory(position.storyId)).dataOrNull;
      final scenes = (await repository.getStoryFeed(
        position.storyId,
        languageCode: position.languageCode,
      ))
          .dataOrNull;
      if (scenes != null && scenes.isNotEmpty) {
        continueSegment = scenes[position.segmentIndex.clamp(0, scenes.length - 1)];
      }
    }

    return Success(KathaHomeData(
      universes: universes,
      continueReading: continueReading,
      currentPage: page,
      hasMore: universes.length >= limit,
      continueStory: continueStory,
      continueSegment: continueSegment,
      selectedUniverseId: selected,
      worldStories: selected == null ? const [] : await storiesOf(selected),
    ));
  }

  /// Empty when they cannot be fetched.
  Future<List<KathaStory>> storiesOf(String universeId) async {
    final result = await repository.getStories(universeId, page: 1, limit: 50);
    return result.dataOrNull ?? const [];
  }

  Future<Result<List<KathaUniverse>>> loadMoreUniverses({required int page, int limit = pageSize}) async {
    return repository.getUniverses(page: page, limit: limit);
  }
}
