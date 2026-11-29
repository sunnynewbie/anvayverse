import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/deity_entity.dart';
import '../../domain/repositories/deity_repository.dart';
import '../datasources/deity_local_datasource.dart';
import '../datasources/deity_remote_datasource.dart';

class DeityRepositoryImpl implements DeityRepository {
  final DeityLocalDataSource localDataSource;
  final DeityRemoteDataSource? remoteDataSource;

  // Instance-level in-memory cache (singleton in DI) for deities
  List<DeityEntity>? _cachedDeities;

  DeityRepositoryImpl(
    this.localDataSource, {
    this.remoteDataSource,
  });

  @override
  Future<Result<List<DeityEntity>>> getAllDeities() async {
    if (_cachedDeities != null && _cachedDeities!.isNotEmpty) {
      return Success(_cachedDeities!);
    }

    if (remoteDataSource != null) {
      try {
        final remote = await remoteDataSource!.getDeities();
        if (remote.isNotEmpty) {
          _cachedDeities = remote;
          return Success(remote);
        }
      } catch (_) {
        // Fallback to local cache when offline
      }
    }

    try {
      final list = await localDataSource.getDeities();
      if (_cachedDeities == null || _cachedDeities!.isEmpty) {
        _cachedDeities = list;
      }
      return Success(list);
    } catch (e) {
      return Error(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<DeityEntity>>> getDeitiesByFamily(String family) async {
    final allRes = await getAllDeities();
    if (allRes.isSuccess) {
      final list = allRes.dataOrNull!;
      final filtered = family == 'all'
          ? list
          : list.where((d) => d.family == family).toList();
      return Success(filtered);
    }
    return Error(allRes.failureOrNull!);
  }

  @override
  Future<Result<DeityEntity>> getDeityById(String deityId) async {
    if (remoteDataSource != null) {
      try {
        final remote = await remoteDataSource!.getDeityById(deityId);
        return Success(remote);
      } catch (_) {
        // Fallback to local
      }
    }

    try {
      final list = await localDataSource.getDeities();
      final deity = list.firstWhere((d) => d.id == deityId);
      return Success(deity);
    } catch (e) {
      return const Error(DeityNotFoundFailure());
    }
  }
}
