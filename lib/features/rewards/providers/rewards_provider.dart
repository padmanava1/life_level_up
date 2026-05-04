import 'package:isar/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/constants/habit_constants.dart';
import '../../../core/services/isar_provider.dart';
import '../../../shared/models/habit_entry.dart';
import '../../../shared/models/meal_entry.dart';
import '../../../shared/models/reward_item.dart';
import '../../../shared/models/user_profile.dart';
import '../../../shared/models/workout_log.dart';

part 'rewards_provider.g.dart';

class Achievement {
  final String id;
  final String emoji;
  final String name;
  final String description;
  final bool isUnlocked;

  const Achievement({
    required this.id,
    required this.emoji,
    required this.name,
    required this.description,
    required this.isUnlocked,
  });
}

class RewardsState {
  final List<RewardItem> rewards;
  final List<Achievement> achievements;
  final int totalXp;

  const RewardsState({
    required this.rewards,
    required this.achievements,
    required this.totalXp,
  });
}

@riverpod
class RewardsNotifier extends _$RewardsNotifier {
  @override
  Future<RewardsState> build() async {
    final isar = await ref.watch(isarDbProvider.future);

    final sub1 = isar.rewardItems.watchLazy().listen((_) => ref.invalidateSelf());
    final sub2 = isar.userProfiles.watchLazy().listen((_) => ref.invalidateSelf());
    final sub3 = isar.habitEntrys.watchLazy().listen((_) => ref.invalidateSelf());
    final sub4 = isar.workoutLogs.watchLazy().listen((_) => ref.invalidateSelf());
    final sub5 = isar.mealEntrys.watchLazy().listen((_) => ref.invalidateSelf());
    ref.onDispose(() {
      sub1.cancel();
      sub2.cancel();
      sub3.cancel();
      sub4.cancel();
      sub5.cancel();
    });

    final rewards = await isar.rewardItems.where().findAll()
      ..sort((a, b) => a.createdAtMs.compareTo(b.createdAtMs));

    final profile = await isar.userProfiles.where().findFirst();
    final totalXp = profile?.totalXp ?? 0;
    final currentLevel = profile?.currentLevel ?? 1;
    final longestStreak = profile?.longestStreak ?? 0;

    final doneEntries = await isar.habitEntrys
        .filter()
        .isDoneEqualTo(true)
        .findAll();
    final hasAnyDoneHabit = doneEntries.isNotEmpty;

    // Iron Will: any dateKey where ≥10 habits are done
    final countByDate = <String, int>{};
    for (final e in doneEntries) {
      countByDate[e.dateKey] = (countByDate[e.dateKey] ?? 0) + 1;
    }
    final ironWill = countByDate.values.any((c) => c >= HabitConstants.habits.length);

    final hasWorkout = await isar.workoutLogs.where().findFirst() != null;
    final hasMeal = await isar.mealEntrys.where().findFirst() != null;

    final achievements = _buildAchievements(
      hasAnyDoneHabit: hasAnyDoneHabit,
      totalXp: totalXp,
      currentLevel: currentLevel,
      longestStreak: longestStreak,
      ironWill: ironWill,
      hasWorkout: hasWorkout,
      hasMeal: hasMeal,
    );

    return RewardsState(rewards: rewards, achievements: achievements, totalXp: totalXp);
  }

  List<Achievement> _buildAchievements({
    required bool hasAnyDoneHabit,
    required int totalXp,
    required int currentLevel,
    required int longestStreak,
    required bool ironWill,
    required bool hasWorkout,
    required bool hasMeal,
  }) {
    return [
      Achievement(
        id: 'first_steps',
        emoji: '🌟',
        name: 'First Steps',
        description: 'Complete your first habit',
        isUnlocked: hasAnyDoneHabit,
      ),
      Achievement(
        id: 'century_club',
        emoji: '💯',
        name: 'Century Club',
        description: 'Reach 100 XP',
        isUnlocked: totalXp >= 100,
      ),
      Achievement(
        id: 'high_achiever',
        emoji: '🏆',
        name: 'High Achiever',
        description: 'Reach 500 XP',
        isUnlocked: totalXp >= 500,
      ),
      Achievement(
        id: 'rising_star',
        emoji: '⭐',
        name: 'Rising Star',
        description: 'Reach Level 2',
        isUnlocked: currentLevel >= 2,
      ),
      Achievement(
        id: 'focused',
        emoji: '🎯',
        name: 'Focused',
        description: 'Reach Level 3',
        isUnlocked: currentLevel >= 3,
      ),
      Achievement(
        id: 'champion',
        emoji: '🥇',
        name: 'Champion',
        description: 'Reach Level 4',
        isUnlocked: currentLevel >= 4,
      ),
      Achievement(
        id: 'elite',
        emoji: '👑',
        name: 'Elite',
        description: 'Reach Level 5',
        isUnlocked: currentLevel >= 5,
      ),
      Achievement(
        id: 'on_a_roll',
        emoji: '🔥',
        name: 'On a Roll',
        description: 'Maintain a 3-day streak',
        isUnlocked: longestStreak >= 3,
      ),
      Achievement(
        id: 'streak_week',
        emoji: '📅',
        name: 'Streak Week',
        description: 'Maintain a 7-day streak',
        isUnlocked: longestStreak >= 7,
      ),
      Achievement(
        id: 'monthly_warrior',
        emoji: '⚡',
        name: 'Monthly Warrior',
        description: 'Maintain a 30-day streak',
        isUnlocked: longestStreak >= 30,
      ),
      Achievement(
        id: 'iron_will',
        emoji: '💪',
        name: 'Iron Will',
        description: 'Complete all 10 habits in one day',
        isUnlocked: ironWill,
      ),
      Achievement(
        id: 'gym_rat',
        emoji: '🏋️',
        name: 'Gym Rat',
        description: 'Log your first workout',
        isUnlocked: hasWorkout,
      ),
      Achievement(
        id: 'meal_prep_pro',
        emoji: '🍳',
        name: 'Meal Prep Pro',
        description: 'Log your first meal',
        isUnlocked: hasMeal,
      ),
    ];
  }

  Future<void> addReward(String name, int costXp) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || costXp <= 0) return;
    final isar = await ref.read(isarDbProvider.future);
    final item = RewardItem()
      ..name = trimmed
      ..costXp = costXp
      ..isRedeemed = false
      ..createdAtMs = DateTime.now().millisecondsSinceEpoch;
    await isar.writeTxn(() => isar.rewardItems.put(item));
  }

  Future<void> deleteReward(Id id) async {
    final isar = await ref.read(isarDbProvider.future);
    await isar.writeTxn(() => isar.rewardItems.delete(id));
  }

  Future<void> redeemReward(Id id) async {
    final isar = await ref.read(isarDbProvider.future);
    await isar.writeTxn(() async {
      final item = await isar.rewardItems.get(id);
      if (item == null || item.isRedeemed) return;
      item.isRedeemed = true;
      await isar.rewardItems.put(item);
    });
  }
}
