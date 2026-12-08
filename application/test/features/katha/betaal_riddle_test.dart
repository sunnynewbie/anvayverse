import 'package:bhaktivaani/features/katha/domain/entities/story.dart';
import 'package:bhaktivaani/features/katha/presentation/pages/katha_reader_page.dart';
import 'package:bhaktivaani/features/katha/presentation/widgets/reader/katha_betaal_riddle.dart';
import 'package:bhaktivaani/features/katha/presentation/widgets/reader/katha_story_complete.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/golden.dart';
import 'narration_test.dart' show FakeNarrationPlayer;
import 'story_fixtures.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> reachRiddle(
    WidgetTester tester, {
    String language = 'en',
    KathaStory? story,
  }) async {
    final repository = fixtureRepository(
      FixtureRemote(story: story ?? riddleStory()),
    );
    final bloc = readerBloc(repository);
    addTearDown(bloc.close);
    await pumpScreen(
      tester,
      hostReader(
        KathaReaderPage(storyId: jackal.id, createPlayer: FakeNarrationPlayer.new),
        bloc: bloc,
        repository: repository,
        languageCode: language,
      ),
      languageCode: language,
    );
    await tester.pump(const Duration(milliseconds: 400));
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(find.byType(KathaBetaalRiddle), findsOneWidget);
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pump();
    await tester.tap(find.text(text));
    await tester.pump(const Duration(milliseconds: 100));
  }

  for (final language in ['en', 'gu', 'hi']) {
    testWidgets('the riddle matches the golden ($language)', (tester) async {
      await reachRiddle(tester, language: language);
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(KathaReaderPage),
        matchesGoldenFile('goldens/riddle_$language.png'),
      );
    });
  }

  testWidgets('the verdict matches the golden', (tester) async {
    await reachRiddle(tester, language: 'gu');
    await tap(tester, 'પતિના ધડવાળો');
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(KathaReaderPage),
      matchesGoldenFile('goldens/riddle_verdict_gu.png'),
    );
  });

  testWidgets('judges the answer and allows another try', (tester) async {
    await reachRiddle(tester);
    await tap(tester, 'The one with her husband’s body');
    expect(find.text('Vikram disagrees'), findsOneWidget);
    expect(find.text('You said: The one with her husband’s body'), findsOneWidget);

    await tap(tester, 'Try again');
    await tap(tester, 'The one with her husband’s head');
    expect(find.text('Same as Vikram'), findsOneWidget);

    await tap(tester, 'Continue the tale');
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(KathaStoryComplete), findsOneWidget);
  });

  testWidgets('without choices it only reveals the verdict', (tester) async {
    await reachRiddle(tester, story: riddleStory(withOptions: false));
    await tap(tester, 'Think it over, then reveal Vikram’s answer');
    expect(find.textContaining('The head rules the body'), findsOneWidget);
    expect(find.text('Same as Vikram'), findsNothing);
    expect(find.textContaining('You said'), findsNothing);
  });

  testWidgets('the lesson of a riddle tale is the verdict', (tester) async {
    await reachRiddle(tester, story: riddleStory(withOptions: false));
    await tap(tester, 'Think it over, then reveal Vikram’s answer');
    await tap(tester, 'Continue the tale');
    await tester.pump(const Duration(milliseconds: 400));
    final complete = tester.widget<KathaStoryComplete>(find.byType(KathaStoryComplete));
    expect(complete.moral, 'The one with the husband’s head. The head rules the body.');
  });

  test('an answer index outside the choices is ignored', () {
    final story = KathaStory.fromJson({
      'id': 's',
      'betaalRiddleEn': 'Q?',
      'vikramVerdictEn': 'A.',
      'betaalOptions': {
        'en': ['a'],
        'answerIndex': 3,
      },
    });
    expect(BetaalRiddle.of(story, 'gu')!.options, isEmpty);
    expect(BetaalRiddle.of(jackal, 'en'), isNull);
  });
}
