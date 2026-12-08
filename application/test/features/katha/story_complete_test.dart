import 'package:bhaktivaani/features/katha/presentation/bloc/reader/katha_reader_bloc.dart';
import 'package:bhaktivaani/features/katha/presentation/bloc/reader/katha_reader_state.dart';
import 'package:bhaktivaani/features/katha/presentation/pages/katha_reader_page.dart';
import 'package:bhaktivaani/features/katha/presentation/widgets/reader/katha_story_complete.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/golden.dart';
import 'narration_test.dart' show FakeNarrationPlayer;
import 'story_fixtures.dart';

void main() {
  late KathaReaderBloc bloc;

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> finish(WidgetTester tester, {String language = 'en'}) async {
    final repository = fixtureRepository();
    bloc = readerBloc(repository);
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
    expect(find.byType(KathaStoryComplete), findsOneWidget);
  }

  for (final language in ['en', 'gu', 'hi']) {
    testWidgets('story complete matches the golden ($language)', (tester) async {
      await finish(tester, language: language);
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(KathaReaderPage),
        matchesGoldenFile('goldens/complete_$language.png'),
      );
    });
  }

  testWidgets('shows the lesson in both scripts and saves it', (tester) async {
    await finish(tester);
    expect(find.text(morals['en']!), findsOneWidget);
    expect(find.text(morals['gu']!), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Save lesson'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.bySemanticsLabel('Remove saved lesson'), findsOneWidget);
  });

  testWidgets('read again returns to the first scene', (tester) async {
    await finish(tester);
    await tester.tap(find.text('Read again'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('SCENE 1 / 3'), findsOneWidget);
  });

  testWidgets('starts the next story', (tester) async {
    await finish(tester);
    await tester.tap(find.text('Start next story'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect((bloc.state as KathaReaderLoaded).story.id, crane.id);
    expect(find.text('SCENE 1 / 3'), findsOneWidget);
  });
}
