import '../../../../core/utils/result.dart';
import '../entities/bookmark.dart';
import '../entities/reading_position.dart';
import '../entities/report.dart';
import '../entities/segment.dart';
import '../entities/story.dart';
import '../entities/universe.dart';
import '../entities/search_results.dart';

abstract class KathaRepository {
  Future<Result<List<KathaUniverse>>> getUniverses({int? page, int? limit, String? status});
  Future<Result<KathaUniverse>> getUniverse(String universeId);
  Future<Result<List<KathaStory>>> getStories(String universeId, {int? page, int? limit, String? status});
  Future<Result<KathaStory>> getStory(String storyId);
  Future<Result<List<KathaSegment>>> getStoryFeed(String storyId, {String languageCode = 'gu'});
  Future<Result<List<KathaReadingPosition>>> getReadingPositions();
  Future<Result<void>> saveReadingPosition(KathaReadingPosition position);
  Future<Result<List<KathaBookmark>>> getBookmarks();
  Future<Result<void>> addBookmark(KathaBookmark bookmark);
  Future<Result<void>> removeBookmark(String bookmarkId);
  Future<Result<String>> submitReport(KathaReport report);

  /// Uploads reports still waiting on the device.
  Future<void> flushPendingReports();
  Future<Result<KathaSearchResults>> search(String query, {String languageCode = 'gu'});
}
