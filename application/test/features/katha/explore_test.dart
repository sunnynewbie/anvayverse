import 'package:bhaktivaani/core/widgets/figma_scaffold.dart';
import 'package:bhaktivaani/features/katha/presentation/pages/katha_explore_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'discover_fixtures.dart';
import 'story_fixtures.dart';

void main() {
  late List<String> opened;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    opened = [];
  });

  Future<void> pump(WidgetTester tester, [String language = 'en']) => pumpShell(
        tester,
        KathaExplorePage(showAppBar: false, today: () => DateTime(2026, 12, 8)),
        repository: fixtureRepository(ShelfRemote()),
        languageCode: language,
        tabPath: '/katha/explore',
        opened: opened,
      );

  for (final language in ['en', 'gu', 'hi']) {
    testWidgets('explore matches the golden ($language)', (tester) async {
      await pump(tester, language);
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(FigmaScaffold),
        matchesGoldenFile('goldens/explore_$language.png'),
      );
    });
  }

  testWidgets('opens a world and searches by lesson', (tester) async {
    await pump(tester);
    expect(find.text('STORY OF THE DAY'), findsOneWidget);
    await tester.tap(find.text('Friendship'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(opened.last, '/katha/search?q=Friendship');
  });

  test('the pick of the day moves on each day', () {
    const items = ['a', 'b', 'c'];
    final first = pickOfDay(items, DateTime(2026, 12, 8, 1));
    expect(pickOfDay(items, DateTime(2026, 12, 8, 23)), first);
    expect(pickOfDay(items, DateTime(2026, 12, 9)), isNot(first));
  });
}
