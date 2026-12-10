import 'package:bhaktivaani/features/katha/data/datasources/katha_local_datasource.dart';
import 'package:bhaktivaani/core/constants/app_colors.dart';
import 'package:bhaktivaani/features/katha/data/repositories/katha_repository_impl.dart';
import 'package:bhaktivaani/features/katha/data/repositories/reader_prefs_repository.dart';
import 'package:bhaktivaani/features/katha/domain/entities/bookmark.dart';
import 'package:bhaktivaani/features/katha/domain/entities/content_block.dart';
import 'package:bhaktivaani/features/katha/domain/entities/reader_prefs.dart';
import 'package:bhaktivaani/features/katha/domain/entities/reading_position.dart';
import 'package:bhaktivaani/features/katha/domain/entities/report.dart';
import 'package:bhaktivaani/features/katha/domain/entities/segment.dart';
import 'package:bhaktivaani/features/katha/domain/entities/story.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/get_katha_feed_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/get_katha_story_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/get_katha_universe_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/katha_bookmark_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/katha_reading_position_usecase.dart';
import 'package:bhaktivaani/features/katha/presentation/bloc/bookmark/katha_bookmark_bloc.dart';
import 'package:bhaktivaani/features/katha/presentation/bloc/bookmark/katha_bookmark_event.dart';
import 'package:bhaktivaani/features/katha/presentation/bloc/bookmark/katha_bookmark_state.dart';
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
  late FakeKathaRemoteDataSource remote;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repository = KathaRepositoryImpl(
      localDataSource: KathaLocalDataSourceImpl(),
      remoteDataSource: remote = FakeKathaRemoteDataSource(),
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

  group('lesson bookmarks', () {
    test('are stored and listed apart from scenes and stories', () async {
      final bloc = KathaBookmarkBloc(bookmarkUseCase: KathaBookmarkUseCase(repository));
      bloc.add(
        AddKathaBookmarkEvent(
          KathaBookmark(
            id: 'bm-lesson-s',
            type: KathaBookmarkType.lesson,
            storyId: _storyId,
            storyTitle: 'Story',
            universeId: 'u-ramayana',
            snippet: 'Unity wins.',
            createdAt: DateTime(2026, 12, 8),
          ),
        ),
      );
      final state = await bloc.stream.firstWhere((s) => s is KathaBookmarkLoaded)
          as KathaBookmarkLoaded;
      expect(state.lessonBookmarks.single.snippet, 'Unity wins.');
      expect(state.segmentBookmarks, isEmpty);
      expect(state.storyBookmarks, isEmpty);
      await bloc.close();
    });
  });

  group('problem reports', () {
    final now = DateTime.now().toUtc();
    KathaReport report(String id, {DateTime? at}) => KathaReport(
          id: id,
          storyId: _storyId,
          category: KathaReportCategory.translationIssue,
          description: 'typo',
          languageCode: 'gu',
          createdAt: at ?? now,
        );
    Future<List<KathaReport>> pending() =>
        KathaLocalDataSourceImpl().getPendingReports();

    test('are uploaded and leave the queue', () async {
      expect((await repository.submitReport(report('r1'))).isSuccess, isTrue);
      await repository.flushPendingReports();
      expect(remote.sentReports, [report('r1')]);
      expect(await pending(), isEmpty);
    });

    test('wait while offline and go out on the next flush', () async {
      remote.shouldThrow = true;
      expect((await repository.submitReport(report('r1'))).isSuccess, isTrue);
      await repository.submitReport(report('r2'));
      await repository.flushPendingReports();
      expect(await pending(), hasLength(2));

      remote.shouldThrow = false;
      await repository.flushPendingReports();
      expect(remote.sentReports.map((r) => r.id), ['r1', 'r2']);
      expect(await pending(), isEmpty);
    });

    test('that could not be sent for a month are dropped', () async {
      remote.shouldThrow = true;
      await repository.submitReport(
        report('old', at: now.subtract(const Duration(days: 31))),
      );
      await repository.submitReport(report('new'));
      await repository.flushPendingReports();
      expect((await pending()).map((r) => r.id), ['new']);
    });
  });

  group('story fields', () {
    test('survive the offline cache', () {
      final story = KathaStory.fromJson({
        'id': 's',
        'nextStoryId': 'n',
        'readingMinutes': 4,
        'availableLanguages': ['gu', 'en'],
        'hasNarration': true,
        'betaalRiddleEn': 'Who is the father?',
        'betaalRiddleGu': null,
        'vikramVerdictEn': 'The elder.',
        'betaalOptions': {
          'en': ['a', 'b', 'c'],
          'answerIndex': 1,
        },
        'fidelityNotes': {'moral_lesson': 'Unity wins.'},
      });
      expect(story.betaalRiddle, {'en': 'Who is the father?'});
      expect(story.nextStoryId, 'n');
      expect(KathaStory.fromJson(story.toJson()), story);
    });
  });

  group('content blocks', () {
    test('dialogue, moral and verse keep their type and speaker', () {
      for (final name in ['quote', 'dialogue', 'moral', 'verse']) {
        final block = KathaContentBlock.fromJson({
          'id': 'b',
          'type': name,
          'text': 't',
          if (name == 'dialogue') 'speaker': 'Lion',
        });
        expect(block.type.name, name);
        expect(block.type.isCallout, isTrue);
        // Round-trips through the offline cache.
        expect(KathaContentBlock.fromJson(block.toJson()), block);
      }
    });
  });

  group('segment cache', () {
    KathaSegment segment(String lang, String text) => KathaSegment.fromJson({
          'id': 's1',
          'storyId': _storyId,
          'canonicalSegmentKey': 'k',
          'lang': lang,
          'blocks': [
            {'id': 'b', 'type': 'paragraph', 'text': text},
          ],
        });

    test('each language keeps its own copy', () async {
      final cache = KathaLocalDataSourceImpl();
      await cache.cacheSegments(_storyId, [segment('gu', 'ગુ')], languageCode: 'gu');
      await cache.cacheSegments(_storyId, [segment('hi', 'हि')], languageCode: 'hi');

      Future<String?> read(String lang) async {
        final list = await cache.getCachedSegments(_storyId, languageCode: lang);
        return list?.single.getBlocksForLanguage(lang).single.text;
      }

      expect(await read('gu'), 'ગુ');
      expect(await read('hi'), 'हि');
      // Never downloaded: any cached language beats an error offline.
      expect(await read('en'), 'ગુ');
    });

    test('fallback blocks are filed under the language served', () {
      final served = KathaSegment.fromJson({
        'id': 's1',
        'lang': 'hi',
        'servedLang': 'gu',
        'blocks': [
          {'id': 'b', 'type': 'paragraph', 'text': 'ગુ'},
        ],
      });
      expect(served.localizedBlocks.keys, ['gu']);
    });
  });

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

  group('finishing a story', () {
    test('only reaching the end of the story marks it finished', () async {
      final bloc = buildBloc();
      final loaded = await open(bloc);
      bloc.add(UpdateVisibleSegmentEvent(loaded.segments.length - 1));
      await pumpEventQueue();
      expect((await savedPosition()).isFinished, isFalse);

      bloc.add(const CompleteStoryReaderEvent());
      await pumpEventQueue();
      expect((await savedPosition()).isFinished, isTrue);

      // Reading it again does not undo that.
      bloc.add(const UpdateVisibleSegmentEvent(0));
      await pumpEventQueue();
      final position = await savedPosition();
      expect(position.isFinished, isTrue);
      expect(position.segmentIndex, 0);
      await bloc.close();
    });
  });

  group('changing language', () {
    test('without a connection the language being read stays', () async {
      final bloc = buildBloc();
      final loaded = await open(bloc);
      // A language whose text has not been loaded or saved.
      final stripped = loaded.segments
          .map((s) => KathaSegment.fromJson({
                ...s.toJson(),
                'localizedBlocks': {'gu': s.toJson()['localizedBlocks']['gu']},
              }))
          .toList();
      bloc.emit(loaded.copyWith(segments: stripped));
      // Nothing saved on the phone, and no connection.
      await (await SharedPreferences.getInstance()).clear();
      remote.shouldThrow = true;

      final states = <KathaReaderState>[];
      final sub = bloc.stream.listen(states.add);
      bloc.add(const ChangeReaderLanguageEvent('hi'));
      await pumpEventQueue();
      await sub.cancel();

      final last = states.last as KathaReaderLoaded;
      expect(last.activeLanguage, 'gu');
      expect(last.unavailableLanguage, 'hi');
      await bloc.close();
    });
  });
}
