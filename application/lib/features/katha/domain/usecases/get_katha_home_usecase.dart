import '../../../../core/utils/result.dart';
import '../entities/reading_position.dart';
import '../entities/universe.dart';
import '../repositories/katha_repository.dart';

class KathaHomeData {
  final List<KathaUniverse> universes;
  final List<KathaReadingPosition> continueReading;
  final int currentPage;
  final bool hasMore;

  const KathaHomeData({
    required this.universes,
    required this.continueReading,
    this.currentPage = 1,
    this.hasMore = false,
  });

  KathaHomeData copyWith({
    List<KathaUniverse>? universes,
    List<KathaReadingPosition>? continueReading,
    int? currentPage,
    bool? hasMore,
  }) {
    return KathaHomeData(
      universes: universes ?? this.universes,
      continueReading: continueReading ?? this.continueReading,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

class GetKathaHomeUseCase {
  final KathaRepository repository;

  static const int pageSize = 10;

  GetKathaHomeUseCase(this.repository);

  Future<Result<KathaHomeData>> call({int page = 1, int limit = pageSize}) async {
    final universesResult = await repository.getUniverses(page: page, limit: limit);
    if (universesResult.isFailure) {
      return Error(universesResult.failureOrNull!);
    }

    final readingPositionsResult = await repository.getReadingPositions();
    final continueReading = readingPositionsResult.isSuccess
        ? readingPositionsResult.dataOrNull!
        : <KathaReadingPosition>[];

    final universes = universesResult.dataOrNull!;
    return Success(KathaHomeData(
      universes: universes,
      continueReading: continueReading,
      currentPage: page,
      hasMore: universes.length >= limit,
    ));
  }

  Future<Result<List<KathaUniverse>>> loadMoreUniverses({required int page, int limit = pageSize}) async {
    return repository.getUniverses(page: page, limit: limit);
  }
}
