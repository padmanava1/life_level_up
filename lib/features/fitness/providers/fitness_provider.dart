import 'package:isar/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/services/isar_provider.dart';
import '../../../core/utils/app_date_utils.dart';
import '../../../features/habits/providers/habits_provider.dart';
import '../../../shared/models/habit_entry.dart';
import '../../../shared/models/workout_log.dart';

part 'fitness_provider.g.dart';

class FitnessState {
  final List<WorkoutLog> todayLogs;
  final Map<String, List<WorkoutLog>> pastWeekLogs; // dateKey → logs

  const FitnessState({
    required this.todayLogs,
    required this.pastWeekLogs,
  });

  int get todayCount => todayLogs.length;
}

@riverpod
class FitnessNotifier extends _$FitnessNotifier {
  @override
  Future<FitnessState> build() async {
    final isar = await ref.watch(isarDbProvider.future);
    final todayKey = AppDateUtils.todayKey();

    final sub =
        isar.workoutLogs.watchLazy().listen((_) => ref.invalidateSelf());
    ref.onDispose(sub.cancel);

    final today = DateTime.now();
    final past7Keys = List.generate(
        7, (i) => AppDateUtils.toDateKey(today.subtract(Duration(days: i + 1))));

    final todayLogs = await isar.workoutLogs
        .filter()
        .dateKeyEqualTo(todayKey)
        .findAll();

    final pastWeekLogs = <String, List<WorkoutLog>>{};
    for (final key in past7Keys) {
      final logs =
          await isar.workoutLogs.filter().dateKeyEqualTo(key).findAll();
      if (logs.isNotEmpty) pastWeekLogs[key] = logs;
    }

    return FitnessState(todayLogs: todayLogs, pastWeekLogs: pastWeekLogs);
  }

  Future<void> addWorkout({
    required String exerciseName,
    required bool isCardio,
    int sets = 0,
    int reps = 0,
    int durationMinutes = 0,
  }) async {
    final isar = await ref.read(isarDbProvider.future);
    final todayKey = AppDateUtils.todayKey();

    // Count existing logs before adding to detect first-log-today
    final existingCount = await isar.workoutLogs
        .filter()
        .dateKeyEqualTo(todayKey)
        .count();
    final isFirstToday = existingCount == 0;

    final log = WorkoutLog()
      ..dateKey = todayKey
      ..exerciseName = exerciseName
      ..isCardio = isCardio
      ..sets = sets
      ..reps = reps
      ..durationMinutes = durationMinutes
      ..loggedAtMs = DateTime.now().millisecondsSinceEpoch;

    await isar.writeTxn(() async {
      await isar.workoutLogs.put(log);
    });

    // Auto-check workout habit on first log of the day
    if (isFirstToday) {
      final workoutEntry = await isar.habitEntrys
          .filter()
          .dateKeyEqualTo(todayKey)
          .habitTypeEqualTo('workout')
          .findFirst();
      if (workoutEntry != null && !workoutEntry.isDone) {
        await ref
            .read(habitsNotifierProvider.notifier)
            .toggleHabit('workout');
      }
    }
  }

  Future<void> deleteWorkout(Id id) async {
    final isar = await ref.read(isarDbProvider.future);
    await isar.writeTxn(() async {
      await isar.workoutLogs.delete(id);
    });
  }
}
