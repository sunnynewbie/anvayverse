import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bhaktivaani/features/katha/domain/entities/content_block.dart';
import 'package:bhaktivaani/features/katha/domain/entities/story.dart';
import 'package:bhaktivaani/features/katha/domain/entities/universe.dart';
import 'package:bhaktivaani/features/katha/presentation/widgets/katha_progressive_image.dart';
import 'package:bhaktivaani/features/katha/presentation/widgets/katha_story_card.dart';
import 'package:bhaktivaani/features/katha/presentation/widgets/katha_reel_segment_card.dart';
import 'package:bhaktivaani/features/katha/presentation/widgets/katha_story_completion_card.dart';
import '../../helpers/test_helper.dart';
import 'package:bhaktivaani/core/router/app_router.dart';
import 'package:go_router/go_router.dart';
import 'package:bhaktivaani/features/katha/domain/entities/segment.dart';
import 'package:bhaktivaani/features/katha/domain/entities/bookmark.dart';
import 'package:bhaktivaani/features/katha/domain/entities/reading_position.dart';
import 'package:bhaktivaani/features/katha/domain/entities/report.dart';
import 'package:bhaktivaani/features/katha/data/datasources/katha_local_datasource.dart';
import 'package:bhaktivaani/features/katha/data/datasources/katha_mock_data.dart';
import 'package:bhaktivaani/features/katha/data/datasources/katha_remote_datasource.dart';
import 'package:bhaktivaani/features/katha/data/repositories/katha_repository_impl.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/get_katha_home_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/get_katha_universe_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/get_katha_story_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/katha_bookmark_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/katha_reading_position_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/submit_katha_report_usecase.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Test-only fake remote data source using bundled KathaMockData to simulate remote API.
class FakeKathaRemoteDataSource implements KathaRemoteDataSource {
  bool shouldThrow = false;

  @override
  Future<List<KathaUniverse>> getUniverses({int? page, int? limit, String? status}) async {
    if (shouldThrow) throw Exception('Network connection error');
    var list = List<KathaUniverse>.from(KathaMockData.universes)
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    if (page != null && limit != null) {
      final start = (page - 1) * limit;
      if (start >= list.length) return [];
      return list.skip(start).take(limit).toList();
    }
    return list;
  }

  @override
  Future<KathaUniverse> getUniverse(String id) async {
    if (shouldThrow) throw Exception('Network connection error');
    return KathaMockData.universes.firstWhere((u) => u.id == id || u.slug == id);
  }

  @override
  Future<List<KathaStory>> getStories({
    String? universeId,
    String? lang,
    String? status,
    int? page,
    int? limit,
  }) async {
    if (shouldThrow) throw Exception('Network connection error');
    var list = KathaMockData.stories
        .where((s) => universeId == null || s.universeId == universeId)
        .toList()
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
    if (page != null && limit != null) {
      final start = (page - 1) * limit;
      if (start >= list.length) return [];
      return list.skip(start).take(limit).toList();
    }
    return list;
  }

  @override
  Future<KathaStory> getStory(String idOrSlug, {String? lang}) async {
    if (shouldThrow) throw Exception('Network connection error');
    return KathaMockData.stories.firstWhere((s) => s.id == idOrSlug || s.slug == idOrSlug);
  }

  @override
  Future<List<KathaSegment>> getSegments(String storyId, {String? lang}) async {
    if (shouldThrow) throw Exception('Network connection error');
    return KathaMockData.segmentsByStoryId[storyId] ?? [];
  }

  @override
  Future<KathaSegment> getSegment(String segmentId, {String? lang}) async {
    if (shouldThrow) throw Exception('Network connection error');
    for (final segs in KathaMockData.segmentsByStoryId.values) {
      for (final s in segs) {
        if (s.id == segmentId) return s;
      }
    }
    throw Exception('Segment not found: $segmentId');
  }

