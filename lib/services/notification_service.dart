import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../models/app_models.dart';

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> initialize() async {
    if (kIsWeb) return;
    try {
      tzdata.initializeTimeZones();
      try {
        final local = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(local.identifier));
      } catch (e) {
        debugPrint('Timezone: $e'); // times are still correct instants in UTC
      }
      await _plugin.initialize(settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(requestAlertPermission: false,
            requestBadgePermission: false, requestSoundPermission: false),
      ));
      _ready = true;
    } catch (e) {
      debugPrint('Notification setup: $e');
    }
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  Future<void> requestPermission() async {
    if (kIsWeb || !_ready) return;
    try {
      await _android?.requestNotificationsPermission();
      if (await _android?.canScheduleExactNotifications() == false) {
        await _android?.requestExactAlarmsPermission();
      }
      await _android?.requestFullScreenIntentPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (e) {
      debugPrint('Permission: $e');
    }
  }

  NotificationDetails get _alarm => NotificationDetails(
        android: AndroidNotificationDetails(
          'habit_alarm_v1', 'Habit alarms',
          channelDescription: 'Rings at your habit times',
          importance: Importance.max, priority: Priority.max,
          category: AndroidNotificationCategory.alarm,
          audioAttributesUsage: AudioAttributesUsage.alarm,
          fullScreenIntent: true,
          additionalFlags: Int32List.fromList(<int>[4]), // repeat sound until dismissed
        ),
        iOS: const DarwinNotificationDetails(presentAlert: true,
            presentBanner: true, presentList: true, presentSound: true),
      );

  Future<void> _zoned(int id, String title, tz.TZDateTime when, {bool daily = false}) async {
    final exact = await _android?.canScheduleExactNotifications() ?? true;
    await _plugin.zonedSchedule(
      id: id, title: title, body: 'Time for your habit',
      scheduledDate: when, notificationDetails: _alarm,
      androidScheduleMode: exact
          ? AndroidScheduleMode.alarmClock
          : AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: daily ? DateTimeComponents.time : null,
    );
  }

  int _id(String habitId, String time) {
    var hash = 0;
    for (final c in '$habitId|$time'.codeUnits) {
      hash = (hash * 31 + c) & 0x7fffffff;
    }
    return hash;
  }

  Future<void> schedule(Habit h) async {
    if (kIsWeb || !_ready || !h.remindersOn) return;
    for (final time in h.times) {
      try {
        final p = time.split(':').map(int.parse).toList();
        final now = tz.TZDateTime.now(tz.local);
        var next = tz.TZDateTime(tz.local, now.year, now.month, now.day, p[0], p[1]);
        if (!next.isAfter(now)) {
          next = tz.TZDateTime(tz.local, now.year, now.month, now.day + 1, p[0], p[1]);
        }
        await _zoned(_id(h.id, time), h.name, next, daily: true);
      } catch (e) {
        debugPrint('Schedule $time: $e');
      }
    }
  }

  Future<void> cancel(Habit h) async {
    if (kIsWeb || !_ready) return;
    for (final t in h.times) {
      try {
        await _plugin.cancel(id: _id(h.id, t));
      } catch (e) {
        debugPrint('Cancel: $e');
      }
    }
  }

  Future<void> rescheduleAll(Iterable<Habit> habits) async {
    for (final h in habits) {
      await cancel(h);
      await schedule(h);
    }
  }

  /// Returns a message to show the user.
  Future<String> testInTenSeconds() async {
    if (kIsWeb || !_ready) return 'Alarms are not available on this device.';
    try {
      await requestPermission();
      await _zoned(987654, 'HabitFlow test alarm',
          tz.TZDateTime.now(tz.local).add(const Duration(seconds: 10)));
      return 'Test alarm set. Lock your phone and wait 10 seconds.';
    } catch (e) {
      return 'Could not set the alarm: $e';
    }
  }
}
