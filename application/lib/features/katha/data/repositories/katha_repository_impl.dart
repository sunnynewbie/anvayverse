import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/bookmark.dart';
import '../../domain/entities/reading_position.dart';
import '../../domain/entities/report.dart';
import '../../domain/entities/segment.dart';
import '../../domain/entities/story.dart';
import '../../domain/entities/universe.dart';
import '../../domain/repositories/katha_repository.dart';
import '../datasources/katha_local_datasource.dart';
import '../datasources/katha_mock_data.dart';
import '../datasources/katha_remote_datasource.dart';

class KathaRepositoryImpl implements KathaRepository {
  final KathaLocalDataSource localDataSource;
  final KathaRemoteDataSource? remoteDataSource;

  KathaRepositoryImpl({
    required this.localDataSource,
    this.remoteDataSource,
  });

  @override
  Future<Result<List<KathaUniverse>>> getUniverses() async {
    try {
      // 1. Try local cache first (Instant 0ms UI load)
      final cached = await localDataSource.getCachedUniverses();

      // Trigger background sync if remote available
      if (remoteDataSource != null) {
        _syncUniversesInBackground();
      }

      if (cached != null && cached.isNotEmpty) {
        return Success(cached);
      }

      // 2. If no cache, try remote immediately
      if (remoteDataSource != null) {
        final remote = await remoteDataSource!.getUniverses();
        if (remote.isNotEmpty) {
          await localDataSource.cacheUniverses(remote);
          return Success(remote);
        }
      }

      // 3. Fallback to bundled mock data
      final list = List<KathaUniverse>.from(KathaMockData.universes)
        ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
      return Success(list);
    } catch (e) {
      // Offline fallback
      final list = List<KathaUniverse>.from(KathaMockData.universes)
        ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
      return Success(list);
    }
  }

  void _syncUniversesInBackground() async {
    try {
      final remote = await remoteDataSource!.getUniverses();
      if (remote.isNotEmpty) {
        await localDataSource.cacheUniverses(remote);
      }
    } catch (_) {}
  }

  @override
  Future<Result<KathaUniverse>> getUniverse(String universeId) async {
    try {
      final universesRes = await getUniverses();
      if (universesRes is Success<List<KathaUniverse>>) {
        final universe = universesRes.data.firstWhere(
          (u) => u.id == universeId || u.slug == universeId,
          orElse: () => throw Exception('Universe not found: $universeId'),
        );
        return Success(universe);
      }
      return Error(NotFoundFailure('Universe not found: $universeId'));
    } catch (e) {
      return Error(NotFoundFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<KathaStory>>> getStories(String universeId) async {
    try {
      // 1. Try local cache first
      final cached = await localDataSource.getCachedStories(universeId);
      if (remoteDataSource != null) {
        _syncStoriesInBackground(universeId);
      }

      if (cached != null && cached.isNotEmpty) {
        return Success(cached);
      }

      // 2. Fetch from remote
      if (remoteDataSource != null) {
        final remote = await remoteDataSource!.getStories(universeId: universeId);
        if (remote.isNotEmpty) {
          await localDataSource.cacheStories(universeId, remote);
          return Success(remote);
        }
      }

      // 3. Fallback to mock data
      final stories = KathaMockData.stories
          .where((s) => s.universeId == universeId)
          .toList()
        ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
      return Success(stories);
    } catch (e) {
      final stories = KathaMockData.stories
          .where((s) => s.universeId == universeId)
          .toList()
        ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
      return Success(stories);
    }
  }

  void _syncStoriesInBackground(String universeId) async {
    try {
      final remote = await remoteDataSource!.getStories(universeId: universeId);
      if (remote.isNotEmpty) {
        await localDataSource.cacheStories(universeId, remote);
      }
    } catch (_) {}
  }

  @override
  Future<Result<KathaStory>> getStory(String storyId) async {
    try {
      // 1. Check local cache
      final cached = await localDataSource.getCachedStory(storyId);
      if (cached != null) {
        return Success(cached);
      }

      // 2. Fetch remote
      if (remoteDataSource != null) {
        final remote = await remoteDataSource!.getStory(storyId);
        await localDataSource.cacheStory(remote);
        return Success(remote);
      }

      // 3. Fallback to mock data
      final story = KathaMockData.stories.firstWhere(
        (s) => s.id == storyId || s.slug == storyId,
        orElse: () => throw Exception('Story not found: $storyId'),
      );
      return Success(story);
    } catch (e) {
      return Error(NotFoundFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<KathaSegment>>> getStoryFeed(String storyId, {String languageCode = 'gu'}) async {
    try {
      // 1. Check local cache
      final cached = await localDataSource.getCachedSegments(storyId);
      if (cached != null && cached.isNotEmpty) {
        if (remoteDataSource != null) {
          _syncStoryFeedInBackground(storyId);
        }
        return Success(cached);
      }

      // 2. Fetch from remote
      if (remoteDataSource != null) {
        final remote = await remoteDataSource!.getSegments(storyId);
        if (remote.isNotEmpty) {
          await localDataSource.cacheSegments(storyId, remote);
          return Success(remote);
        }
      }

      // 3. Fallback to mock data
      final segments = KathaMockData.segmentsByStoryId[storyId] ?? [];
      return Success(segments);
    } catch (e) {
      final segments = KathaMockData.segmentsByStoryId[storyId] ?? [];
      return Success(segments);
    }
  }

  void _syncStoryFeedInBackground(String storyId) async {
    try {
      final remote = await remoteDataSource!.getSegments(storyId);
      if (remote.isNotEmpty) {
        await localDataSource.cacheSegments(storyId, remote);
      }
    } catch (_) {}
  }

  @override
  Future<Result<List<KathaStory>>> searchStories(String query, {String languageCode = 'gu'}) async {
    try {
      if (remoteDataSource != null) {
        final remote = await remoteDataSource!.searchStories(query, lang: languageCode);
        if (remote.isNotEmpty) {
          return Success(remote);
        }
      }

      final q = query.toLowerCase().trim();
      final results = KathaMockData.stories.where((s) {
        return s.titleEn.toLowerCase().contains(q) ||
            s.titleGu.toLowerCase().contains(q) ||
            s.titleHi.toLowerCase().contains(q) ||
            s.introductionEn.toLowerCase().contains(q);
      }).toList();
      return Success(results);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<KathaReadingPosition>>> getReadingPositions() async {
    try {
      final list = await localDataSource.getReadingPositions();
      return Success(list);
    } catch (e) {
      return Error(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> saveReadingPosition(KathaReadingPosition position) async {
    try {
      await localDataSource.saveReadingPosition(position);
      return const Success(null);
    } catch (e) {
      return Error(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<KathaBookmark>>> getBookmarks() async {
    try {
      final list = await localDataSource.getBookmarks();
      return Success(list);
    } catch (e) {
      return Error(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> addBookmark(KathaBookmark bookmark) async {
    try {
      await localDataSource.addBookmark(bookmark);
      return const Success(null);
    } catch (e) {
      return Error(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> removeBookmark(String bookmarkId) async {
    try {
      await localDataSource.removeBookmark(bookmarkId);
      return const Success(null);
    } catch (e) {
      return Error(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Result<String>> submitReport(KathaReport report) async {
    try {
      await localDataSource.saveReport(report);
      return Success(report.id);
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }
}
