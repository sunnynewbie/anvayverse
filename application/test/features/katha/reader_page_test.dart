import 'dart:convert';

import 'package:bhaktivaani/features/katha/data/narration/narration_player.dart';
import 'package:bhaktivaani/features/katha/domain/entities/scene_helpers.dart';
import 'package:bhaktivaani/features/katha/domain/entities/segment.dart';
import 'package:bhaktivaani/features/katha/presentation/bloc/reader/katha_reader_bloc.dart';
import 'package:bhaktivaani/features/katha/presentation/bloc/reader/katha_reader_state.dart';
import 'package:bhaktivaani/features/katha/presentation/pages/katha_reader_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/golden.dart';
import 'narration_test.dart' show FakeNarrationPlayer;
import 'story_fixtures.dart';

void main() {
  late KathaReaderBloc bloc;
  late FakeNarrationPlayer player;

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> open(
    WidgetTester tester, {
    String language = 'en',
    int scene = 0,
    String? theme,
    bool narrated = false,
    Map<String, Object> prefs = const {},
  }) async {
    SharedPreferences.setMockInitialValues({
      'katha_reader_prefs_v1': jsonEncode({...prefs, 'theme': ?theme}),
    });
    player = FakeNarrationPlayer();
    bloc = readerBloc(
      fixtureRepository(FixtureRemote(scenes: scenes(narrated: narrated))),
    );
    addTearDown(bloc.close);
    await pumpScreen(
      tester,
      hostReader(
        KathaReaderPage(storyId: 'story-jackal', createPlayer: () => player),
        bloc: bloc,
        languageCode: language,
      ),
      languageCode: language,
    );
    await tester.pump(const Duration(milliseconds: 400));
    for (var i = 0; i < scene; i++) {
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  for (final (language, theme) in [
    ('en', null),
    ('gu', null),
    ('hi', null),
    ('gu', 'night'),
  ]) {
    final name = '$language${theme == null ? '' : '_$theme'}';
    testWidgets('the scene reader matches the golden ($name)', (tester) async {
      await open(
        tester,
        language: language,
        scene: 1,
        theme: theme,
        narrated: true,
      );
      player.progress.add(
        const NarrationProgress(
          position: Duration(seconds: 48),
          duration: Duration(seconds: 90),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(KathaReaderPage),
        matchesGoldenFile('goldens/reader_$name.png'),
      );
    });
  }

  testWidgets('next, previous and swipe move between scenes', (tester) async {
    await open(tester);
    expect(find.text('SCENE 1 / 3'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('The Forest Throne'), findsOneWidget);
    expect((bloc.state as KathaReaderLoaded).currentSegmentIndex, 1);

    await tester.tap(find.bySemanticsLabel('Previous scene'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('SCENE 1 / 3'), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1200);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('SCENE 2 / 3'), findsOneWidget);
  });

  testWidgets('the last scene shows the lesson and finishes', (tester) async {
    await open(tester, scene: 2);
    expect(find.text('THE LESSON'), findsOneWidget);
    expect(find.text(morals['en']!), findsOneWidget);
    expect(find.text('Next'), findsNothing);

    await tester.tap(find.text('Finish'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(PageView), findsNothing);
  });

  testWidgets('swiping past the last scene finishes too', (tester) async {
    await open(tester, scene: 2);
    await tester.drag(find.byType(PageView), const Offset(-250, 0));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(PageView), findsNothing);
  });

  testWidgets('Aa opens the reading settings and applies them', (tester) async {
    await open(tester);
    await tester.tap(find.bySemanticsLabel('Reading settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Night'));
    await tester.pump(const Duration(milliseconds: 100));
    expect((bloc.state as KathaReaderLoaded).prefs.theme.name, 'night');
  });

  testWidgets('the artwork opens full screen and closes', (tester) async {
    await open(tester);
    await tester.tap(find.bySemanticsLabel('View artwork full screen'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Close artwork'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(InteractiveViewer), findsNothing);
  });

  testWidgets('a scene without audio has no narration bar', (tester) async {
    await open(tester);
    expect(find.bySemanticsLabel('Play narration'), findsNothing);
  });

  testWidgets('narration plays, pauses and changes speed', (tester) async {
    await open(tester, narrated: true);
    expect(player.loaded.single.path, '/audio/en-1.mp3');

    await tester.tap(find.bySemanticsLabel('Play narration'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Narrating · English'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Pause narration'));
    await tester.tap(find.text('1×'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Narration · English'), findsOneWidget);
    expect(player.speed, 1.25);
  });

  testWidgets('the voice turns the scene only when asked to', (tester) async {
    await open(tester, narrated: true);
    player.completed.add(null);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('SCENE 1 / 3'), findsOneWidget);
  });

  testWidgets('with auto-advance the voice reads on to the end', (tester) async {
    await open(tester, narrated: true, prefs: {'autoAdvance': true});
    for (var scene = 2; scene <= 3; scene++) {
      player.completed.add(null);
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      expect(find.text('SCENE $scene / 3'), findsOneWidget);
      expect(player.loaded.single.path, '/audio/en-$scene.mp3');
      expect(find.text('Narrating · English'), findsOneWidget);
    }
    player.completed.add(null);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.byType(PageView), findsNothing);
  });

  test('a scene title drops the repeated story title', () {
    const scene = KathaSegment(
      id: 's',
      storyId: 'story-jackal',
      canonicalSegmentKey: 'k',
      displayOrder: 1,
      titleEn: 'The Blue Jackal — The Gathering',
      localizedBlocks: {},
    );
    expect(sceneTitle(jackal, scene, 'en'), 'The Gathering');
  });
}
