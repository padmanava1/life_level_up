import 'package:isar/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/constants/habit_constants.dart';
import '../../../core/services/isar_provider.dart';
import '../../../core/utils/app_date_utils.dart';
import '../../../core/utils/streak_calculator.dart';
import '../../../core/utils/xp_engine.dart';
import '../../../shared/models/daily_score.dart';
import '../../../shared/models/habit_entry.dart';
import '../../../shared/models/user_profile.dart';
import '../../../shared/widgets/xp_animation_overlay.dart';
import 'habits_state.dart';

part 'habits_provider.g.dart';

@riverpod
class HabitsNotifier extends _$HabitsNotifier {
  @override
  Future<HabitsState> build() async {
    final isar = await ref.watch(isarDbProvider.future);
    final todayKey = AppDateUtils.todayKey();
    await _ensureHabitsExist(isar, todayKey);
    return _loadState(isar, todayKey);
  }

  Future<void> _ensureHabitsExist(Isar isar, String dateKey) async {
    final count = await isar.habitEntrys.filter().dateKeyEqualTo(dateKey).count();
    if (count >= HabitConstants.habits.length) return;

    final existingTypes = (await isar.habitEntrys
            .filter()
            .dateKeyEqualTo(dateKey)
            .findAll())
        .map((e) => e.habitType)
        .toSet();

    await isar.writeTxn(() async {
      for (final habit in HabitConstants.habits) {
        if (!existingTypes.contains(habit.type)) {
          await isar.habitEntrys.put(
            HabitEntry()
              ..dateKey = dateKey
              ..habitType = habit.type
              ..isDone = false
              ..xpEarned = 0,
          );
        }
      }
    });
  }

  Future<HabitsState> _loadState(Isar isar, String dateKey) async {
    final entries = await isar.habitEntrys.filter().dateKeyEqualTo(dateKey).findAll();
    entries.sort((a, b) {
      final ai = HabitConstants.habits.indexWhere((h) => h.type == a.habitType);
      final bi = HabitConstants.habits.indexWhere((h) => h.type == b.habitType);
      return ai.compareTo(bi);
    });

    final score = await isar.dailyScores.filter().dateKeyEqualTo(dateKey).findFirst();
    return HabitsState(entries: entries, selectedDateKey: dateKey, dailyScore: score);
  }

  Future<void> toggleHabit(String habitType) async {
    final currentState = state.valueOrNull;
    if (currentState == null || !currentState.isToday) return;

    final isar = await ref.read(isarDbProvider.future);
    final dateKey = currentState.selectedDateKey;

    final entry = await isar.habitEntrys
        .filter()
        .dateKeyEqualTo(dateKey)
        .and()
        .habitTypeEqualTo(habitType)
        .findFirst();
    if (entry == null) return;

    final wasDone = entry.isDone;
    final xp = XpEngine.xpForHabit(habitType);

    await isar.writeTxn(() async {
      entry
        ..isDone = !wasDone
        ..xpEarned = !wasDone ? xp : 0
        ..completedAtMs = !wasDone ? DateTime.now().millisecondsSinceEpoch : null;
      await isar.habitEntrys.put(entry);
    });

    await _updateDailyScore(isar, dateKey, isDone: !wasDone, xp: xp);
    await _updateUserProfile(isar, dateKey, isDone: !wasDone, xp: xp);

    state = AsyncValue.data(await _loadState(isar, dateKey));
  }

  Future<void> _updateDailyScore(
    Isar isar,
    String dateKey, {
    required bool isDone,
    required int xp,
  }) async {
    final existingScore = await isar.dailyScores.filter().dateKeyEqualTo(dateKey).findFirst();
    await isar.writeTxn(() async {
      final DailyScore score;
      if (existingScore == null) {
        score = DailyScore()
          ..dateKey = dateKey
          ..completedCount = isDone ? 1 : 0
          ..totalCount = HabitConstants.habits.length
          ..scorePercent = isDone ? (1 / HabitConstants.habits.length * 100) : 0.0
          ..totalXpEarned = isDone ? xp : 0;
      } else {
        existingScore.completedCount =
            (existingScore.completedCount + (isDone ? 1 : -1)).clamp(0, HabitConstants.habits.length);
        existingScore.totalXpEarned =
            (existingScore.totalXpEarned + (isDone ? xp : -xp)).clamp(0, 145);
        existingScore.scorePercent = existingScore.completedCount / existingScore.totalCount * 100;
        score = existingScore;
      }
      await isar.dailyScores.put(score);
    });
  }

  Future<void> _updateUserProfile(
    Isar isar,
    String dateKey, {
    required bool isDone,
    required int xp,
  }) async {
    int? levelUpTo;

    await isar.writeTxn(() async {
      final profile = await isar.userProfiles.where().findFirst();
      if (profile == null) return;

      if (isDone) {
        final todayKey = AppDateUtils.todayKey();
        final isFirstActivityToday = profile.lastActiveDateKey != todayKey;
        final newStreak = StreakCalculator.compute(
          currentStreak: profile.currentStreak,
          lastActiveDateKey: profile.lastActiveDateKey,
          todayKey: todayKey,
        );
        final streakBonus = isFirstActivityToday ? XpEngine.streakBonusXp(newStreak) : null;
        final oldLevel = profile.currentLevel;
        final newXp = profile.totalXp + xp + (streakBonus ?? 0);
        final newLevel = XpEngine.levelForXp(newXp);

        profile
          ..totalXp = newXp
          ..currentLevel = newLevel
          ..currentStreak = newStreak
          ..longestStreak = newStreak > profile.longestStreak ? newStreak : profile.longestStreak
          ..lastActiveDateKey = todayKey;

        await isar.userProfiles.put(profile);

        if (newLevel > oldLevel) levelUpTo = newLevel;
      } else {
        final newXp = (profile.totalXp - xp).clamp(0, 999999);
        profile
          ..totalXp = newXp
          ..currentLevel = XpEngine.levelForXp(newXp);
        await isar.userProfiles.put(profile);
      }
    });

    if (levelUpTo != null) {
      ref.read(levelUpEventProvider.notifier).state = levelUpTo;
    }
  }

  Future<void> selectDate(String dateKey) async {
    final isar = await ref.read(isarDbProvider.future);
    final isToday = dateKey == AppDateUtils.todayKey();
    if (isToday) await _ensureHabitsExist(isar, dateKey);
    state = AsyncValue.data(await _loadState(isar, dateKey));
  }
}
