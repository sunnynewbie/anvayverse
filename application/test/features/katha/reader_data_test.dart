import 'package:bhaktivaani/features/katha/data/datasources/katha_local_datasource.dart';
import 'package:bhaktivaani/core/constants/app_colors.dart';
import 'package:bhaktivaani/features/katha/data/repositories/katha_repository_impl.dart';
import 'package:bhaktivaani/features/katha/data/repositories/reader_prefs_repository.dart';
import 'package:bhaktivaani/features/katha/domain/entities/reader_prefs.dart';
import 'package:bhaktivaani/features/katha/domain/entities/reading_position.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/get_katha_feed_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/get_katha_story_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/get_katha_universe_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/katha_bookmark_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/katha_reading_position_usecase.dart';
import 'package:bhaktivaani/features/katha/presentation/bloc/reader/katha_reader_bloc.dart';
import 'package:bhaktivaani/features/katha/presentation/bloc/reader/katha_reader_event.dart';
import 'package:bhaktivaani/features/katha/presentation/bloc/reader/katha_reader_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'katha_unit_test.dart' show FakeKathaRemoteDataSource;

const _storyId = 'story-ram-balakanda';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late KathaRepositoryImpl repository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repository = KathaRepositoryImpl(
      localDataSource: KathaLocalDataSourceImpl(),
      remoteDataSource: FakeKathaRemoteDataSource(),
    );
  });

  KathaReaderBloc buildBloc() => KathaReaderBloc(
        getKathaStoryUseCase: GetKathaStoryUseCase(repository),
        getKathaFeedUseCase: GetKathaFeedUseCase(repository),
        getKathaUniverseUseCase: GetKathaUniverseUseCase(repository),
        readingPositionUseCase: KathaReadingPositionUseCase(repository),
        bookmarkUseCase: KathaBookmarkUseCase(repository),
      );

  Future<KathaReaderLoaded> open(KathaReaderBloc bloc) async {
    bloc.add(const StartStoryReaderEvent(storyId: _storyId, languageCode: 'gu'));
    final state = await bloc.stream.firstWhere((s) => s is KathaReaderLoaded);
    await pumpEventQueue();
    return state as KathaReaderLoaded;
  }

  Future<KathaReadingPosition> savedPosition() async {
    final result = await repository.getReadingPositions();
    return result.dataOrNull!.single;
  }

  group('reader settings', () {
    test('defaults, then whatever was saved', () async {
      final store = KathaReaderPrefsRepository();
      expect(await store.load(), const KathaReaderPrefs());

      const chosen = KathaReaderPrefs(
        fontSize: 22,
        theme: ReaderTheme.night,
        lineHeight: 1.9,
        autoPlayNarration: true,
        autoAdvance: true,
      );
      await store.save(chosen);
      expect(await store.load(), chosen);
    });

    test('font size steps stay in range and persist across readers', () async {
      final first = buildBloc();
      await open(first);
      for (var i = 0; i < 20; i++) {
        first.add(const StepReaderFontSizeEvent(1));
      }
      await pumpEventQueue();
      await first.close();

      final second = buildBloc();
      expect((await open(second)).fontSize, KathaReaderPrefs.maxFontSize);
      await second.close();
    });
  });

  group('resume reading', () {
    test('a new story opens on the first scene', () async {
      final bloc = buildBloc();
      expect((await open(bloc)).currentSegmentIndex, 0);
      await bloc.close();
    });

    test('reopening lands on the saved scene and keeps it saved', () async {
      final first = buildBloc();
      final loaded = await open(first);
      expect(loaded.segments.length, greaterThan(1));
      first.add(const UpdateVisibleSegmentEvent(1));
      await pumpEventQueue();
      await first.close();

      final second = buildBloc();
      expect((await open(second)).currentSegmentIndex, 1);
      final position = await savedPosition();
      expect(position.segmentIndex, 1);
      expect(position.segmentId, loaded.segments[1].id);
      await second.close();
    });

    test('an unknown saved scene id falls back to the clamped index', () async {
      await repository.saveReadingPosition(
        KathaReadingPosition(
          storyId: _storyId,
          storyTitle: 'x',
          universeId: 'u-ramayana',
          universeTitle: 'x',
          languageCode: 'gu',
          segmentId: 'gone',
          segmentIndex: 99,
          totalSegments: 100,
          updatedAt: DateTime(2026),
        ),
      );
      final bloc = buildBloc();
      final loaded = await open(bloc);
      expect(loaded.currentSegmentIndex, loaded.segments.length - 1);
      await bloc.close();
    });
  });
}
