import 'dart:io';

import 'package:bhaktivaani/core/constants/app_info.dart';
import 'package:bhaktivaani/core/widgets/figma_scaffold.dart';
import 'package:bhaktivaani/features/katha/data/repositories/reader_prefs_repository.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/download_world_usecase.dart';
import 'package:bhaktivaani/features/settings/presentation/pages/settings_page.dart';
import 'package:bhaktivaani/shared/widgets/paper/paper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'discover_fixtures.dart';
import 'story_fixtures.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pump(WidgetTester tester, [String language = 'en']) {
    final repository = fixtureRepository(ShelfRemote());
    return pumpShell(
      tester,
      SettingsPage(repository: repository),
      repository: repository,
      languageCode: language,
      tabPath: '/settings',
    );
  }

  for (final language in ['en', 'gu', 'hi']) {
    testWidgets('settings match the golden ($language)', (tester) async {
      await pump(tester, language);
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(FigmaScaffold),
        matchesGoldenFile('goldens/settings_$language.png'),
      );
    });
  }

  testWidgets('the switches are saved', (tester) async {
    await pump(tester);
    // Auto-play starts off, keeping the screen on starts on.
    await tester.tap(find.byType(PaperSwitch).first);
    await tester.pump();
    await tester.tap(find.byType(PaperSwitch).last);
    await tester.pump();
    final saved = await tester.runAsync(KathaReaderPrefsRepository().load);
    expect(saved!.autoPlayNarration, isTrue);
    expect(saved.keepScreenOn, isFalse);
  });

  testWidgets('text size opens the reading settings and updates the row', (tester) async {
    await pump(tester);
    expect(find.text('18 · Paper'), findsOneWidget);
    await tester.tap(find.text('Text size & page colour'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('A+'));
    await tester.pump();
    expect(find.text('19 · Paper'), findsOneWidget);
  });

  test('a world is downloaded story by story and remembered', () async {
    final repository = fixtureRepository(ShelfRemote());
    var pictures = 0;
    final steps = <int>[];
    final ok = await DownloadWorldUseCase(
      repository,
      savePicture: (_) async => pictures++,
    ).call('u-panchatantra', 'gu', onProgress: (done, _) => steps.add(done));

    expect(ok, isTrue);
    expect(steps, [0, 1, 2, 3, 4]);
    expect(pictures, greaterThan(4));
    expect(await DownloadWorldUseCase.downloaded('gu'), {'u-panchatantra'});
    expect(await DownloadWorldUseCase.downloaded('hi'), isEmpty);
  });

  test('the version shown is the one being built', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('version: $appVersionShort.'),
    );
  });
}
