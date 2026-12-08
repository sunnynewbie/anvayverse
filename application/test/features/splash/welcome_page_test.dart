import 'package:bhaktivaani/core/localization/bloc/locale_bloc.dart';
import 'package:bhaktivaani/features/splash/presentation/pages/welcome_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/golden.dart';
import '../katha/story_fixtures.dart';

void main() {
  late LocaleBloc locale;

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pumpWelcome(WidgetTester tester, String language) async {
    locale = fixedLocale(language);
    addTearDown(locale.close);
    final router = GoRouter(
      initialLocation: '/welcome',
      routes: [
        GoRoute(path: '/welcome', builder: (_, _) => const WelcomePage(artUrl: null)),
        GoRoute(path: '/', builder: (_, _) => const Text('home')),
      ],
    );
    await pumpScreen(
      tester,
      BlocProvider.value(value: locale, child: Router.withConfig(config: router)),
      languageCode: language,
    );
  }

  for (final language in ['en', 'gu', 'hi']) {
    testWidgets('welcome matches the golden ($language)', (tester) async {
      await pumpWelcome(tester, language);
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(WelcomePage),
        matchesGoldenFile('goldens/welcome_$language.png'),
      );
    });
  }

  testWidgets('saves the chosen language and is not shown again', (tester) async {
    await pumpWelcome(tester, 'en');
    expect(await tester.runAsync(FirstRun.isDue), isTrue);

    await tester.ensureVisible(find.text('हिन्दी'));
    await tester.tap(find.text('हिन्दी'));
    await tester.pump();
    await tester.ensureVisible(find.text('पढ़ना शुरू करें'));
    await tester.tap(find.text('पढ़ना शुरू करें'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(locale.state.locale.languageCode, 'hi');
    expect(find.text('home'), findsOneWidget);
    expect(await tester.runAsync(FirstRun.isDue), isFalse);
  });

  test('someone who has already been reading is not welcomed', () async {
    SharedPreferences.setMockInitialValues({'app_language_code': 'gu'});
    expect(await FirstRun.isDue(), isFalse);
  });
}