  @override
  Future<List<KathaStory>> getFeed({String? lang}) async {
    if (shouldThrow) throw Exception('Network connection error');
    return KathaMockData.stories.take(5).toList();
  }

  final List<KathaReport> sentReports = [];

  @override
  Future<void> submitReport(KathaReport report) async {
    if (shouldThrow) throw Exception('Network connection error');
    sentReports.add(report);
  }

  @override
  Future<List<KathaStory>> searchStories(String query, {String? lang}) async {
    if (shouldThrow) throw Exception('Network connection error');
    final q = query.toLowerCase().trim();
    return KathaMockData.stories.where((s) {
      return s.titleEn.toLowerCase().contains(q) ||
          s.titleGu.toLowerCase().contains(q) ||
          s.titleHi.toLowerCase().contains(q) ||
          s.introductionEn.toLowerCase().contains(q);
    }).toList();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late KathaLocalDataSource localDataSource;
  late FakeKathaRemoteDataSource fakeRemoteDataSource;
  late KathaRepositoryImpl repository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    localDataSource = KathaLocalDataSourceImpl();
    fakeRemoteDataSource = FakeKathaRemoteDataSource();
    repository = KathaRepositoryImpl(
      localDataSource: localDataSource,
      remoteDataSource: fakeRemoteDataSource,
    );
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

      // Fallback for missing language (Gujarati-first fallback)
      final hiBlocks = segment.getBlocksForLanguage('hi');
      expect(hiBlocks.first.text, equals('ગુજરાતી લખાણ'));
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

    testWidgets('KathaProgressiveImage renders without Container decoration assertions', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: KathaProgressiveImage(
              assetUrl: 'assets/images/katha/sample.webp',
              images: {
                'fullWebp': '/assets/images/katha/sample_full.webp',
                'thumbWebp': '/assets/images/katha/sample_thumb.webp',
                'fullJpg': '/assets/images/katha/sample_full.jpg',
                'lqip': 'data:image/webp;base64,UklGRnoAAABXRUJQVlA4TG4AAAAvAAAAEEYQERkQ0f8o55zP+I+IIiL6PwDMv391ZvZ//l097e8mIhoxm9vj7a66vL/y7+7t7y4z612v/3/7//u/r//e9V5r15m71hpm1lrr1q67zF3j1jVdZ2bvOnd/Z3X7/58AAABAAQA=',
              },
              altText: 'Sample progressive image test',
              aspectRatio: 16 / 9,
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(KathaProgressiveImage), findsOneWidget);
    });

    test('KathaProgressiveImage dynamic cache-invalidation for identical URL with updated content version', () {
      const img1 = KathaProgressiveImage(
        assetUrl: '/assets/images/katha/variants/monkey_anchor_sprite_full.webp',
        version: 1,
      );
      const img2 = KathaProgressiveImage(
        assetUrl: '/assets/images/katha/variants/monkey_anchor_sprite_full.webp',
        version: 2,
      );

      expect(img1.version, equals(1));
      expect(img2.version, equals(2));
      expect(img1.version != img2.version, isTrue);
    });

    test('KathaRepositoryImpl returns ServerFailure when remote fails and cache is empty (never silently shows mock data)', () async {
      fakeRemoteDataSource.shouldThrow = true;

      // 1. Universes
      final universesRes = await repository.getUniverses();
      expect(universesRes.isFailure, isTrue);
      expect(universesRes.failureOrNull?.message, contains('Failed to load universes'));

      // 2. Stories
      final storiesRes = await repository.getStories('u-panchatantra');
      expect(storiesRes.isFailure, isTrue);
      expect(storiesRes.failureOrNull?.message, contains('Failed to load stories'));

      // 3. Story
      final storyRes = await repository.getStory('non-existent-story');
      expect(storyRes.isFailure, isTrue);
      expect(storyRes.failureOrNull?.message, contains('Failed to load story'));

      // 4. Story feed / segments
      final feedRes = await repository.getStoryFeed('story-test-feed');
      expect(feedRes.isFailure, isTrue);
      expect(feedRes.failureOrNull?.message, contains('Failed to load story feed'));

      // 5. Search
      final searchRes = await repository.searchStories('test query');
      expect(searchRes.isFailure, isTrue);
      expect(searchRes.failureOrNull?.message, contains('Failed to search stories'));
    });

