import '../../../../core/utils/result.dart';
import '../entities/bookmark.dart';
import '../entities/reading_position.dart';
import '../entities/report.dart';
import '../entities/segment.dart';
import '../entities/story.dart';
import '../entities/universe.dart';

abstract class KathaRepository {
  Future<Result<List<KathaUniverse>>> getUniverses();
  Future<Result<KathaUniverse>> getUniverse(String universeId);
  Future<Result<List<KathaStory>>> getStories(String universeId);
  Future<Result<KathaStory>> getStory(String storyId);
  Future<Result<List<KathaSegment>>> getStoryFeed(String storyId, {String languageCode = 'gu'});
  Future<Result<List<KathaReadingPosition>>> getReadingPositions();
  Future<Result<void>> saveReadingPosition(KathaReadingPosition position);
  Future<Result<List<KathaBookmark>>> getBookmarks();
  Future<Result<void>> addBookmark(KathaBookmark bookmark);
  Future<Result<void>> removeBookmark(String bookmarkId);
  Future<Result<String>> submitReport(KathaReport report);
  Future<Result<List<KathaStory>>> searchStories(String query, {String languageCode = 'gu'});
}
