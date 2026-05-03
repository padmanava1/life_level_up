import 'package:isar/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/isar_provider.dart';
import '../../../core/utils/app_date_utils.dart';
import '../../../features/habits/providers/habits_provider.dart';
import '../../../shared/models/habit_entry.dart';
import '../../../shared/models/meal_entry.dart';

part 'meals_provider.g.dart';

class MealsState {
  final List<MealEntry> todayMeals;
  final int waterGlasses;

  const MealsState({
    required this.todayMeals,
    required this.waterGlasses,
  });

  int get totalProteinG  => todayMeals.fold(0, (s, m) => s + m.proteinG);
  int get totalCarbsG    => todayMeals.fold(0, (s, m) => s + m.carbsG);
  int get totalFatG      => todayMeals.fold(0, (s, m) => s + m.fatG);
  int get totalCalories  => todayMeals.fold(0, (s, m) => s + m.calories);
  bool get hasMacros     => todayMeals.any(
      (m) => m.proteinG > 0 || m.carbsG > 0 || m.fatG > 0 || m.calories > 0);

  List<MealEntry> get breakfast => todayMeals.where((m) => m.mealType == 'breakfast').toList();
  List<MealEntry> get lunch     => todayMeals.where((m) => m.mealType == 'lunch').toList();
  List<MealEntry> get dinner    => todayMeals.where((m) => m.mealType == 'dinner').toList();
  List<MealEntry> get snacks    => todayMeals.where((m) => m.mealType == 'snack').toList();
}

@riverpod
class MealsNotifier extends _$MealsNotifier {
  @override
  Future<MealsState> build() async {
    final isar = await ref.watch(isarDbProvider.future);
    final todayKey = AppDateUtils.todayKey();

    final sub = isar.mealEntrys.watchLazy().listen((_) => ref.invalidateSelf());
    ref.onDispose(sub.cancel);

    final meals = await isar.mealEntrys
        .filter()
        .dateKeyEqualTo(todayKey)
        .findAll();

    final prefs = await SharedPreferences.getInstance();
    final glasses = prefs.getInt('water_glasses_$todayKey') ?? 0;

    return MealsState(todayMeals: meals, waterGlasses: glasses);
  }

  Future<void> addMeal({
    required String mealType,
    required String name,
    int proteinG = 0,
    int carbsG = 0,
    int fatG = 0,
    int calories = 0,
    bool isHomemade = false,
    bool isJunk = false,
  }) async {
    final isar = await ref.read(isarDbProvider.future);
    final todayKey = AppDateUtils.todayKey();

    final entry = MealEntry()
      ..dateKey = todayKey
      ..mealType = mealType
      ..name = name
      ..proteinG = proteinG
      ..carbsG = carbsG
      ..fatG = fatG
      ..calories = calories
      ..isHomemade = isHomemade
      ..isJunk = isJunk
      ..createdAtMs = DateTime.now().millisecondsSinceEpoch;

    await isar.writeTxn(() async {
      await isar.mealEntrys.put(entry);
    });

    await _syncHabits(isar, todayKey);
  }

  Future<void> deleteMeal(Id id) async {
    final isar = await ref.read(isarDbProvider.future);
    final todayKey = AppDateUtils.todayKey();

    await isar.writeTxn(() async {
      await isar.mealEntrys.delete(id);
    });

    await _syncHabits(isar, todayKey);
  }

  Future<void> setWaterGlasses(int count) async {
    final prefs = await SharedPreferences.getInstance();
    final todayKey = AppDateUtils.todayKey();
    await prefs.setInt('water_glasses_$todayKey', count);
    ref.invalidateSelf();

    if (count >= 12) {
      final isar = await ref.read(isarDbProvider.future);
      final waterEntry = await isar.habitEntrys
          .filter()
          .dateKeyEqualTo(todayKey)
          .habitTypeEqualTo('water')
          .findFirst();
      if (waterEntry != null && !waterEntry.isDone) {
        await ref.read(habitsNotifierProvider.notifier).toggleHabit('water');
      }
    }
  }

  Future<void> _syncHabits(Isar isar, String todayKey) async {
    final meals = await isar.mealEntrys
        .filter()
        .dateKeyEqualTo(todayKey)
        .findAll();

    final habitsNotifier = ref.read(habitsNotifierProvider.notifier);

    Future<HabitEntry?> getEntry(String type) =>
        isar.habitEntrys
            .filter()
            .dateKeyEqualTo(todayKey)
            .habitTypeEqualTo(type)
            .findFirst();

    // cooking: any homemade meal → check
    final cookingEntry = await getEntry('cooking');
    final hasHomemade = meals.any((m) => m.isHomemade);
    if (hasHomemade && cookingEntry != null && !cookingEntry.isDone) {
      await habitsNotifier.toggleHabit('cooking');
    }

    // no_junk: junk meal exists → uncheck; no junk meals → re-check
    final noJunkEntry = await getEntry('no_junk');
    final hasJunk = meals.any((m) => m.isJunk);
    if (hasJunk && noJunkEntry != null && noJunkEntry.isDone) {
      await habitsNotifier.toggleHabit('no_junk');
    } else if (!hasJunk && noJunkEntry != null && !noJunkEntry.isDone) {
      await habitsNotifier.toggleHabit('no_junk');
    }

    // protein: total ≥ 120g → check; total < 120g → uncheck
    final proteinEntry = await getEntry('protein');
    final totalProtein = meals.fold(0, (s, m) => s + m.proteinG);
    if (totalProtein >= 120 && proteinEntry != null && !proteinEntry.isDone) {
      await habitsNotifier.toggleHabit('protein');
    } else if (totalProtein < 120 && proteinEntry != null && proteinEntry.isDone) {
      await habitsNotifier.toggleHabit('protein');
    }
  }
}
