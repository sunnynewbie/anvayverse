import 'package:bhaktivaani/features/katha/domain/entities/story.dart';
import 'package:bhaktivaani/features/katha/presentation/pages/katha_sources_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'discover_fixtures.dart';
import 'story_fixtures.dart';

final sourced = KathaStory.fromJson({
  'id': jackal.id,
  'universeId': 'u-panchatantra',
  'titleEn': 'The Blue Jackal',
  'titleGu': 'વાદળી શિયાળ',
  'titleHi': 'नीला सियार',
  'retellingNoteEn': 'The ending is gentler than in the source.',
  'retellingNoteGu': 'અંત મૂળ કરતાં હળવો રાખ્યો છે.',
  'retellingNoteHi': 'अंत मूल से हल्का रखा गया है।',
  'sources': [
    {
      'id': 'src-1',
      'work_title': 'The Panchatantra (Purnabhadra’s Recension of 1199 CE)',
      'translator': 'Arthur William Ryder',
      'edition': 'University of Chicago Press',
      'publication_year': 1925,
      'passage_reference': 'Mitrabheda (Book 1), Story 10',
      'public_domain_status': 'PUBLIC_DOMAIN_VERIFIED',
      'source_url': 'https://en.wikisource.org/wiki/The_Panchatantra',
    },
  ],
  'fidelityNotes': {
    'beats': [
      {'beat': 'The jackal tumbles into an indigo vat.', 'covered_in': ['p1']},
      {'beat': 'He cannot help howling back.', 'covered_in': ['p3', 'q1']},
    ],
  },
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
    bool general = false,
    List<Uri>? links,
  }) {
    final repository =
        fixtureRepository(FixtureRemote(story: sourced, scenes: scenes()));
    return pumpShell(
      tester,
      KathaSourcesPage(
        storyId: general ? null : sourced.id,
        repository: repository,
        openLink: (url) async {
          links?.add(url);
          return true;
        },
      ),
      repository: repository,
      languageCode: language,
      opened: opened,
    );
  }

  for (final language in ['en', 'gu', 'hi']) {
    testWidgets('sources match the golden ($language)', (tester) async {
      await pump(tester, language: language);
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(KathaSourcesPage),
        matchesGoldenFile('goldens/sources_$language.png'),
      );
    });
  }

  testWidgets('opens the source and the report form', (tester) async {
    final links = <Uri>[];
    await pump(tester, links: links);
    await tester.tap(find.text('Read the source on Wikisource'));
    await tester.pump();
    expect(links.single.host, 'en.wikisource.org');

    await tester.ensureVisible(find.text('Report something wrong'));
    await tester.tap(find.text('Report something wrong'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(opened.last, '/katha/report?storyId=${sourced.id}');
  });

  testWidgets('without a story it explains how stories are retold', (tester) async {
    await pump(tester, general: true);
    expect(find.textContaining('public-domain source'), findsOneWidget);
    expect(find.text('SOURCE'), findsNothing);
  });

  test('beats are numbered into scenes', () {
    final segments = scenes();
    final beats = keptBeats(sourced, segments);
    expect(beats.first.scene, 1);
    expect(beats, hasLength(2));
  });
}
