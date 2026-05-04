import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../../shared/models/user_profile.dart';
import '../../shared/models/habit_entry.dart';
import '../../shared/models/daily_score.dart';
import '../../shared/models/workout_log.dart';
import '../../shared/models/planner_task.dart';
import '../../shared/models/meal_entry.dart';
import '../../shared/models/grocery_item.dart';
import '../../shared/models/reward_item.dart';

class IsarService {
  IsarService._();
  static final IsarService instance = IsarService._();

  Isar? _isar;

  Future<Isar> get db async {
    if (_isar != null && _isar!.isOpen) return _isar!;
    _isar = await _open();
    return _isar!;
  }

  Future<Isar> _open() async {
    final dir = await getApplicationDocumentsDirectory();
    return Isar.open(
      [
        UserProfileSchema,
        HabitEntrySchema,
        DailyScoreSchema,
        WorkoutLogSchema,
        PlannerTaskSchema,
        MealEntrySchema,
        GroceryItemSchema,
        RewardItemSchema,
      ],
      directory: dir.path,
    );
  }

  Future<UserProfile> getOrCreateProfile() async {
    final isar = await db;
    final existing = await isar.userProfiles.where().findFirst();
    if (existing != null) return existing;

    final profile = UserProfile()
      ..name = 'Padmanava'
      ..totalXp = 0
      ..currentLevel = 1
      ..currentStreak = 0
      ..longestStreak = 0
      ..lastActiveDateKey = '';

    await isar.writeTxn(() => isar.userProfiles.put(profile));
    return profile;
  }
}
