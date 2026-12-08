import 'package:bhaktivaani/core/localization/bloc/locale_bloc.dart';
import 'package:bhaktivaani/core/widgets/figma_scaffold.dart';
import 'package:bhaktivaani/features/katha/domain/entities/reading_position.dart';
import 'package:bhaktivaani/features/katha/domain/entities/story.dart';
import 'package:bhaktivaani/features/katha/domain/entities/universe.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/get_katha_home_usecase.dart';
import 'package:bhaktivaani/features/katha/presentation/bloc/home/katha_home_bloc.dart';
import 'package:bhaktivaani/features/katha/presentation/pages/katha_home_page.dart';
import 'package:bhaktivaani/features/katha/presentation/widgets/home/katha_home_view.dart';
import 'package:bhaktivaani/features/navigation/presentation/bloc/navigation_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/golden.dart';
import 'story_fixtures.dart';

KathaStory _short(String id, String en, String gu, String hi, int minutes) =>
    KathaStory.fromJson({
      'id': id,
      'universeId': 'u-panchatantra',
      'titleEn': en,
      'titleGu': gu,
      'titleHi': hi,
      'totalSegments': 3,
      'readingMinutes': minutes,
      'availableLanguages': ['gu', 'hi', 'en'],
    });

class _Remote extends FixtureRemote {
  _Remote()
      : super(
          story: KathaStory.fromJson({
            ...jackal.toJson(),
            'totalSegments': 3,
            'hasNarration': true,
          }),
        );

  @override
  Future<List<KathaStory>> getStories({
    String? universeId,
    String? lang,
    String? status,
    int? page,
    int? limit,
  }) async =>
      [
        story,
        _short('a', 'The Brahmin’s Dream', 'બ્રાહ્મણનું સપનું', 'ब्राह्मण का सपना', 4),
        _short('b', 'The Crane and the Crab', 'બગલો અને કરચલો', 'बगुला और केकड़ा', 5),
        _short('c', 'The Crows and the Serpent', 'કાગડા અને સાપ', 'कौए और साँप', 4),
      ];

  @override
  Future<List<KathaUniverse>> getUniverses({
    int? page,
    int? limit,
    String? status,
  }) async =>
      [
        await getUniverse('u-panchatantra'),
        const KathaUniverse(
          id: 'u-jataka',
          slug: 'jataka',
          titleEn: 'Jataka',
          titleGu: 'જાતક',
          titleHi: 'जातक',
          shortDescriptionEn: '',
          shortDescriptionGu: '',
          shortDescriptionHi: '',
          coverAssetUrl: '',
          displayOrder: 2,
        ),
      ];
}

void main() {
  late List<String> opened;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    opened = [];
  });

  Future<void> pumpHome(
    WidgetTester tester, {
    String language = 'en',
    bool reading = true,
  }) async {
    final repository = fixtureRepository(_Remote());
    if (reading) {
      await tester.runAsync(
        () => repository.saveReadingPosition(
          KathaReadingPosition(
            storyId: jackal.id,
            storyTitle: jackal.titleEn,
            universeId: jackal.universeId,
            universeTitle: 'Panchatantra',
            languageCode: language,
            segmentId: 'seg-2',
            segmentIndex: 1,
            totalSegments: 3,
            updatedAt: DateTime(2026, 12, 8),
          ),
        ),
      );
    }
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        ShellRoute(
          builder: (context, state, child) => FigmaScaffold(body: child),
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const KathaHomePage(showAppBar: false),
            ),
          ],
        ),
        GoRoute(
          path: '/katha/story/:id/read',
          builder: (_, state) {
            opened.add(state.uri.toString());
            return const SizedBox.shrink();
          },
        ),
      ],
    );
    await pumpScreen(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider<LocaleBloc>(create: (_) => fixedLocale(language)),
          BlocProvider(create: (_) => NavigationBloc()),
          BlocProvider(
            create: (_) => KathaHomeBloc(
              getKathaHomeUseCase: GetKathaHomeUseCase(repository),
            ),
          ),
        ],
        child: Router.withConfig(config: router),
      ),
      languageCode: language,
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(KathaHomeView), findsOneWidget);
  }

  for (final language in ['en', 'gu', 'hi']) {
    testWidgets('story home matches the golden ($language)', (tester) async {
      await pumpHome(tester, language: language);
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(FigmaScaffold),
        matchesGoldenFile('goldens/home_$language.png'),
      );
    });
  }

  testWidgets('resumes, listens and lists short stories', (tester) async {
    await pumpHome(tester);
    expect(find.text('Continue · Scene 2 of 3'), findsOneWidget);
    expect(find.text('3 scenes · 4 min · ગુ हि EN'), findsNWidgets(2));

    await tester.tap(find.bySemanticsLabel('Listen to narration'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(opened.last, '/katha/story/story-jackal/read?listen=1');
  });

  testWidgets('with nothing to resume it offers a story to start', (tester) async {
    await pumpHome(tester, reading: false);
    expect(find.textContaining('Continue ·'), findsNothing);
    expect(find.text('Start reading'), findsOneWidget);
  });

  testWidgets('a world chip selects that world', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.text('Jataka'));
    await tester.pump(const Duration(milliseconds: 200));
    final view = tester.widget<KathaHomeView>(find.byType(KathaHomeView));
    expect(view.data.selectedUniverseId, 'u-jataka');
  });
}
