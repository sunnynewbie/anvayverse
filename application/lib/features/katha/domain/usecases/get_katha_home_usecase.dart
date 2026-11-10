import '../../../../core/utils/result.dart';
import '../entities/reading_position.dart';
import '../entities/universe.dart';
import '../repositories/katha_repository.dart';

class KathaHomeData {
  final List<KathaUniverse> universes;
  final List<KathaReadingPosition> continueReading;

  const KathaHomeData({
    required this.universes,
    required this.continueReading,
  });
}

class GetKathaHomeUseCase {
  final KathaRepository repository;

  GetKathaHomeUseCase(this.repository);

  Future<Result<KathaHomeData>> call() async {
    final universesResult = await repository.getUniverses();
    if (universesResult.isFailure) {
      return Error(universesResult.failureOrNull!);
    }

    final readingPositionsResult = await repository.getReadingPositions();
    final continueReading = readingPositionsResult.isSuccess
        ? readingPositionsResult.dataOrNull!
        : <KathaReadingPosition>[];

    return Success(KathaHomeData(
      universes: universesResult.dataOrNull!,
      continueReading: continueReading,
    ));
  }
}
