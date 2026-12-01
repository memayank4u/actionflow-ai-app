import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class ReminderPlatformService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;
    tzdata.initializeTimeZones();
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
    );
    await _plugin.initialize(settings: initSettings);
    _initialized = true;
  }

  Future<bool> requestPermissions() async {
    if (kIsWeb) {
      final webImpl = _plugin
          .resolvePlatformSpecificImplementation<
            WebFlutterLocalNotificationsPlugin
          >();
      return await webImpl?.requestNotificationsPermission() ?? false;
    }
    await initialize();
    final androidImpl = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await androidImpl?.requestNotificationsPermission() ?? true;
  }

  Future<void> scheduleLocalReminder({
    required int notificationId,
    required String title,
    required String body,
    required DateTime scheduledAtUtc,
  }) async {
    if (kIsWeb) return;
    await initialize();
    final scheduledTz = tz.TZDateTime.from(scheduledAtUtc.toUtc(), tz.UTC);
    if (scheduledTz.isBefore(tz.TZDateTime.now(tz.UTC))) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'actionflow_reminders',
        'Task Reminders',
        channelDescription: 'ActionFlow AI scheduled task reminders',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _plugin.zonedSchedule(
      id: notificationId,
      title: title,
      body: body,
      scheduledDate: scheduledTz,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }
}
