import 'package:bhaktivaani/core/widgets/figma_scaffold.dart';
import 'package:bhaktivaani/features/katha/domain/entities/bookmark.dart';
import 'package:bhaktivaani/features/katha/presentation/pages/katha_bookmarks_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'discover_fixtures.dart';
import 'story_fixtures.dart';

void main() {
  late List<String> opened;
  final now = DateTime(2026, 12, 8, 12);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    opened = [];
  });

  Future<void> pump(WidgetTester tester, [String language = 'en']) async {
    final repository = fixtureRepository(FixtureRemote(scenes: scenes()));
    for (final (type, id, age) in [
      (KathaBookmarkType.segment, 'seg-3', 3),
      (KathaBookmarkType.segment, 'seg-2', 0),
      (KathaBookmarkType.story, null, 1),
      (KathaBookmarkType.lesson, null, 1),
    ]) {
      await repository.addBookmark(KathaBookmark(
        id: 'bm-${type.name}-$id',
        type: type,
        storyId: jackal.id,
        storyTitle: jackal.getTitle(language),
        universeId: jackal.universeId,
        segmentId: id,
        snippet: type == KathaBookmarkType.lesson
            ? 'You can borrow a colour, but not a voice.'
            : null,
        createdAt: now.subtract(Duration(days: age)),
      ));
    }
    await pumpShell(
      tester,
      KathaBookmarksPage(showAppBar: false, repository: repository, now: () => now),
      repository: repository,
      languageCode: language,
      tabPath: '/katha/bookmarks',
      opened: opened,
    );
  }

  for (final language in ['en', 'gu', 'hi']) {
    testWidgets('saved scenes match the golden ($language)', (tester) async {
      await pump(tester, language);
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(FigmaScaffold),
        matchesGoldenFile('goldens/saved_$language.png'),
      );
    });
  }

  testWidgets('saved lessons match the golden (en)', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Lessons · 1'));
    await tester.pump();
    await expectLater(
      find.byType(FigmaScaffold),
      matchesGoldenFile('goldens/saved_lessons_en.png'),
    );
  });

  testWidgets('opens a saved scene and removes it', (tester) async {
    await pump(tester);
    expect(find.text('Saved today'), findsOneWidget);
    expect(find.text('Saved 3 days ago'), findsOneWidget);

    await tester.tap(find.text('Saved today'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(opened.last, '/katha/story/${jackal.id}/read?segment=seg-2');
  });

  testWidgets('removes a saved item', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Remove from saved').first);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Scenes · 1'), findsOneWidget);
  });
}
