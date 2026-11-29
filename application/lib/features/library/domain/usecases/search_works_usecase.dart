import '../../../../core/utils/result.dart';
import '../entities/work_entity.dart';
import '../repositories/library_repository.dart';

class SearchWorksUseCase {
  final LibraryRepository repository;

  const SearchWorksUseCase(this.repository);

  Future<Result<List<WorkEntity>>> call(String query) {
    return repository.searchWorks(query);
  }
}

