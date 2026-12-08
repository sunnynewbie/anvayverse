import 'dart:io';

import 'package:bhaktivaani/core/localization/story_strings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The older table is looked up first, so a shared key would show its wording.
  test('no story string is hidden by an older key', () {
    final older = RegExp(r"^\s+'(\w+)':", multiLine: true)
        .allMatches(
          File('lib/core/localization/app_localizations.dart').readAsStringSync(),
        )
        .map((m) => m[1]!)
        .toSet();
    for (final entry in storyStrings.entries) {
      expect(entry.value.keys.where(older.contains), isEmpty, reason: entry.key);
    }
  });

  test('every language has every story string', () {
    final keys = storyStrings['en']!.keys.toSet();
    for (final entry in storyStrings.entries) {
      expect(entry.value.keys.toSet(), keys, reason: entry.key);
    }
  });
}
