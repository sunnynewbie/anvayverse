import '../../../../core/utils/result.dart';
import '../entities/reading_position.dart';
import '../repositories/katha_repository.dart';

class KathaReadingPositionUseCase {
  final KathaRepository repository;

  KathaReadingPositionUseCase(this.repository);

  Future<Result<List<KathaReadingPosition>>> getReadingPositions() {
    return repository.getReadingPositions();
  }

  Future<Result<void>> savePosition(KathaReadingPosition position) {
    return repository.saveReadingPosition(position);
  }
}
