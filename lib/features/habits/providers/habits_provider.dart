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

    await isar.writeTxn(() async {
      for (final habit in HabitConstants.habits) {
        final exists = await isar.habitEntrys
            .filter()
            .dateKeyEqualTo(dateKey)
            .and()
            .habitTypeEqualTo(habit.type)
            .findFirst();
        if (exists == null) {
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
    await isar.writeTxn(() async {
      var score = await isar.dailyScores.filter().dateKeyEqualTo(dateKey).findFirst();
      if (score == null) {
        score = DailyScore()
          ..dateKey = dateKey
          ..completedCount = isDone ? 1 : 0
          ..totalCount = HabitConstants.habits.length
          ..scorePercent = isDone ? (1 / HabitConstants.habits.length * 100) : 0.0
          ..totalXpEarned = isDone ? xp : 0;
      } else {
        score.completedCount = (score.completedCount + (isDone ? 1 : -1)).clamp(0, HabitConstants.habits.length);
        score.totalXpEarned = (score.totalXpEarned + (isDone ? xp : -xp)).clamp(0, 1450);
        score.scorePercent = score.completedCount / score.totalCount * 100;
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
    var profile = await isar.userProfiles.where().findFirst();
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

      profile
        ..totalXp = profile.totalXp + xp + (streakBonus ?? 0)
        ..currentLevel = XpEngine.levelForXp(profile.totalXp + xp + (streakBonus ?? 0))
        ..currentStreak = newStreak
        ..longestStreak = newStreak > profile.longestStreak ? newStreak : profile.longestStreak
        ..lastActiveDateKey = todayKey;

      await isar.writeTxn(() => isar.userProfiles.put(profile!));

      if (profile.currentLevel > oldLevel) {
        ref.read(levelUpEventProvider.notifier).state = profile.currentLevel;
      }
    } else {
      profile
        ..totalXp = (profile.totalXp - xp).clamp(0, 999999)
        ..currentLevel = XpEngine.levelForXp((profile.totalXp - xp).clamp(0, 999999));
      await isar.writeTxn(() => isar.userProfiles.put(profile!));
    }
  }

  Future<void> selectDate(String dateKey) async {
    final isar = await ref.read(isarDbProvider.future);
    final isToday = dateKey == AppDateUtils.todayKey();
    if (isToday) await _ensureHabitsExist(isar, dateKey);
    state = AsyncValue.data(await _loadState(isar, dateKey));
  }
}
