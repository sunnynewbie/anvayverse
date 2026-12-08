import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bhaktivaani/core/notifications/story_reminder.dart';

void main() {
  test('the next reminder is 8 PM today, or tomorrow once that has passed', () {
    expect(StoryReminder.nextTime(DateTime(2026, 12, 9, 7)), DateTime(2026, 12, 9, 20));
    expect(StoryReminder.nextTime(DateTime(2026, 12, 9, 20)), DateTime(2026, 12, 10, 20));
    expect(StoryReminder.nextTime(DateTime(2026, 12, 31, 23)), DateTime(2027, 1, 1, 20));
  });

  test('the reminder is off until the reader turns it on', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await StoryReminder().isOn(), isFalse);
  });
}
