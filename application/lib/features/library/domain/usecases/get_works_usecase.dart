import '../../../../core/utils/result.dart';
import '../entities/work_entity.dart';
import '../repositories/library_repository.dart';

class GetWorksUseCase {
  final LibraryRepository repository;

  const GetWorksUseCase(this.repository);

  Future<Result<List<WorkEntity>>> call({
    String? formId,
    String? deityId,
    String? language,
  }) {
    if (formId != null && formId != 'all') {
      return repository.getWorksByForm(formId, language: language);
    }
    if (deityId != null && deityId.isNotEmpty) {
      return repository.getWorksByDeity(deityId, language: language);
    }
    return repository.getAllWorks(language: language);
  }
}

