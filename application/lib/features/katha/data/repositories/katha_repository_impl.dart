import 'dart:async';

import 'package:dio/dio.dart';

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
import '../datasources/katha_remote_datasource.dart';
import '../../domain/entities/search_results.dart';

class KathaRepositoryImpl implements KathaRepository {
  final KathaLocalDataSource localDataSource;
  final KathaRemoteDataSource? remoteDataSource;

  KathaRepositoryImpl({
    required this.localDataSource,
    this.remoteDataSource,
  });

  @override
  Future<Result<List<KathaUniverse>>> getUniverses({int? page, int? limit, String? status}) async {
    // 1. Prioritize Remote API for fresh dynamic data
    if (remoteDataSource != null) {
      try {
        final remote = await remoteDataSource!.getUniverses(page: page, limit: limit, status: status);
        if (page == null || page == 1) {
          if (remote.isNotEmpty) {
            await localDataSource.cacheUniverses(remote);
          }
        }
        return Success(remote);
      } catch (_) {}
    }

    // 2. Offline fallback: local cache ONLY for initial page
    if (page == null || page == 1) {
      try {
        final cached = await localDataSource.getCachedUniverses();
        if (cached != null && cached.isNotEmpty) {
          return Success(cached);
        }
      } catch (_) {}
    } else {
      // For page > 1 when offline or exhausted, return empty list to stop pagination
      return const Success([]);
    }

    return const Error(ServerFailure('Failed to load universes from network'));
  }

  @override
  Future<Result<KathaUniverse>> getUniverse(String universeId) async {
    // 1. Prioritize Remote API
    if (remoteDataSource != null) {
      try {
        final remote = await remoteDataSource!.getUniverse(universeId);
        return Success(remote);
      } catch (_) {}
    }

    // 2. Offline fallback: local cache
    try {
      final cachedList = await localDataSource.getCachedUniverses();
      if (cachedList != null && cachedList.isNotEmpty) {
        final found = cachedList.where((u) => u.id == universeId || u.slug == universeId);
        if (found.isNotEmpty) {
          return Success(found.first);
        }
      }
    } catch (_) {}

    return Error(NotFoundFailure('Universe not found: $universeId'));
  }

  @override
  Future<Result<List<KathaStory>>> getStories(
    String universeId, {
    int? page,
    int? limit,
    String? status,
  }) async {
    // 1. Prioritize Remote API
    if (remoteDataSource != null) {
      try {
        final remote = await remoteDataSource!.getStories(
          universeId: universeId,
          page: page,
          limit: limit,
          status: status,
        );
        if (page == null || page == 1) {
          if (remote.isNotEmpty) {
            // A full page may not be all of them, so keep the others cached.
            var all = remote;
            if (limit != null && remote.length >= limit) {
              final ids = {for (final s in remote) s.id};
              final cached = await localDataSource.getCachedStories(universeId);
              all = [...remote, ...?cached?.where((s) => !ids.contains(s.id))];
            }
            await localDataSource.cacheStories(universeId, all);
          }
        }
        for (final story in remote) {
          await localDataSource.cacheStory(story);
        }
        return Success(remote);
      } catch (_) {}
    }

    // 2. Offline fallback: local cache ONLY for initial page
    if (page == null || page == 1) {
      try {
        final cached = await localDataSource.getCachedStories(universeId);
        if (cached != null && cached.isNotEmpty) {
          return Success(cached);
        }
      } catch (_) {}
    } else {
      // For page > 1 when offline or exhausted, return empty list to stop pagination
      return const Success([]);
    }

    return const Error(ServerFailure('Failed to load stories from network'));
  }

  @override
  Future<Result<KathaStory>> getStory(String storyId) async {
    // 1. Prioritize Remote API
    if (remoteDataSource != null) {
      try {
        final remote = await remoteDataSource!.getStory(storyId);
        await localDataSource.cacheStory(remote);
        return Success(remote);
      } catch (_) {}
    }

    // 2. Offline fallback: local cache
    try {
      final cached = await localDataSource.getCachedStory(storyId);
      if (cached != null) {
        return Success(cached);
      }
      final universes = await localDataSource.getCachedUniverses();
      if (universes != null) {
        for (final u in universes) {
          final cachedStories = await localDataSource.getCachedStories(u.id);
          if (cachedStories != null) {
            final match = cachedStories.where((s) => s.id == storyId || s.slug == storyId);
            if (match.isNotEmpty) {
              await localDataSource.cacheStory(match.first);
              return Success(match.first);
            }
          }
        }
      }
    } catch (_) {}

    return Error(NotFoundFailure('Failed to load story: $storyId'));
  }

  @override
  Future<Result<List<KathaSegment>>> getStoryFeed(String storyId, {String languageCode = 'gu'}) async {
    // 1. Prioritize Remote API
    if (remoteDataSource != null) {
      try {
        final remote = await remoteDataSource!.getSegments(storyId, lang: languageCode);
        if (remote.isNotEmpty) {
          await localDataSource.cacheSegments(storyId, remote, languageCode: languageCode);
          return Success(remote);
        }
      } catch (_) {}
    }

    // 2. Offline fallback: local cache
    try {
      final cached = await localDataSource.getCachedSegments(storyId, languageCode: languageCode);
      if (cached != null && cached.isNotEmpty) {
        return Success(cached);
      }
    } catch (_) {}

    return Error(ServerFailure('Failed to load story feed for: $storyId'));
  }

  @override
  Future<Result<KathaSearchResults>> search(String query, {String languageCode = 'gu'}) async {
    try {
      if (remoteDataSource != null) {
        final remote = await remoteDataSource!.search(query, lang: languageCode);
        return Success(remote);
      }
      return const Error(ServerFailure('Remote data source unavailable for search'));
    } catch (e) {
      return Error(ServerFailure('Failed to search stories: ${e.toString()}'));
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
    } catch (e) {
      return Error(CacheFailure(e.toString()));
    }
    // Queued is enough for the reader; the upload carries on behind.
    unawaited(flushPendingReports());
    return Success(report.id);
  }

  /// How long a report that cannot be sent is kept.
  static const pendingReportLifetime = Duration(days: 30);

  Future<void>? _flushing;

  @override
  Future<void> flushPendingReports() =>
      _flushing ??= _sendPendingReports().whenComplete(() => _flushing = null);

  Future<void> _sendPendingReports() async {
    final remote = remoteDataSource;
    if (remote == null) return;
    try {
      // Re-read each time to pick up reports queued during an upload.
      while (true) {
        final report = (await localDataSource.getPendingReports()).firstOrNull;
        if (report == null) return;
        // One that has failed for this long is not going to get through, and
        // would otherwise wait at the head of the queue for good.
        if (DateTime.now().difference(report.createdAt) > pendingReportLifetime) {
          await localDataSource.removePendingReport(report.id);
          continue;
        }
        try {
          await remote.submitReport(report);
        } on DioException catch (e) {
          // A report the server rejects as malformed would block the queue
          // forever. Anything else is worth retrying later.
          if (!const [400, 413, 422].contains(e.response?.statusCode)) return;
        }
        await localDataSource.removePendingReport(report.id);
      }
    } catch (_) {
      // Offline or unreadable: the queue stays for next time.
    }
  }
}
