import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/habit_constants.dart';
import '../../../core/services/notification_service.dart';

part 'notification_settings_provider.g.dart';

class NotificationSetting {
  final String habitType;
  final bool enabled;
  final TimeOfDay time;

  const NotificationSetting({
    required this.habitType,
    required this.enabled,
    required this.time,
  });
}

@riverpod
class NotificationSettingsNotifier extends _$NotificationSettingsNotifier {
  late SharedPreferences _prefs;

  @override
  Future<List<NotificationSetting>> build() async {
    _prefs = await SharedPreferences.getInstance();
    return HabitConstants.habits.map((def) {
      final enabled =
          _prefs.getBool('notif_enabled_${def.type}') ?? false;
      final timeStr =
          _prefs.getString('notif_time_${def.type}') ?? '08:00';
      final parts = timeStr.split(':');
      return NotificationSetting(
        habitType: def.type,
        enabled: enabled,
        time: TimeOfDay(
          hour: int.parse(parts[0]),
          minute: int.parse(parts[1]),
        ),
      );
    }).toList();
  }

  Future<void> toggleHabit(String habitType) async {
    final settings = await future;
    final setting =
        settings.firstWhere((s) => s.habitType == habitType);
    final newEnabled = !setting.enabled;

    await _prefs.setBool('notif_enabled_$habitType', newEnabled);

    if (newEnabled) {
      await NotificationService.instance
          .scheduleHabitReminder(habitType, setting.time);
    } else {
      await NotificationService.instance.cancelHabitReminder(habitType);
    }

    ref.invalidateSelf();
  }

  Future<void> setTime(String habitType, TimeOfDay time) async {
    final timeStr =
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    await _prefs.setString('notif_time_$habitType', timeStr);

    final enabled =
        _prefs.getBool('notif_enabled_$habitType') ?? false;
    if (enabled) {
      await NotificationService.instance
          .scheduleHabitReminder(habitType, time);
    }

    ref.invalidateSelf();
  }
}
