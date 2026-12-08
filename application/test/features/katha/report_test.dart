import 'package:bhaktivaani/features/katha/domain/usecases/submit_katha_report_usecase.dart';
import 'package:bhaktivaani/features/katha/presentation/bloc/report/katha_report_bloc.dart';
import 'package:bhaktivaani/features/katha/presentation/pages/katha_report_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'discover_fixtures.dart';
import 'story_fixtures.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<FixtureRemote> pump(WidgetTester tester, [String language = 'en']) async {
    final remote = FixtureRemote(scenes: scenes());
    final repository = fixtureRepository(remote);
    await pumpShell(
      tester,
      BlocProvider(
        create: (_) => KathaReportBloc(
          submitReportUseCase: SubmitKathaReportUseCase(repository),
        ),
        child: KathaReportPage(
          storyId: jackal.id,
          segmentId: 'seg-2',
          repository: repository,
        ),
      ),
      repository: repository,
      languageCode: language,
    );
    return remote;
  }

  for (final language in ['en', 'gu', 'hi']) {
    testWidgets('report matches the golden ($language)', (tester) async {
      await pump(tester, language);
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(KathaReportPage),
        matchesGoldenFile('goldens/report_$language.png'),
      );
    });
  }

  testWidgets('needs a category, then sends without a description', (tester) async {
    final remote = await pump(tester);
    FilledButton send() => tester.widget<FilledButton>(find.byType(FilledButton));
    expect(send().onPressed, isNull);

    await tester.tap(find.text('Picture problem'));
    await tester.pump();
    expect(send().onPressed, isNotNull);

    await tester.tap(find.text('Send report'));
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Thank you'), findsOneWidget);
    expect(find.textContaining('Picture problem'), findsOneWidget);
    expect(remote.sentReports.single.description, isEmpty);
    expect(remote.sentReports.single.segmentId, 'seg-2');
    await expectLater(
      find.byType(KathaReportPage),
      matchesGoldenFile('goldens/report_sent_en.png'),
    );
  });
}
