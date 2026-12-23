import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/reminder_settings.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'habit_reminders',
      'Habit reminders',
      channelDescription: 'Reminders to check off your habits',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  Future<void> init() async {
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      return await ios.requestPermissions(alert: true, sound: true) ?? false;
    }
    return false;
  }

  Future<void> sync(ReminderSettings settings) async {
    await _plugin.cancelAll();
    if (!settings.enabled) return;
    for (final day in settings.days) {
      final next = _nextOccurrence(day, settings.hour, settings.minute);
      await _plugin.zonedSchedule(
        day,
        'Time for your habits',
        'Check off what you have done and keep your streaks going.',
        // The instant is expressed in the timezone package's default (UTC).
        // Syncing on app resume realigns it after an offset change.
        tz.TZDateTime.from(next, tz.local),
        _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  Future<void> showTest() => _plugin.show(
        100,
        'HabitTracker',
        'Notifications are working.',
        _details,
      );

  DateTime _nextOccurrence(int weekday, int hour, int minute) {
    final now = DateTime.now();
    var offset = (weekday - now.weekday) % 7;
    var next = DateTime(now.year, now.month, now.day + offset, hour, minute);
    if (!next.isAfter(now)) {
      offset += 7;
      next = DateTime(now.year, now.month, now.day + offset, hour, minute);
    }
    return next;
  }
}
