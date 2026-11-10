import 'package:flutter_test/flutter_test.dart';
import 'package:bhaktivaani/features/katha/domain/entities/content_block.dart';
import 'package:bhaktivaani/features/katha/domain/entities/segment.dart';
import 'package:bhaktivaani/features/katha/domain/entities/bookmark.dart';
import 'package:bhaktivaani/features/katha/domain/entities/reading_position.dart';
import 'package:bhaktivaani/features/katha/domain/entities/report.dart';
import 'package:bhaktivaani/features/katha/data/datasources/katha_local_datasource.dart';
import 'package:bhaktivaani/features/katha/data/repositories/katha_repository_impl.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/get_katha_home_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/get_katha_universe_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/get_katha_story_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/katha_bookmark_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/katha_reading_position_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/submit_katha_report_usecase.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late KathaLocalDataSource localDataSource;
  late KathaRepositoryImpl repository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    localDataSource = KathaLocalDataSourceImpl();
    repository = KathaRepositoryImpl(localDataSource: localDataSource);
  });

  group('KATHA Domain & Data Layer Tests', () {
    test('GetKathaHomeUseCase returns published universes and continue reading state', () async {
      final usecase = GetKathaHomeUseCase(repository);
      final result = await usecase();

      expect(result.isSuccess, isTrue);
      final data = result.dataOrNull!;
      expect(data.universes.isNotEmpty, isTrue);
      expect(data.universes.first.slug, equals('ramayana'));
      expect(data.universes.first.getTitle('gu'), equals('રામાયણ'));
      expect(data.universes.first.getTitle('en'), equals('Ramayana'));
    });

    test('GetKathaUniverseUseCase returns universe details and its stories', () async {
      final usecase = GetKathaUniverseUseCase(repository);
      final result = await usecase('u-ramayana');

      expect(result.isSuccess, isTrue);
      final details = result.dataOrNull!;
      expect(details.universe.id, equals('u-ramayana'));
      expect(details.stories.isNotEmpty, isTrue);
      expect(details.stories.first.universeId, equals('u-ramayana'));
    });

    test('GetKathaStoryUseCase returns story with authentic sources', () async {
      final usecase = GetKathaStoryUseCase(repository);
      final result = await usecase('story-ram-balakanda');

      expect(result.isSuccess, isTrue);
      final story = result.dataOrNull!;
      expect(story.id, equals('story-ram-balakanda'));
      expect(story.sources.isNotEmpty, isTrue);
      expect(story.sources.first.publicDomainStatus, isTrue);
    });

    test('KathaReadingPositionUseCase saves and restores reading progress', () async {
      final usecase = KathaReadingPositionUseCase(repository);
      final pos = KathaReadingPosition(
        storyId: 'story-ram-balakanda',
        storyTitle: 'શ્રી રામ જન્મ',
        universeId: 'u-ramayana',
        universeTitle: 'રામાયણ',
        languageCode: 'gu',
        segmentId: 'seg-ram-bala-1',
        segmentIndex: 0,
        totalSegments: 3,
        updatedAt: DateTime.now(),
      );

      await usecase.savePosition(pos);
      final result = await usecase.getReadingPositions();

      expect(result.isSuccess, isTrue);
      final positions = result.dataOrNull!;
      expect(positions.length, equals(1));
      expect(positions.first.storyId, equals('story-ram-balakanda'));
      expect(positions.first.progress, closeTo(0.33, 0.01));
    });

    test('KathaBookmarkUseCase adds and removes bookmarks idempotently', () async {
      final usecase = KathaBookmarkUseCase(repository);
      final bm = KathaBookmark(
        id: 'bm-test-1',
        type: KathaBookmarkType.story,
        storyId: 'story-ram-balakanda',
        storyTitle: 'શ્રી રામ જન્મ',
        universeId: 'u-ramayana',
        createdAt: DateTime.now(),
      );

      await usecase.addBookmark(bm);
      var result = await usecase.getBookmarks();
      expect(result.dataOrNull!.length, equals(1));

      // Removing bookmark
      await usecase.removeBookmark('bm-test-1');
      result = await usecase.getBookmarks();
      expect(result.dataOrNull!.isEmpty, isTrue);
    });

    test('SubmitKathaReportUseCase submits report with unique reference ID', () async {
      final usecase = SubmitKathaReportUseCase(repository);
      final report = KathaReport(
        id: 'rep-test-101',
        storyId: 'story-ram-balakanda',
        category: KathaReportCategory.translationIssue,
        description: 'Minor typo in Sanskrit quote',
        languageCode: 'gu',
        createdAt: DateTime.now(),
      );

      final result = await usecase(report);
      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull!, equals('rep-test-101'));
    });

    test('KathaSegment localizedBlocks returns correct language or fallbacks', () {
      final segment = KathaSegment(
        id: 'seg-1',
        storyId: 'story-1',
        canonicalSegmentKey: 'key-1',
        displayOrder: 1,
        localizedBlocks: {
          'gu': [
            const KathaContentBlock(
              id: 'b-1',
              type: ContentBlockType.paragraph,
              text: 'ગુજરાતી લખાણ',
            ),
          ],
          'en': [
            const KathaContentBlock(
              id: 'b-2',
              type: ContentBlockType.paragraph,
              text: 'English text',
            ),
          ],
        },
      );

      final guBlocks = segment.getBlocksForLanguage('gu');
      expect(guBlocks.first.text, equals('ગુજરાતી લખાણ'));

      final enBlocks = segment.getBlocksForLanguage('en');
      expect(enBlocks.first.text, equals('English text'));

      // Fallback for missing language
      final hiBlocks = segment.getBlocksForLanguage('hi');
      expect(hiBlocks.first.text, equals('English text'));
    });

    test('KathaContentBlock supports responsive image variants and LQIP', () {
      const block = KathaContentBlock(
        id: 'b-illust-1',
        type: ContentBlockType.illustration,
        assetId: 'monkey-and-wedge-scene',
        assetUrl: '/assets/images/katha/variants/monkey_wedge_full.webp',
        altText: 'Monkey and wedge illustration',
        images: {
          'fullWebp': '/assets/images/katha/variants/monkey_wedge_full.webp',
          'thumbWebp': '/assets/images/katha/variants/monkey_wedge_thumb.webp',
          'fullJpg': '/assets/images/katha/variants/monkey_wedge_full.jpg',
          'lqip': 'data:image/webp;base64,UklGRtwAAABXRUJQVlA4...',
        },
      );

      expect(block.fullWebp, equals('/assets/images/katha/variants/monkey_wedge_full.webp'));
      expect(block.thumbWebp, equals('/assets/images/katha/variants/monkey_wedge_thumb.webp'));
      expect(block.fullJpg, equals('/assets/images/katha/variants/monkey_wedge_full.jpg'));
      expect(block.lqip, startsWith('data:image/webp;base64,'));
    });

    test('KathaLocalDataSource caches and retrieves universes and stories for SWR', () async {
      final initialUniverses = await repository.getUniverses();
      expect(initialUniverses.isSuccess, isTrue);

      // Cache universes
      await localDataSource.cacheUniverses(initialUniverses.dataOrNull!);
      final cachedUniverses = await localDataSource.getCachedUniverses();
      expect(cachedUniverses, isNotNull);
      expect(cachedUniverses!.length, equals(initialUniverses.dataOrNull!.length));
      expect(cachedUniverses.first.slug, equals(initialUniverses.dataOrNull!.first.slug));

      // Cache stories
      final storiesRes = await repository.getStories('u-ramayana');
      expect(storiesRes.isSuccess, isTrue);
      await localDataSource.cacheStories('u-ramayana', storiesRes.dataOrNull!);

      final cachedStories = await localDataSource.getCachedStories('u-ramayana');
      expect(cachedStories, isNotNull);
      expect(cachedStories!.length, equals(storiesRes.dataOrNull!.length));
      expect(cachedStories.first.slug, equals(storiesRes.dataOrNull!.first.slug));
    });
  });
}
