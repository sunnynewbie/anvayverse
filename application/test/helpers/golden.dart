import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_helper.dart';

const _fontFiles = {
  'Fraunces': ['Fraunces-Variable.ttf'],
  'Mukta Vaani': [
    'MuktaVaani-Regular.ttf',
    'MuktaVaani-SemiBold.ttf',
    'MuktaVaani-Bold.ttf',
  ],
  'Mukta': ['Mukta-Regular.ttf', 'Mukta-SemiBold.ttf', 'Mukta-Bold.ttf'],
};

Future<void>? _fonts;

Future<void> _loadFonts() async {
  for (final family in _fontFiles.entries) {
    final loader = FontLoader(family.key);
    for (final file in family.value) {
      final bytes = File('assets/fonts/$file').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
}

/// Pumps a screen at the mockups' 390×844 with the app fonts loaded.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  String languageCode = 'en',
}) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.runAsync(() => _fonts ??= _loadFonts());
  await tester.pumpWidget(
    createLocalizedTestWidget(locale: Locale(languageCode), child: screen),
  );
  // Not pumpAndSettle: the image placeholders never settle.
  await tester.pump(const Duration(milliseconds: 400));
}
