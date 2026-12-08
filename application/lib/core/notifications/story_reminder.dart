import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import '../localization/app_localizations.dart';

/// The daily "Story of the day" notification. It is scheduled on the phone, so
/// it needs no server and works offline.
class StoryReminder {
  StoryReminder();

  static const int hour = 20;
  static const int _id = 1;
  static const String _onKey = 'story_reminder_on';

  late final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  /// The next time the clock reads [hour] after [now].
  static DateTime nextTime(DateTime now) {
    final today = DateTime(now.year, now.month, now.day, hour);
    return today.isAfter(now) ? today : DateTime(now.year, now.month, now.day + 1, hour);
  }

  Future<bool> isOn() async =>
      (await SharedPreferences.getInstance()).getBool(_onKey) ?? false;

  /// Asks for permission and schedules the reminder, worded in [locale]. False
  /// when it could not be set, which is usually a refused permission.
  Future<bool> turnOn(Locale locale) async {
    try {
      await _initialize();
      if (!await _askPermission()) return false;
      await _schedule(locale);
    } catch (e) {
      debugPrint('Story reminder not set: $e');
      return false;
    }
    await (await SharedPreferences.getInstance()).setBool(_onKey, true);
    return true;
  }

  Future<void> turnOff() async {
    await (await SharedPreferences.getInstance()).setBool(_onKey, false);
    try {
      await _initialize();
      await _plugin.cancel(id: _id);
    } catch (e) {
      debugPrint('Story reminder not cancelled: $e');
    }
  }

  /// Schedules again if the reminder is on, so that a new app language or time
  /// zone reaches it.
  Future<void> refresh(Locale locale) async {
    try {
      if (!await isOn()) return;
      await _initialize();
      await _schedule(locale);
    } catch (e) {
      debugPrint('Story reminder not refreshed: $e');
    }
  }

  Future<void> _initialize() => _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_stat_story'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );

  Future<bool> _askPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) return await android.requestNotificationsPermission() ?? false;
    final ios =
        _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  Future<void> _schedule(Locale locale) {
    final l10n = AppLocalizations(locale);
    return _plugin.zonedSchedule(
      id: _id,
      title: l10n.story('reminderTitle'),
      body: l10n.story('reminderBody'),
      // UTC avoids shipping a time zone database; refresh() corrects the hour
      // after a clock change.
      scheduledDate: tz.TZDateTime.from(nextTime(DateTime.now()), tz.UTC),
      matchDateTimeComponents: DateTimeComponents.time,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'story_of_the_day',
          l10n.story('reminderTitle'),
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }
}
