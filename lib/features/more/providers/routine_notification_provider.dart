import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/notification_service.dart';

class RoutineNotifDef {
  final int id;
  final String key;
  final String label;
  final String body;
  final TimeOfDay defaultTime;
  const RoutineNotifDef({
    required this.id,
    required this.key,
    required this.label,
    required this.body,
    required this.defaultTime,
  });
}

abstract final class RoutineNotifConstants {
  static const List<RoutineNotifDef> reminders = [
    RoutineNotifDef(
      id: 100,
      key: 'wake',
      label: 'Wake Up',
      body: 'Start your day right. Water + sunlight first.',
      defaultTime: TimeOfDay(hour: 6, minute: 30),
    ),
    RoutineNotifDef(
      id: 101,
      key: 'hydrate',
      label: 'Hydrate',
      body: 'Drink 500 ml water now. Beat the Ahmedabad heat.',
      defaultTime: TimeOfDay(hour: 7, minute: 0),
    ),
    RoutineNotifDef(
      id: 102,
      key: 'lunch_walk',
      label: 'Walk After Lunch',
      body: '10 min walk. Belly fat burns best after meals.',
      defaultTime: TimeOfDay(hour: 13, minute: 30),
    ),
    RoutineNotifDef(
      id: 103,
      key: 'workout',
      label: 'Workout Time',
      body: 'Your 25 min workout window. No excuses.',
      defaultTime: TimeOfDay(hour: 19, minute: 0),
    ),
    RoutineNotifDef(
      id: 104,
      key: 'study',
      label: 'Study Block Starts',
      body: '4 hours of AI/ML study. Deep work mode on.',
      defaultTime: TimeOfDay(hour: 20, minute: 30),
    ),
    RoutineNotifDef(
      id: 105,
      key: 'water_evening',
      label: 'Water Reminder',
      body: 'Check your water intake. Hit 3 L before sleep.',
      defaultTime: TimeOfDay(hour: 22, minute: 30),
    ),
    RoutineNotifDef(
      id: 106,
      key: 'sleep',
      label: 'Time to Sleep',
      body: 'Wrap up. Sleep is when muscle grows and fat burns.',
      defaultTime: TimeOfDay(hour: 0, minute: 0),
    ),
  ];
}

class RoutineNotifSetting {
  final RoutineNotifDef def;
  final bool enabled;
  final TimeOfDay time;
  const RoutineNotifSetting({
    required this.def,
    required this.enabled,
    required this.time,
  });
}

class RoutineNotifNotifier extends AsyncNotifier<List<RoutineNotifSetting>> {
  late SharedPreferences _prefs;

  @override
  Future<List<RoutineNotifSetting>> build() async {
    _prefs = await SharedPreferences.getInstance();
    return _loadAll();
  }

  List<RoutineNotifSetting> _loadAll() {
    return RoutineNotifConstants.reminders.map((def) {
      final enabled = _prefs.getBool('routine_enabled_${def.key}') ?? false;
      final defaultStr =
          '${def.defaultTime.hour.toString().padLeft(2, '0')}:${def.defaultTime.minute.toString().padLeft(2, '0')}';
      final timeStr =
          _prefs.getString('routine_time_${def.key}') ?? defaultStr;
      final parts = timeStr.split(':');
      return RoutineNotifSetting(
        def: def,
        enabled: enabled,
        time: TimeOfDay(
            hour: int.parse(parts[0]), minute: int.parse(parts[1])),
      );
    }).toList();
  }

  Future<void> toggle(String key) async {
    final settings = state.value;
    if (settings == null) return;
    final setting = settings.firstWhere((s) => s.def.key == key);
    final newEnabled = !setting.enabled;

    // Optimistic update — UI reflects change immediately
    state = AsyncData(settings.map((s) {
      if (s.def.key != key) return s;
      return RoutineNotifSetting(
          def: s.def, enabled: newEnabled, time: s.time);
    }).toList());

    await _prefs.setBool('routine_enabled_$key', newEnabled);
    if (newEnabled) {
      await NotificationService.instance.scheduleRoutineReminder(
          setting.def.id, setting.def.label, setting.def.body, setting.time);
    } else {
      await NotificationService.instance
          .cancelRoutineReminder(setting.def.id);
    }
  }

  Future<void> setTime(String key, TimeOfDay time) async {
    final settings = state.value;
    if (settings == null) return;

    // Optimistic update
    state = AsyncData(settings.map((s) {
      if (s.def.key != key) return s;
      return RoutineNotifSetting(def: s.def, enabled: s.enabled, time: time);
    }).toList());

    final timeStr =
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    await _prefs.setString('routine_time_$key', timeStr);
    final enabled = _prefs.getBool('routine_enabled_$key') ?? false;
    if (enabled) {
      final def =
          RoutineNotifConstants.reminders.firstWhere((d) => d.key == key);
      await NotificationService.instance
          .scheduleRoutineReminder(def.id, def.label, def.body, time);
    }
  }
}

final routineNotifProvider =
    AsyncNotifierProvider<RoutineNotifNotifier, List<RoutineNotifSetting>>(
  RoutineNotifNotifier.new,
);
