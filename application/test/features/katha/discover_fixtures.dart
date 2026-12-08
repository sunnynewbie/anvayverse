import 'package:bhaktivaani/core/localization/bloc/locale_bloc.dart';
import 'package:bhaktivaani/core/widgets/figma_scaffold.dart';
import 'package:bhaktivaani/features/katha/data/repositories/katha_repository_impl.dart';
import 'package:bhaktivaani/features/katha/domain/entities/story.dart';
import 'package:bhaktivaani/features/katha/domain/entities/universe.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/get_katha_home_usecase.dart';
import 'package:bhaktivaani/features/katha/domain/usecases/katha_bookmark_usecase.dart';
import 'package:bhaktivaani/features/katha/presentation/bloc/bookmark/katha_bookmark_bloc.dart';
import 'package:bhaktivaani/features/katha/presentation/bloc/home/katha_home_bloc.dart';
import 'package:bhaktivaani/features/navigation/presentation/bloc/navigation_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/golden.dart';
import 'story_fixtures.dart';

KathaStory story(
  String id,
  String en,
  String gu,
  String hi, {
  int order = 1,
  int minutes = 4,
}) =>
    KathaStory.fromJson({
      'id': id,
      'universeId': 'u-panchatantra',
      'titleEn': en,
      'titleGu': gu,
      'titleHi': hi,
      'displayOrder': order,
      'totalSegments': 3,
      'readingMinutes': minutes,
      'availableLanguages': ['gu', 'hi', 'en'],
    });

final shelf = [
  story(jackal.id, 'The Blue Jackal', 'વાદળી શિયાળ', 'नीला सियार'),
  story('a', 'The Brahmin’s Dream', 'બ્રાહ્મણનું સપનું', 'ब्राह्मण का सपना', order: 2),
  story('b', 'The Crane and the Crab', 'બગલો અને કરચલો', 'बगुला और केकड़ा',
      order: 3, minutes: 5),
  story('c', 'The Crows and the Serpent', 'કાગડા અને સાપ', 'कौए और साँप', order: 4),
];

KathaUniverse world(String id, String en, String gu, String hi, int count) =>
    KathaUniverse(
      id: id,
      slug: id,
      titleEn: en,
      titleGu: gu,
      titleHi: hi,
      shortDescriptionEn:
          'Animal fables told by Vishnu Sharma to teach three princes how to live wisely.',
      shortDescriptionGu:
          'ત્રણ રાજકુમારોને જીવનનું ડહાપણ શીખવવા વિષ્ણુ શર્માએ કહેલી પ્રાણીકથાઓ.',
      shortDescriptionHi:
          'तीन राजकुमारों को जीवन की समझ सिखाने के लिए विष्णु शर्मा की पशु-कथाएँ।',
      coverAssetUrl: '',
      displayOrder: 1,
      storiesCount: count,
    );

final worlds = [
  world('u-panchatantra', 'Panchatantra', 'પંચતંત્ર', 'पंचतंत्र', 4),
  world('u-jataka', 'Jataka Tales', 'જાતક કથાઓ', 'जातक कथाएँ', 20),
  world('u-vikram', 'Vikram & Betaal', 'વિક્રમ વેતાળ', 'विक्रम बेताल', 26),
  world('u-hitopadesha', 'Hitopadesha', 'હિતોપદેશ', 'हितोपदेश', 16),
];

/// Four worlds, and four stories in each.
class ShelfRemote extends FixtureRemote {
  @override
  Future<List<KathaUniverse>> getUniverses({
    int? page,
    int? limit,
    String? status,
  }) async =>
      (page ?? 1) > 1 ? [] : worlds;

  @override
  Future<KathaUniverse> getUniverse(String id) async =>
      worlds.firstWhere((w) => w.id == id);

  @override
  Future<List<KathaStory>> getStories({
    String? universeId,
    String? lang,
    String? status,
    int? page,
    int? limit,
  }) async =>
      (page ?? 1) > 1 ? [] : shelf;
}

/// Pumps [screen] at '/' (inside the tab shell for [tab] paths), with the
/// app-wide blocs above it. Other locations are recorded in [opened].
Future<void> pumpShell(
  WidgetTester tester,
  Widget screen, {
  required KathaRepositoryImpl repository,
  String languageCode = 'en',
  String? tabPath,
  List<String>? opened,
}) async {
  GoRoute other(String path) => GoRoute(
        path: path,
        builder: (_, state) {
          opened?.add(state.uri.toString());
          return const SizedBox.shrink();
        },
      );
  final path = tabPath ?? '/screen';
  final page = GoRoute(path: path, builder: (_, _) => screen);
  final router = GoRouter(
    initialLocation: path,
    routes: [
      if (tabPath != null)
        ShellRoute(
          builder: (context, state, child) => FigmaScaffold(body: child),
          routes: [page],
        )
      else
        page,
      other('/katha/story/:id'),
      other('/katha/story/:id/read'),
      other('/katha/story/:id/sources'),
      other('/katha/universe/:id'),
      other('/katha/report'),
      other('/privacy-policy'),
      if (tabPath != '/katha/search') other('/katha/search'),
    ],
  );
  await pumpScreen(
    tester,
    MultiBlocProvider(
      providers: [
        BlocProvider<LocaleBloc>(create: (_) => fixedLocale(languageCode)),
        BlocProvider(create: (_) => NavigationBloc()),
        BlocProvider(
          create: (_) => KathaHomeBloc(
            getKathaHomeUseCase: GetKathaHomeUseCase(repository),
          ),
        ),
        BlocProvider(
          create: (_) => KathaBookmarkBloc(
            bookmarkUseCase: KathaBookmarkUseCase(repository),
          ),
        ),
      ],
      child: Router.withConfig(config: router),
    ),
    languageCode: languageCode,
  );
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}
