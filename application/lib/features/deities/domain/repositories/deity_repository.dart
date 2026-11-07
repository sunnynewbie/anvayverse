import '../../../../core/utils/result.dart';
import '../entities/deity_entity.dart';

abstract class DeityRepository {
  Future<Result<List<DeityEntity>>> getAllDeities();
  Future<Result<List<DeityEntity>>> getDeitiesByFamily(String family);
  Future<Result<DeityEntity>> getDeityById(String deityId);
}