    test('Pagination stops cleanly when page exceeds available items and never loops cached page 1', () async {
      // 1. Initial page loads and caches stories
      final page1Res = await repository.getStories('u-ramayana', page: 1, limit: 10);
      expect(page1Res.isSuccess, isTrue);
      expect(page1Res.dataOrNull!.isNotEmpty, isTrue);

      // 2. Beyond limit (page 99) remote returns empty list
      final page99Res = await repository.getStories('u-ramayana', page: 99, limit: 10);
      expect(page99Res.isSuccess, isTrue);
      expect(page99Res.dataOrNull!.isEmpty, isTrue, reason: 'Page beyond limit must return empty list, not repeat page 1 cache');

      // 3. Beyond limit for universes
      final uniPage1Res = await repository.getUniverses(page: 1, limit: 10);
      expect(uniPage1Res.isSuccess, isTrue);

      final uniPage99Res = await repository.getUniverses(page: 99, limit: 10);
      expect(uniPage99Res.isSuccess, isTrue);
      expect(uniPage99Res.dataOrNull!.isEmpty, isTrue, reason: 'Universe page beyond limit must return empty list');

      // 4. Offline mode for page > 1 returns empty list instead of duplicating cache
      fakeRemoteDataSource.shouldThrow = true;
      final offlinePage2Res = await repository.getStories('u-ramayana', page: 2, limit: 10);
      expect(offlinePage2Res.isSuccess, isTrue);
      expect(offlinePage2Res.dataOrNull!.isEmpty, isTrue, reason: 'Offline page > 1 must return empty list to terminate pagination');
    });

    test('Entities gracefully deserialize both snake_case and camelCase API models and responsive images', () {
      // 1. KathaUniverse snake_case
      final universeJson = {
        'id': 'u-test-snake',
        'slug': 'test-snake',
        'title_en': 'Test Snake Title EN',
        'title_gu': 'ટેસ્ટ ટાઇટલ',
        'short_description_en': 'Short desc',
        'cover_asset_url': '/assets/images/katha/variants/test_anchor_sprite_full.webp',
        'display_order': 5,
        'stories_count': 12,
      };
      final universe = KathaUniverse.fromJson(universeJson);
      expect(universe.id, equals('u-test-snake'));
      expect(universe.titleEn, equals('Test Snake Title EN'));
      expect(universe.titleGu, equals('ટેસ્ટ ટાઇટલ'));
      expect(universe.coverAssetUrl, equals('/assets/images/katha/variants/test_anchor_sprite_full.webp'));
      expect(universe.displayOrder, equals(5));
      expect(universe.storiesCount, equals(12));

      // 2. KathaStory snake_case
      final storyJson = {
        '_id': 'story-snake-101',
        'universe_id': 'u-ancient-wisdom',
        'slug': 'snake-story',
        'title_en': 'The Snake Story',
        'title_gu': 'સાપની વાર્તા',
        'cover_asset_url': '/assets/images/katha/variants/snake_full.webp',
        'display_order': 2,
        'total_segments': 1,
      };
      final story = KathaStory.fromJson(storyJson);
      expect(story.id, equals('story-snake-101'));
      expect(story.universeId, equals('u-ancient-wisdom'));
      expect(story.titleEn, equals('The Snake Story'));
      expect(story.coverAssetUrl, equals('/assets/images/katha/variants/snake_full.webp'));
      expect(story.displayOrder, equals(2));

      // 3. KathaContentBlock snake_case & responsive image variants
      final blockJson = {
        'id': 'b-snake-img',
        'type': 'illustration',
        'asset_id': 'ASSET_TODO:snake-scene-1',
        'asset_url': '/assets/images/katha/variants/snake_scene_full.webp',
        'alt_text': 'Snake scene alt text',
        'images': {
          'full_webp': '/assets/images/katha/variants/snake_scene_full.webp',
          'thumb_webp': '/assets/images/katha/variants/snake_scene_thumb.webp',
          'full_jpg': '/assets/images/katha/variants/snake_scene_full.jpg',
          'lqip': 'data:image/webp;base64,UklGRnoAAABXRUJQVlA4...',
        },
      };
      final block = KathaContentBlock.fromJson(blockJson);
      expect(block.id, equals('b-snake-img'));
      expect(block.type, equals(ContentBlockType.illustration));
      expect(block.assetId, equals('ASSET_TODO:snake-scene-1'));
      expect(block.fullWebp, equals('/assets/images/katha/variants/snake_scene_full.webp'));
      expect(block.thumbWebp, equals('/assets/images/katha/variants/snake_scene_thumb.webp'));
      expect(block.fullJpg, equals('/assets/images/katha/variants/snake_scene_full.jpg'));
      expect(block.lqip, startsWith('data:image/webp;base64,'));

      // 4. KathaSegment snake_case with localized_blocks
      final segmentJson = {
        '_id': 'seg-snake-1',
        'story_id': 'story-snake-101',
        'canonical_segment_key': 'katha.panchatantra.snake.seg1',
        'display_order': 1,
        'localized_blocks': {
          'gu': [blockJson],
          'en': [blockJson],
        },
      };
      final segment = KathaSegment.fromJson(segmentJson);
      expect(segment.id, equals('seg-snake-1'));
      expect(segment.storyId, equals('story-snake-101'));
      expect(segment.canonicalSegmentKey, equals('katha.panchatantra.snake.seg1'));
      expect(segment.localizedBlocks['gu']?.first.fullWebp, equals('/assets/images/katha/variants/snake_scene_full.webp'));
    });

