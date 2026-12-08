import 'package:bhaktivaani/shared/widgets/paper/paper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  testWidgets('PaperCard calls onTap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(PaperCard(onTap: () => taps++, child: const Text('card'))),
    );
    await tester.tap(find.text('card'));
    expect(taps, 1);
  });

  testWidgets('CircleIconButton is 44 px, labelled and tappable', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        CircleIconButton(
          icon: const PaperIcon(PaperIcons.search),
          semanticLabel: 'Search stories',
          onPressed: () => taps++,
        ),
      ),
    );
    expect(tester.getSize(find.byType(CircleIconButton)), const Size(44, 44));
    expect(find.bySemanticsLabel('Search stories'), findsOneWidget);
    await tester.tap(find.byType(CircleIconButton));
    expect(taps, 1);
  });

  testWidgets('pill buttons are at least 48 px tall; null disables', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PrimaryPillButton(label: 'Resume', onPressed: () => taps++),
            const OutlinePillButton(label: 'Listen', onPressed: null),
          ],
        ),
      ),
    );
    expect(tester.getSize(find.byType(PrimaryPillButton)).height, 48);
    expect(tester.getSize(find.byType(OutlinePillButton)).height, 48);
    await tester.tap(find.text('Resume'));
    await tester.tap(find.text('Listen'));
    expect(taps, 1);
  });

  testWidgets('SegmentedPills reports the tapped value', (tester) async {
    String? picked;
    await tester.pumpWidget(
      _host(
        SegmentedPills<String>(
          values: const ['All', 'To read'],
          selected: 'All',
          labelOf: (v) => v,
          onChanged: (v) => picked = v,
        ),
      ),
    );
    await tester.tap(find.text('To read'));
    expect(picked, 'To read');
  });

  testWidgets('LanguageSegment reads out full language names', (tester) async {
    String? picked;
    await tester.pumpWidget(
      _host(LanguageSegment(languageCode: 'gu', onChanged: (v) => picked = v)),
    );
    expect(find.bySemanticsLabel('English'), findsOneWidget);
    expect(find.bySemanticsLabel('ગુજરાતી'), findsOneWidget);
    await tester.tap(find.text('हि'));
    expect(picked, 'hi');
  });

  testWidgets('SceneProgressBar draws one segment per scene', (tester) async {
    await tester.pumpWidget(
      _host(const SceneProgressBar(total: 3, done: 2, semanticLabel: 'Scene 2 of 3')),
    );
    expect(
      find.descendant(
        of: find.byType(SceneProgressBar),
        matching: find.byType(Container),
      ),
      findsNWidgets(3),
    );
    expect(find.bySemanticsLabel('Scene 2 of 3'), findsOneWidget);
  });

  testWidgets('StatusBadge shows its label', (tester) async {
    await tester.pumpWidget(
      _host(const StatusBadge(status: StoryStatus.read, label: 'Read')),
    );
    expect(find.text('Read'), findsOneWidget);
  });

  testWidgets('PaperSwitch toggles', (tester) async {
    bool? next;
    await tester.pumpWidget(
      _host(PaperSwitch(value: false, semanticLabel: 'Auto-play', onChanged: (v) => next = v)),
    );
    expect(tester.getSize(find.byType(PaperSwitch)), const Size(52, 44));
    await tester.tap(find.byType(PaperSwitch));
    expect(next, isTrue);
  });

  test('every icon path parses inside the 24 px box', () {
    for (final data in [
      PaperIcons.home,
      PaperIcons.explore,
      PaperIcons.search,
      PaperIcons.saved,
      PaperIcons.settings,
      PaperIcons.chevronRight,
      PaperIcons.play,
      PaperIcons.pause,
      PaperIcons.close,
      PaperIcons.share,
      PaperIcons.expand,
      PaperIcons.chevronLeft,
      PaperIcons.arrowRight,
      PaperIcons.checkCircle,
      PaperIcons.question,
      PaperIcons.headphones,
    ]) {
      final bounds = parsePaperPath(data).getBounds();
      expect(bounds.left, greaterThanOrEqualTo(0), reason: data);
      expect(bounds.top, greaterThanOrEqualTo(0), reason: data);
      expect(bounds.right, lessThanOrEqualTo(24), reason: data);
      expect(bounds.bottom, lessThanOrEqualTo(24), reason: data);
    }
  });
}
