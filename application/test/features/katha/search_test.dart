import 'package:bhaktivaani/core/utils/indic_transliterator.dart';
import 'package:bhaktivaani/core/widgets/figma_scaffold.dart';
import 'package:bhaktivaani/features/katha/domain/entities/search_results.dart';
import 'package:bhaktivaani/features/katha/presentation/pages/katha_search_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'discover_fixtures.dart';
import 'story_fixtures.dart';

/// Finds the jackal story under either spelling, with a line and a lesson.
class SearchRemote extends ShelfRemote {
  final asked = <String>[];

  @override
  Future<KathaSearchResults> search(String query, {String? lang}) async {
    asked.add(query);
    if (query == 'nothing') return const KathaSearchResults();
    return KathaSearchResults(
      stories: [shelf[0], shelf[3]],
      quotes: [
        KathaQuote(
          storyId: shelf[0].id,
          segmentId: 's3',
          sceneNumber: 3,
          text: 'Every lion knew the voice of a $query.',
        ),
        KathaQuote(
          storyId: shelf[3].id,
          segmentId: 's9',
          isLesson: true,
          text: 'A clever plan from a $query can do what strength cannot.',
        ),
      ],
      sceneMatches: {shelf[3].id: 2},
    );
  }
}

void main() {
  late SearchRemote remote;
  late List<String> opened;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    remote = SearchRemote();
    opened = [];
  });

  Future<void> pump(WidgetTester tester, String query, [String language = 'en']) {
    final repository = fixtureRepository(remote);
    return pumpShell(
      tester,
      KathaSearchPage(showAppBar: false, initialQuery: query, repository: repository),
      repository: repository,
      languageCode: language,
      tabPath: '/katha/search',
      opened: opened,
    );
  }

  for (final (language, query) in [('en', 'jackal'), ('gu', 'શિયાળ'), ('hi', 'सियार')]) {
    testWidgets('search matches the golden ($language)', (tester) async {
      await pump(tester, query, language);
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(FigmaScaffold),
        matchesGoldenFile('goldens/search_$language.png'),
      );
    });
  }

  testWidgets('also searches the other script', (tester) async {
    await pump(tester, 'શિયાળ');
    expect(remote.asked, ['શિયાળ', 'शियाळ']);
    expect(find.text('Also matching शियाळ'), findsOneWidget);
  });

  testWidgets('filters by type and opens a line at its scene', (tester) async {
    await pump(tester, 'jackal');
    expect(find.text('All · 4'), findsOneWidget);
    expect(find.textContaining('in title'), findsOneWidget);
    expect(find.textContaining('in scene 2'), findsOneWidget);

    await tester.tap(find.text('Lines · 2'));
    await tester.pump();
    expect(find.text('Stories'), findsNothing);

    await tester.tap(find.textContaining('Every lion', findRichText: true));
    await tester.pump(const Duration(milliseconds: 400));
    expect(opened.last, '/katha/story/${shelf[0].id}/read?segment=s3');
  });

  testWidgets('says when nothing matches, and clears', (tester) async {
    await pump(tester, 'nothing');
    expect(find.text('Nothing matches “nothing”.'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    expect(find.textContaining('Nothing matches'), findsNothing);
  });

  test('respells between Gujarati and Devanagari only', () {
    expect(IndicTransliterator.otherSpellings('सियार'), ['સિયાર']);
    expect(IndicTransliterator.otherSpellings('jackal'), isEmpty);
  });

  test('marks every match', () {
    final spans = highlightMatches('Jackal and jackal', ['jackal']);
    expect(
      [for (final s in spans) if (s.style?.backgroundColor != null) s.text],
      ['Jackal', 'jackal'],
    );
    expect(spans, everyElement(isA<TextSpan>()));
  });
}
