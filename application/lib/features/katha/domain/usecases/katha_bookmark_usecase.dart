import '../../../../core/utils/result.dart';
import '../entities/bookmark.dart';
import '../repositories/katha_repository.dart';

class KathaBookmarkUseCase {
  final KathaRepository repository;

  KathaBookmarkUseCase(this.repository);

  Future<Result<List<KathaBookmark>>> getBookmarks() {
    return repository.getBookmarks();
  }

  Future<Result<void>> addBookmark(KathaBookmark bookmark) {
    return repository.addBookmark(bookmark);
  }

  Future<Result<void>> removeBookmark(String bookmarkId) {
    return repository.removeBookmark(bookmarkId);
  }
}
