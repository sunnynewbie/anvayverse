import 'package:bhaktivaani/features/katha/domain/entities/story.dart';
import 'package:bhaktivaani/features/katha/presentation/pages/katha_story_cover_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'discover_fixtures.dart';
import 'story_fixtures.dart';

final narratedJackal = KathaStory.fromJson({
  'id': jackal.id,
  'universeId': 'u-panchatantra',
  'titleEn': 'The Blue Jackal',
  'titleGu': 'વાદળી શિયાળ',
  'titleHi': 'नीला सियार',
  'introductionEn': 'A hungry jackal falls into a dyer’s vat and walks out bright blue.',
  'introductionGu': 'એક ભૂખ્યો શિયાળ રંગારાના કુંડામાં પડે છે અને વાદળી થઈને નીકળે છે.',
  'introductionHi': 'एक भूखा सियार रंगरेज़ के कुंड में गिरता है और नीला होकर निकलता है।',
  'displayOrder': 1,
  'totalSegments': 3,
  'readingMinutes': 5,
  'availableLanguages': ['gu', 'hi', 'en'],
  'hasNarration': true,
});

void main() {
  late List<String> opened;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    opened = [];
  });

  Future<void> pump(
    WidgetTester tester, {
    String language = 'en',
  }) {
    final repository = fixtureRepository(
      FixtureRemote(story: narratedJackal, scenes: scenes(narrated: true)),
    );
    return pumpShell(
      tester,
      KathaStoryCoverPage(storyId: jackal.id, repository: repository),
      repository: repository,
      languageCode: language,
      opened: opened,
    );
  }

  for (final language in ['en', 'gu', 'hi']) {
    testWidgets('cover matches the golden ($language)', (tester) async {
      await pump(tester, language: language);
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(KathaStoryCoverPage),
        matchesGoldenFile('goldens/cover_$language.png'),
      );
    });
  }

  testWidgets('saves and unsaves the story', (tester) async {
    await pump(tester);
    await tester.tap(find.bySemanticsLabel('Save story'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.bySemanticsLabel('Remove saved story'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Remove saved story'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.bySemanticsLabel('Save story'), findsOneWidget);
  });

  testWidgets('opens the reader', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Begin reading'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(opened.last, '/katha/story/${jackal.id}/read');
  });

  testWidgets('listens to the whole story', (tester) async {
    await pump(tester);
    await tester.tap(find.bySemanticsLabel('Listen to the whole story'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(opened.last, '/katha/story/${jackal.id}/read?listen=1');
  });
}
