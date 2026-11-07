import '../../../../core/utils/result.dart';
import '../entities/deity_entity.dart';
import '../repositories/deity_repository.dart';

class GetDeitiesUseCase {
  final DeityRepository repository;

  const GetDeitiesUseCase(this.repository);

  Future<Result<List<DeityEntity>>> call({String? family}) {
    if (family != null && family != 'all') {
      return repository.getDeitiesByFamily(family);
    }
    return repository.getAllDeities();
  }
}

