import 'package:bhaktivaani/features/katha/domain/entities/reading_position.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/get_katha_universe_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/katha_reading_position_usecase.dart';
import 'package:bhaktivaani/features/katha/presentation/bloc/universe/katha_universe_bloc.dart';
import 'package:bhaktivaani/features/katha/presentation/pages/katha_universe_detail_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'discover_fixtures.dart';
import 'story_fixtures.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pump(WidgetTester tester, [String language = 'en']) async {
    final repository = fixtureRepository(ShelfRemote());
    final positions = KathaReadingPositionUseCase(repository);
    // The first story is half read and the second finished.
    for (final (story, index) in [(shelf[0], 1), (shelf[1], 2)]) {
      await positions.savePosition(KathaReadingPosition(
        storyId: story.id,
        storyTitle: story.titleEn,
        universeId: story.universeId,
        universeTitle: 'Panchatantra',
        languageCode: 'en',
        segmentId: 's$index',
        segmentIndex: index,
        totalSegments: 3,
        updatedAt: DateTime(2026, 12, 8),
        completed: index == 2,
      ));
    }
    await pumpShell(
      tester,
      BlocProvider(
        create: (_) => KathaUniverseBloc(
          getKathaUniverseUseCase: GetKathaUniverseUseCase(repository),
        ),
        child: KathaUniverseDetailPage(
          universeId: 'u-panchatantra',
          positions: positions,
        ),
      ),
      repository: repository,
      languageCode: language,
    );
  }

  for (final language in ['en', 'gu', 'hi']) {
    testWidgets('world matches the golden ($language)', (tester) async {
      await pump(tester, language);
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(KathaUniverseDetailPage),
        matchesGoldenFile('goldens/world_$language.png'),
      );
    });
  }

  testWidgets('counts and filters finished stories', (tester) async {
    await pump(tester);
    expect(find.text('1 of 4 read'), findsOneWidget);
    expect(find.text('Scene 2/3'), findsOneWidget);

    await tester.tap(find.text('Finished'));
    await tester.pump();
    expect(find.textContaining('Brahmin'), findsOneWidget);
    expect(find.textContaining('Blue Jackal'), findsNothing);

    await tester.tap(find.text('To read'));
    await tester.pump();
    expect(find.textContaining('Brahmin'), findsNothing);
    expect(find.textContaining('Blue Jackal'), findsOneWidget);
  });
}
