import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../constants/habit_constants.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const _channelId = 'habit_reminders';
  static const _channelName = 'Habit Reminders';

  final _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    debugPrint('[NOTIF] init() started');
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    debugPrint('[NOTIF] timezone set to: ${tz.local.name}');

    const androidSettings =
        AndroidInitializationSettings('ic_notification');
    const initSettings = InitializationSettings(android: androidSettings);
    final initialized = await _plugin.initialize(initSettings);
    debugPrint('[NOTIF] plugin initialized: $initialized');

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    debugPrint('[NOTIF] androidPlugin resolved: ${androidPlugin != null}');

    final notifGranted = await androidPlugin?.requestNotificationsPermission();
    debugPrint('[NOTIF] POST_NOTIFICATIONS granted: $notifGranted');

    final exactGranted = await androidPlugin?.requestExactAlarmsPermission();
    debugPrint('[NOTIF] requestExactAlarmsPermission result: $exactGranted');

    final canExact = await androidPlugin?.canScheduleExactNotifications();
    debugPrint('[NOTIF] canScheduleExactNotifications: $canExact');

    debugPrint('[NOTIF] init() complete');
  }

  Future<void> scheduleHabitReminder(
      String habitType, TimeOfDay time) async {
    final def = HabitConstants.byType(habitType);
    if (def == null) return;

    final id = _idForHabit(habitType);
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, time.hour, time.minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id,
      'Time for: ${def.label}',
      'Keep your streak going! Check off ${def.label} today.',
      scheduled,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          icon: 'ic_notification',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelHabitReminder(String habitType) async {
    await _plugin.cancel(_idForHabit(habitType));
  }

  Future<void> scheduleRoutineReminder(
      int id, String label, String body, TimeOfDay time) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, time.hour, time.minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id,
      label,
      body,
      scheduled,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          icon: 'ic_notification',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelRoutineReminder(int id) async {
    await _plugin.cancel(id);
  }

  // TEST ONLY — remove after verifying notifications work
  Future<void> scheduleTestNotification() async {
    debugPrint('[NOTIF] scheduleTestNotification() called');
    try {
      // Layer 4 test: immediate show() — needs only POST_NOTIFICATIONS, no scheduling
      await _plugin.show(
        9999,
        'Test: Immediate Notification',
        'Layer 4 OK — basic show() works. Timezone: ${tz.local.name}',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            icon: 'ic_notification',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
      );
      debugPrint('[NOTIF] show() called successfully');
    } catch (e, st) {
      debugPrint('[NOTIF] show() ERROR: $e\n$st');
    }
  }

  int _idForHabit(String habitType) {
    final index =
        HabitConstants.habits.indexWhere((h) => h.type == habitType);
    return index >= 0 ? index : 0;
  }
}
