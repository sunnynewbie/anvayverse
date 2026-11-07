import 'package:flutter_test/flutter_test.dart';
import 'package:bhaktivaani/core/error/failures.dart';
import 'package:bhaktivaani/features/deities/data/datasources/deity_local_datasource.dart';
import 'package:bhaktivaani/features/deities/data/datasources/deity_remote_datasource.dart';
import 'package:bhaktivaani/features/deities/data/models/deity_model.dart';
import 'package:bhaktivaani/features/deities/data/repositories/deity_repository_impl.dart';
import 'package:bhaktivaani/features/library/data/datasources/library_local_datasource.dart';
import 'package:bhaktivaani/features/library/data/datasources/library_remote_datasource.dart';
import 'package:bhaktivaani/features/library/data/models/work_model.dart';
import 'package:bhaktivaani/features/library/data/repositories/library_repository_impl.dart';

import '../../helpers/test_helper.dart';

class TestLibraryLocalDataSource implements LibraryLocalDataSource {
  List<WorkModel> works = [mockWorkModel];
  bool shouldThrow = false;

  @override
  Future<List<WorkModel>> getWorks() async {
    if (shouldThrow) throw Exception('Local database read failed');
    return works;
  }

  @override
  Future<List<String>> getSearchSuggestions({String? language}) async {
    if (shouldThrow) throw Exception('Local suggestions failed');
    if (language == 'gu') return ['આરતી', 'સ્તોત્ર'];
    return ['Aarti', 'Stotra'];
  }
}

class TestDeityLocalDataSource implements DeityLocalDataSource {
  List<DeityModel> deities = [mockDeityModel];
  bool shouldThrow = false;

  @override
  Future<List<DeityModel>> getDeities() async {
    if (shouldThrow) throw Exception('Local taxonomy read failed');
    return deities;
  }
}

void main() {
  group('Data Layer API Responses & Repositories Tests', () {
    late FakeApiService fakeApiService;
    late LibraryRemoteDataSourceImpl libraryRemoteDataSource;
    late DeityRemoteDataSourceImpl deityRemoteDataSource;
    late TestLibraryLocalDataSource libraryLocalDataSource;
    late TestDeityLocalDataSource deityLocalDataSource;
    late LibraryRepositoryImpl libraryRepository;
    late DeityRepositoryImpl deityRepository;

    setUp(() {
      fakeApiService = FakeApiService();
      libraryRemoteDataSource = LibraryRemoteDataSourceImpl(apiService: fakeApiService);
      deityRemoteDataSource = DeityRemoteDataSourceImpl(apiService: fakeApiService);
      libraryLocalDataSource = TestLibraryLocalDataSource();
      deityLocalDataSource = TestDeityLocalDataSource();

      libraryRepository = LibraryRepositoryImpl(
        libraryLocalDataSource,
        remoteDataSource: libraryRemoteDataSource,
      );

      deityRepository = DeityRepositoryImpl(
        deityLocalDataSource,
        remoteDataSource: deityRemoteDataSource,
      );
    });

    test('LibraryRemoteDataSource fetches works from API response and passes language', () async {
      final works = await libraryRemoteDataSource.getWorks(
        deityId: 'shiv',
        language: 'hi',
        script: 'hi',
      );

      expect(works, isNotEmpty);
      expect(works.first.slug, 'shiv-tandav-stotram');
      expect(works.first.language, 'hi');
      expect(works.first.title.hi, 'शिव तांडव स्तोत्रम');
    });

    test('LibraryRepositoryImpl returns remote works on API success', () async {
      final result = await libraryRepository.getAllWorks(language: 'sa');
      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull, isNotEmpty);
    });

    test('LibraryRepositoryImpl falls back to local cache when remote API fails', () async {
      fakeApiService.shouldThrow = true;
      libraryLocalDataSource.works = [mockWorkModel];

      final result = await libraryRepository.getAllWorks(language: 'en');
      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull!.first.slug, 'shiv-tandav-stotram');
    });

    test('LibraryRepositoryImpl returns CacheFailure when both remote and local fail', () async {
      fakeApiService.shouldThrow = true;
      libraryLocalDataSource.shouldThrow = true;

      final result = await libraryRepository.getAllWorks();
      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<CacheFailure>());
    });

    test('LibraryRepositoryImpl getWorksByForm filters by formId with language support', () async {
      final result = await libraryRepository.getWorksByForm('stotra', language: 'gu');
      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull!.every((w) => w.formId == 'stotra'), isTrue);
    });

    test('LibraryRepositoryImpl getWorksByDeity filters by deityId with language support', () async {
      final result = await libraryRepository.getWorksByDeity('shiv', language: 'gu');
      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull!.every((w) => w.deityId == 'shiv'), isTrue);
    });

    test('LibraryRepositoryImpl getSearchSuggestions returns localized suggestions', () async {
      final result = await libraryRepository.getSearchSuggestions(language: 'gu');
      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull, isNotEmpty);
      expect(result.dataOrNull, contains('આરતી'));
    });

    test('LibraryRepositoryImpl getWorkBySlug returns WorkNotFoundFailure when work does not exist', () async {
      fakeApiService.shouldThrow = true;
      libraryLocalDataSource.works = [];

      final result = await libraryRepository.getWorkBySlug('non-existent-work');
      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<WorkNotFoundFailure>());
      expect(result.failureOrNull!.localizedMessage('gu'), 'રચના મળી નથી');
      expect(result.failureOrNull!.localizedMessage('en'), 'Work not found');
    });

    test('DeityRemoteDataSource fetches and parses deities correctly', () async {
      final deities = await deityRemoteDataSource.getDeities();
      expect(deities.length, 2);
      expect(deities.first.id, 'shiv');
      expect(deities.first.family, 'shaiva');
    });

    test('DeityRepositoryImpl returns deities and filters by family', () async {
      final result = await deityRepository.getDeitiesByFamily('shaiva');
      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull!.first.family, 'shaiva');
    });

    test('DeityRepositoryImpl returns DeityNotFoundFailure when deity is not found', () async {
      fakeApiService.shouldThrow = true;
      deityLocalDataSource.deities = [];

      final result = await deityRepository.getDeityById('unknown-deity');
      expect(result.isFailure, isTrue);
      expect(result.failureOrNull, isA<DeityNotFoundFailure>());
      expect(result.failureOrNull!.localizedMessage('en'), 'Deity not found');
      expect(result.failureOrNull!.localizedMessage('gu'), 'ઇષ્ટદેવ મળ્યા નથી');
    });
  });
}

