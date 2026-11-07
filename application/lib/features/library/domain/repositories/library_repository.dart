import '../../../../core/utils/result.dart';
import '../entities/work_entity.dart';

abstract class LibraryRepository {
  Future<Result<List<WorkEntity>>> getAllWorks({String? language});
  Future<Result<List<WorkEntity>>> getWorksByForm(String formId, {String? language});
  Future<Result<List<WorkEntity>>> getWorksByDeity(String deityId, {String? language});
  Future<Result<WorkEntity>> getWorkBySlug(String slug);
  Future<Result<List<WorkEntity>>> searchWorks(String query);
  Future<Result<List<String>>> getSearchSuggestions({String? language});
}

