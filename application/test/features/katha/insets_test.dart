import 'package:bhaktivaani/features/katha/domain/entities/universe.dart';
import 'package:bhaktivaani/features/katha/presentation/pages/katha_story_cover_page.dart';
import 'package:bhaktivaani/shared/widgets/paper/paper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'discover_fixtures.dart';
import 'story_fixtures.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('the cover keeps clear of the status bar', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 120, bottom: 144);
    addTearDown(tester.view.resetPadding);
    final repository = fixtureRepository(FixtureRemote(scenes: scenes()));
    await pumpShell(
      tester,
      KathaStoryCoverPage(storyId: jackal.id, repository: repository),
      repository: repository,
    );
    final statusBar = 120 / tester.view.devicePixelRatio;
    final back = tester.getTopLeft(find.byType(CircleIconButton).first).dy;
    // Below the bar by the 12 it is inset from the picture, and no further.
    expect(back, closeTo(statusBar + 12, 0.5));
  });

  test('a world name drops its explanation in brackets', () {
    expect(
      KathaUniverse.shorten('Vikram & Betaal (Kathasaritsagara)'),
      'Vikram & Betaal',
    );
    expect(KathaUniverse.shorten('જાતક કથાઓ (બોધિસત્વ બોધકથાઓ)'), 'જાતક કથાઓ');
    expect(KathaUniverse.shorten('Hitopadesha'), 'Hitopadesha');
  });
}