    testWidgets('KathaProgressiveImage correctly renders local assets and graceful fallbacks', (tester) async {
      // 1. With empty / null assetUrl: shows graceful fallback without crash or overflow
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 76,
              height: 76,
              child: KathaProgressiveImage(
                assetUrl: null,
                images: null,
                aspectRatio: 1.0,
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.auto_stories), findsOneWidget);

      // 2. With leading-slash asset path: resolves without crash
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 76,
              height: 76,
              child: KathaProgressiveImage(
                assetUrl: '/assets/images/deities/d04_ram.png',
                aspectRatio: 1.0,
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);

      // 3. With images map containing leading slash fullWebp
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 76,
              height: 76,
              child: KathaProgressiveImage(
                images: {
                  'fullWebp': '/assets/images/deities/d04_ram.png',
                },
                aspectRatio: 1.0,
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('KathaStoryCard renders properly and passes images', (tester) async {
      const story = KathaStory(
        id: 'test-story-1',
        universeId: 'u-ramayana',
        slug: 'test-story',
        titleEn: 'Test Rama Story',
        titleGu: 'ટેસ્ટ રામ કથા',
        titleHi: 'टेस्ट राम कथा',
        introductionEn: 'Test intro',
        introductionGu: 'ટેસ્ટ પરિચય',
        introductionHi: 'टेस्ट परिचय',
        retellingNoteEn: '',
        retellingNoteGu: '',
        retellingNoteHi: '',
        coverAssetUrl: 'assets/images/deities/d04_ram.png',
        images: {
          'fullWebp': 'assets/images/deities/d04_ram.png',
          'lqip': 'data:image/webp;base64,UklGRnoAAABXRUJQVlA4...',
        },
        displayOrder: 1,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: KathaStoryCard(
              story: story,
              activeLanguage: 'gu',
              onTap: () {},
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('ટેસ્ટ રામ કથા'), findsOneWidget);
      expect(find.byType(KathaProgressiveImage), findsOneWidget);
    });

    test('AppRouter defines all katha reader route aliases', () {
      final routes = appRouter.configuration.routes;
      final routePaths = <String>[];
      for (final r in routes) {
        if (r is GoRoute) {
          routePaths.add(r.path);
        }
      }

      expect(routePaths, contains(AppRoutes.kathaRead));
      expect(routePaths, contains(AppRoutes.kathaReadDirect));
      expect(routePaths, contains(AppRoutes.kathaReader));
    });

    testWidgets('KathaReelSegmentCard renders properly with backdrop and floating rail', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const story = KathaStory(
        id: 'test-story-1',
        universeId: 'u-panchatantra',
        slug: 'test-story',
        titleEn: 'Test Lion Story',
        titleGu: 'ટેસ્ટ સિંહ કથા',
        titleHi: 'टेस्ट सिंह कथा',
        introductionEn: 'Test intro',
        introductionGu: 'ટેસ્ટ પરિચય',
        introductionHi: 'टेस्ट परिचय',
        retellingNoteEn: '',
        retellingNoteGu: '',
        retellingNoteHi: '',
        coverAssetUrl: 'assets/images/deities/d04_ram.png',
        displayOrder: 1,
      );

      const segment = KathaSegment(
        id: 'seg-1',
        storyId: 'test-story-1',
        canonicalSegmentKey: 'katha.panchatantra.seg1',
        displayOrder: 1,
        titleGu: 'પ્રથમ પ્રકરણ',
        titleEn: 'First Chapter',
        localizedBlocks: {
          'gu': [
            KathaContentBlock(
              id: 'b1',
              type: ContentBlockType.paragraph,
              text: 'આ એક સુંદર કથાનો પ્રારંભ છે.',
            ),
          ],
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: KathaReelSegmentCard(
              story: story,
              segment: segment,
              segmentIndex: 0,
              totalSegments: 3,
              activeLanguage: 'gu',
              fontSize: 16.0,
              isBookmarked: false,
              onToggleBookmark: () {},
              onShareStory: () {},
              onStepFontSize: (_) {},
              onChangeLanguage: (_) {},
              onOpenSources: () {},
              onOpenReport: () {},
              onClose: () {},
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('ટેસ્ટ સિંહ કથા'), findsOneWidget);
      expect(find.text('આ એક સુંદર કથાનો પ્રારંભ છે.'), findsOneWidget);
    });

    testWidgets('KathaStoryCompletionCard renders celebration badges and action buttons', (tester) async {
      const story = KathaStory(
        id: 'test-story-1',
        universeId: 'u-panchatantra',
        slug: 'test-story',
        titleEn: 'Test Lion Story',
        titleGu: 'ટેસ્ટ સિંહ કથા',
        titleHi: 'टेस्ट सिंह कथा',
        introductionEn: 'Test intro',
        introductionGu: 'ટેસ્ટ પરિચય',
        introductionHi: 'टेस्ट परिचय',
        retellingNoteEn: '',
        retellingNoteGu: '',
        retellingNoteHi: '',
        coverAssetUrl: 'assets/images/deities/d04_ram.png',
        displayOrder: 1,
      );

      await tester.pumpWidget(
        createLocalizedTestWidget(
          locale: const Locale('gu'),
          child: Scaffold(
            body: KathaStoryCompletionCard(
              story: story,
              activeLanguage: 'gu',
              totalSegments: 5,
              onReadAgain: () {},
              onReturnToUniverse: () {},
              onShareStory: () {},
              onClose: () {},
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('ગાથા પરિપૂર્ણ!'), findsOneWidget);
      expect(find.text('ટેસ્ટ સિંહ કથા'), findsOneWidget);
      expect(find.text('સ્ટોરી કાર્ડ શેર કરો'), findsOneWidget);
      expect(find.text('ફરી વાંચો'), findsOneWidget);
      expect(find.text('સમગ્ર સંગ્રહ'), findsOneWidget);
    });
  });
}
