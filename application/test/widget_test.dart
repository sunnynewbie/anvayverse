import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bhaktivaani/core/di/injection.dart';
import 'package:bhaktivaani/core/network/api_service.dart';
import 'package:bhaktivaani/features/splash/presentation/pages/welcome_page.dart';
import 'package:bhaktivaani/main.dart';

import 'helpers/test_helper.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await sl.reset();
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('a first launch goes from the splash to the welcome screen', (tester) async {
    await initServiceLocator();

    // Replace the live network with a synchronous fake.
    sl.unregister<ApiService>();
    sl.registerLazySingleton<ApiService>(() => FakeApiService());

    await tester.pumpWidget(const AnvayApp());
    expect(find.byType(MaterialApp), findsOneWidget);

    // The splash holds for under two seconds; its animation never settles.
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(WelcomePage), findsOneWidget);
  });
}
