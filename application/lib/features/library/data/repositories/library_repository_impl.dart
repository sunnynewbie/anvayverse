import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/work_entity.dart';
import '../../domain/repositories/library_repository.dart';
import '../datasources/library_local_datasource.dart';
import '../datasources/library_remote_datasource.dart';

class LibraryRepositoryImpl implements LibraryRepository {
  final LibraryLocalDataSource localDataSource;
  final LibraryRemoteDataSource? remoteDataSource;

  // Instance-level in-memory cache (singleton in DI) for zero network wait on re-entry
  List<WorkEntity>? _cachedAllWorks;
  final Map<String, WorkEntity> _cachedWorkBySlug = {};

  LibraryRepositoryImpl(
    this.localDataSource, {
    this.remoteDataSource,
  });

  @override
  Future<Result<List<WorkEntity>>> getAllWorks({String? language}) async {
    if (_cachedAllWorks != null && _cachedAllWorks!.isNotEmpty) {
      return Success(_cachedAllWorks!);
    }

    if (remoteDataSource != null) {
      try {
        final remote = await remoteDataSource!.getWorks(language: language);
        if (remote.isNotEmpty) {
          _cachedAllWorks = remote;
          for (final w in remote) {
            _cachedWorkBySlug[w.slug] = w;
          }
          return Success(remote);
        }
      } catch (_) {
        // Fallback to local cache when offline
      }
    }

    try {
      final list = await localDataSource.getWorks();
      if (_cachedAllWorks == null || _cachedAllWorks!.isEmpty) {
        _cachedAllWorks = list;
        for (final w in list) {
          _cachedWorkBySlug[w.slug] = w;
        }
      }
      return Success(list);
    } catch (e) {
      return Error(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<WorkEntity>>> getWorksByForm(String formId, {String? language}) async {
    if (remoteDataSource != null) {
      try {
        final remote = await remoteDataSource!.getWorks(formId: formId, language: language);
        if (remote.isNotEmpty) return Success(remote);
      } catch (_) {
        // Fallback
      }
    }

    try {
      final list = await localDataSource.getWorks();
      final filtered = list.where((w) => w.formId == formId).toList();
      return Success(filtered);
    } catch (e) {
      return Error(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<WorkEntity>>> getWorksByDeity(String deityId, {String? language}) async {
    if (remoteDataSource != null) {
      try {
        final remote = await remoteDataSource!.getWorks(deityId: deityId, language: language);
        if (remote.isNotEmpty) return Success(remote);
      } catch (_) {
        // Fallback
      }
    }

    try {
      final list = await localDataSource.getWorks();
      final filtered = list.where((w) => w.deityId == deityId).toList();
      return Success(filtered);
    } catch (e) {
      return Error(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Result<WorkEntity>> getWorkBySlug(String slug) async {
    final cached = _cachedWorkBySlug[slug];
    if (cached != null && cached.stanzas.isNotEmpty) {
      return Success(cached);
    }

    if (remoteDataSource != null) {
      try {
        final remote = await remoteDataSource!.getWorkBySlug(slug);
        _cachedWorkBySlug[slug] = remote;
        return Success(remote);
      } catch (_) {
        // Fallback
      }
    }

    try {
      final list = await localDataSource.getWorks();
      final work = list.firstWhere((w) => w.slug == slug);
      _cachedWorkBySlug[slug] = work;
      return Success(work);
    } catch (e) {
      return const Error(WorkNotFoundFailure());
    }
  }

  @override
  Future<Result<List<WorkEntity>>> searchWorks(String query) async {
    if (remoteDataSource != null && query.trim().isNotEmpty) {
      try {
        final remote = await remoteDataSource!.getWorks(search: query.trim());
        if (remote.isNotEmpty) return Success(remote);
      } catch (_) {
        // Fallback
      }
    }

    try {
      final list = await localDataSource.getWorks();
      if (query.trim().isEmpty) return Success(list);
      final q = query.toLowerCase().trim();
      final filtered = list.where((w) {
        return w.title.gu.toLowerCase().contains(q) ||
            w.title.gujlish.toLowerCase().contains(q) ||
            (w.title.hi?.toLowerCase().contains(q) ?? false) ||
            (w.title.en?.toLowerCase().contains(q) ?? false) ||
            (w.title.mr?.toLowerCase().contains(q) ?? false) ||
            (w.title.bn?.toLowerCase().contains(q) ?? false) ||
            (w.title.ta?.toLowerCase().contains(q) ?? false) ||
            (w.title.te?.toLowerCase().contains(q) ?? false) ||
            (w.title.sa?.toLowerCase().contains(q) ?? false) ||
            w.deity.gu.toLowerCase().contains(q) ||
            w.deity.gujlish.toLowerCase().contains(q) ||
            (w.deity.hi?.toLowerCase().contains(q) ?? false) ||
            (w.deity.en?.toLowerCase().contains(q) ?? false) ||
            w.form.gu.toLowerCase().contains(q) ||
            w.form.gujlish.toLowerCase().contains(q) ||
            (w.form.hi?.toLowerCase().contains(q) ?? false) ||
            (w.form.en?.toLowerCase().contains(q) ?? false) ||
            (w.authorName?.toLowerCase().contains(q) ?? false);
      }).toList();
      return Success(filtered);
    } catch (e) {
      return Error(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<String>>> getSearchSuggestions({String? language}) async {
    if (remoteDataSource != null) {
      try {
        final remote = await remoteDataSource!.getSearchSuggestions(language: language);
        if (remote.isNotEmpty) return Success(remote);
      } catch (_) {
        // Fallback to local
      }
    }

    try {
      final local = await localDataSource.getSearchSuggestions(language: language);
      return Success(local);
    } catch (e) {
      return Error(CacheFailure(e.toString()));
    }
  }
}
