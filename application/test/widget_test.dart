import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bhaktivaani/core/di/injection.dart';
import 'package:bhaktivaani/core/network/api_service.dart';
import 'package:bhaktivaani/features/deities/domain/repositories/deity_repository.dart';
import 'package:bhaktivaani/features/library/domain/repositories/library_repository.dart';
import 'package:bhaktivaani/main.dart';

import 'helpers/test_helper.dart';

void main() {
  setUp(() async {
    await sl.reset();
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('Bhakti Vani smoke test initializes and renders app', (WidgetTester tester) async {
    await initServiceLocator();

    // Replace live network with synchronous fakes to prevent hanging timers
    sl.unregister<ApiService>();
    sl.registerLazySingleton<ApiService>(() => FakeApiService());
    sl.unregister<LibraryRepository>();
    sl.registerLazySingleton<LibraryRepository>(() => FakeLibraryRepository());
    sl.unregister<DeityRepository>();
    sl.registerLazySingleton<DeityRepository>(() => FakeDeityRepository());

    await tester.pumpWidget(const BhaktiVaniApp());
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
