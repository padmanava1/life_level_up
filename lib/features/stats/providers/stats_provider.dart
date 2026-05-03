import 'package:isar/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/services/isar_provider.dart';
import '../../../core/utils/app_date_utils.dart';
import '../../../shared/models/daily_score.dart';
import '../../../shared/models/habit_entry.dart';
import '../../../shared/models/meal_entry.dart';
import '../../../shared/models/user_profile.dart';
import '../../../shared/models/workout_log.dart';

part 'stats_provider.g.dart';

class StatsState {
  // Overview
  final List<({String dateKey, int xp})> xpPerDay;
  final List<String> dateKeys;
  final int currentStreak;
  final int longestStreak;
  final int currentLevel;
  final int totalXp;

  // Habits
  final List<({String dateKey, String habitType, bool isDone})> habitHistory;
  final double overallCompletionPercent;

  // Fitness
  final List<({String dateKey, int count})> workoutsPerDay;
  final int totalWorkouts;

  // Nutrition
  final List<({String dateKey, int proteinG})> proteinPerDay;
  final double avgDailyProteinG;
  final int totalHomemade;
  final int totalJunk;

  const StatsState({
    required this.xpPerDay,
    required this.dateKeys,
    required this.currentStreak,
    required this.longestStreak,
    required this.currentLevel,
    required this.totalXp,
    required this.habitHistory,
    required this.overallCompletionPercent,
    required this.workoutsPerDay,
    required this.totalWorkouts,
    required this.proteinPerDay,
    required this.avgDailyProteinG,
    required this.totalHomemade,
    required this.totalJunk,
  });
}

@riverpod
class StatsNotifier extends _$StatsNotifier {
  @override
  Future<StatsState> build({required bool isThirtyDay}) async {
    final isar = await ref.watch(isarDbProvider.future);
    final days = isThirtyDay ? 30 : 7;
    final today = DateTime.now();
    final todayKey = AppDateUtils.todayKey();
    final dateKeys = List.generate(
      days,
      (i) => AppDateUtils.toDateKey(today.subtract(Duration(days: days - 1 - i))),
    );
    final rangeStart = dateKeys.first;

    // --- Overview ---
    final scores = await isar.dailyScores
        .filter()
        .dateKeyBetween(rangeStart, todayKey)
        .findAll();
    final scoreMap = {for (final s in scores) s.dateKey: s.totalXpEarned};
    final xpPerDay = dateKeys
        .map((k) => (dateKey: k, xp: scoreMap[k] ?? 0))
        .toList();

    final profile = await isar.userProfiles.where().findFirst();
    final currentStreak = profile?.currentStreak ?? 0;
    final longestStreak = profile?.longestStreak ?? 0;
    final currentLevel = profile?.currentLevel ?? 1;
    final totalXp = profile?.totalXp ?? 0;

    // --- Habits ---
    final habitEntries = await isar.habitEntrys
        .filter()
        .dateKeyBetween(rangeStart, todayKey)
        .findAll();
    final habitHistory = habitEntries
        .map((e) => (
              dateKey: e.dateKey,
              habitType: e.habitType,
              isDone: e.isDone,
            ))
        .toList();
    final overallCompletionPercent = habitEntries.isEmpty
        ? 0.0
        : habitEntries.where((e) => e.isDone).length /
            habitEntries.length *
            100.0;

    // --- Fitness ---
    final workoutLogs = await isar.workoutLogs
        .filter()
        .dateKeyBetween(rangeStart, todayKey)
        .findAll();
    final workoutCountMap = <String, int>{};
    for (final log in workoutLogs) {
      workoutCountMap[log.dateKey] = (workoutCountMap[log.dateKey] ?? 0) + 1;
    }
    final workoutsPerDay = dateKeys
        .map((k) => (dateKey: k, count: workoutCountMap[k] ?? 0))
        .toList();
    final totalWorkouts = workoutLogs.length;

    // --- Nutrition ---
    final mealEntries = await isar.mealEntrys
        .filter()
        .dateKeyBetween(rangeStart, todayKey)
        .findAll();
    final proteinByDay = <String, int>{};
    for (final meal in mealEntries) {
      proteinByDay[meal.dateKey] =
          (proteinByDay[meal.dateKey] ?? 0) + meal.proteinG;
    }
    final proteinPerDay = dateKeys
        .map((k) => (dateKey: k, proteinG: proteinByDay[k] ?? 0))
        .toList();
    final daysWithMeals = proteinByDay.keys.length;
    final avgDailyProteinG = daysWithMeals == 0
        ? 0.0
        : proteinByDay.values.fold(0, (s, v) => s + v) / daysWithMeals;
    final totalHomemade = mealEntries.where((m) => m.isHomemade).length;
    final totalJunk = mealEntries.where((m) => m.isJunk).length;

    return StatsState(
      xpPerDay: xpPerDay,
      dateKeys: dateKeys,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      currentLevel: currentLevel,
      totalXp: totalXp,
      habitHistory: habitHistory,
      overallCompletionPercent: overallCompletionPercent,
      workoutsPerDay: workoutsPerDay,
      totalWorkouts: totalWorkouts,
      proteinPerDay: proteinPerDay,
      avgDailyProteinG: avgDailyProteinG,
      totalHomemade: totalHomemade,
      totalJunk: totalJunk,
    );
  }
}
