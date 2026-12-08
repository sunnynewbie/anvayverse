import 'package:bhaktivaani/core/constants/app_colors.dart';
import 'package:bhaktivaani/features/katha/domain/entities/reader_prefs.dart';
import 'package:bhaktivaani/features/katha/presentation/widgets/reader/katha_reading_settings_sheet.dart';
import 'package:bhaktivaani/shared/widgets/paper/paper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/golden.dart';

Widget _sheet(KathaReaderPrefs prefs, ValueChanged<KathaReaderPrefs> onChanged) =>
    Align(
      alignment: Alignment.bottomCenter,
      child: ColoredBox(
        color: AppColors.card,
        child: KathaReadingSettings(prefs: prefs, onChanged: onChanged),
      ),
    );

void main() {
  for (final language in ['en', 'gu', 'hi']) {
    testWidgets('reading settings match the golden ($language)', (tester) async {
      await pumpScreen(
        tester,
        _sheet(const KathaReaderPrefs(autoPlayNarration: true), (_) {}),
        languageCode: language,
      );
      await expectLater(
        find.byType(KathaReadingSettings),
        matchesGoldenFile('goldens/reading_settings_$language.png'),
      );
    });
  }

  testWidgets('every control reports the new preferences', (tester) async {
    var prefs = const KathaReaderPrefs();
    await pumpScreen(
      tester,
      StatefulBuilder(
        builder: (context, setState) =>
            _sheet(prefs, (next) => setState(() => prefs = next)),
      ),
    );

    await tester.tap(find.bySemanticsLabel('Larger text'));
    await tester.pump();
    await tester.tap(find.text('Night'));
    await tester.pump();
    await tester.tap(find.text('Airy'));
    await tester.pump();
    await tester.tap(find.byType(PaperSwitch).first);
    await tester.pump();
    await tester.tap(find.byType(PaperSwitch).last);
    await tester.pump();

    expect(
      prefs,
      const KathaReaderPrefs(
        fontSize: 19,
        theme: ReaderTheme.night,
        lineHeight: 1.9,
        autoPlayNarration: true,
        autoAdvance: true,
      ),
    );
  });

  testWidgets('text size stops at its limits', (tester) async {
    var calls = 0;
    await pumpScreen(
      tester,
      _sheet(
        const KathaReaderPrefs(fontSize: KathaReaderPrefs.maxFontSize),
        (_) => calls++,
      ),
    );
    await tester.tap(find.bySemanticsLabel('Larger text'));
    expect(calls, 0);
  });
}
