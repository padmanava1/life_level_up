# Phase 3a — Meals & Nutrition Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the Meals & Nutrition module — meal logging with optional macros, water tracking, and auto-checking of four existing habits (protein, water, no_junk, cooking).

**Architecture:** Feature-first Flutter following Phase 1/2 patterns exactly. One new Isar collection (MealEntry). Water count in SharedPreferences. Auto-habit checks run inside MealsNotifier after every add/delete. No new routes needed — replaces the existing stub MealsScreen.

**Tech Stack:** Flutter + Riverpod (@riverpod codegen) + Isar 3.x + shared_preferences (already installed).

---

## File Map

```
lib/
  shared/models/
    meal_entry.dart              CREATE — Isar @collection
    meal_entry.g.dart            GENERATED
  core/services/
    isar_service.dart            MODIFY — add MealEntrySchema
  features/meals/
    providers/
      meals_provider.dart        CREATE — MealsState + MealsNotifier
      meals_provider.g.dart      GENERATED
    widgets/
      meal_entry_tile.dart       CREATE — Dismissible tile with name, macros, tags
      macro_summary_bar.dart     CREATE — four chips: protein/carbs/fat/kcal
      water_tracker_row.dart     CREATE — glass counter with +/− buttons
      add_meal_sheet.dart        CREATE — bottom sheet form
    screens/
      meals_screen.dart          MODIFY — replace ComingSoonCard stub
```

---

## Task 1: MealEntry Isar Model

**Files:**
- Create: `lib/shared/models/meal_entry.dart`

- [ ] **Step 1: Create `lib/shared/models/meal_entry.dart`**

```dart
import 'package:isar/isar.dart';

part 'meal_entry.g.dart';

@collection
class MealEntry {
  Id id = Isar.autoIncrement;

  @Index()
  late String dateKey; // 'YYYY-MM-DD'

  late String mealType;   // 'breakfast' | 'lunch' | 'dinner' | 'snack'
  late String name;
  late int proteinG;      // 0 if not tracked
  late int carbsG;        // 0 if not tracked
  late int fatG;          // 0 if not tracked
  late int calories;      // 0 if not tracked
  late bool isHomemade;
  late bool isJunk;
  late int createdAtMs;   // milliseconds since epoch
}
```

- [ ] **Step 2: Commit**

```bash
git add lib/shared/models/meal_entry.dart
git commit -m "feat: add MealEntry Isar model"
```

---

## Task 2: Code Generation + IsarService Update

**Files:**
- Generated: `lib/shared/models/meal_entry.g.dart`
- Modify: `lib/core/services/isar_service.dart`

- [ ] **Step 1: Run build_runner**

```bash
cd /Users/apple/StudioProjects/life_level_up && dart run build_runner build --delete-conflicting-outputs
```

Expected: `lib/shared/models/meal_entry.g.dart` appears.

- [ ] **Step 2: Update `lib/core/services/isar_service.dart`**

Add the import and schema. Full updated file:

```dart
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../../shared/models/user_profile.dart';
import '../../shared/models/habit_entry.dart';
import '../../shared/models/daily_score.dart';
import '../../shared/models/workout_log.dart';
import '../../shared/models/planner_task.dart';
import '../../shared/models/meal_entry.dart';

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
```

- [ ] **Step 3: Commit**

```bash
git add lib/shared/models/meal_entry.g.dart lib/core/services/isar_service.dart
git commit -m "feat: generate MealEntry schema, add to IsarService"
```

---

## Task 3: MealsState + MealsNotifier

**Files:**
- Create: `lib/features/meals/providers/meals_provider.dart`
- Generated: `lib/features/meals/providers/meals_provider.g.dart`

- [ ] **Step 1: Create `lib/features/meals/providers/meals_provider.dart`**

```dart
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

  // Syncs cooking, no_junk, and protein habits based on current meal state.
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
```

- [ ] **Step 2: Run build_runner**

```bash
cd /Users/apple/StudioProjects/life_level_up && dart run build_runner build --delete-conflicting-outputs
```

Expected: `lib/features/meals/providers/meals_provider.g.dart` created.

- [ ] **Step 3: Commit**

```bash
git add lib/features/meals/providers/
git commit -m "feat: add MealsState and MealsNotifier with auto-habit sync"
```

---

## Task 4: MealEntryTile + MacroSummaryBar

**Files:**
- Create: `lib/features/meals/widgets/meal_entry_tile.dart`
- Create: `lib/features/meals/widgets/macro_summary_bar.dart`

- [ ] **Step 1: Create `lib/features/meals/widgets/meal_entry_tile.dart`**

```dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/meal_entry.dart';
import '../../../shared/widgets/app_card.dart';

class MealEntryTile extends StatelessWidget {
  final MealEntry meal;
  final VoidCallback onDelete;

  const MealEntryTile({super.key, required this.meal, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final hasMacros =
        meal.proteinG > 0 || meal.carbsG > 0 || meal.fatG > 0 || meal.calories > 0;

    final tile = AppCard(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(meal.name, style: AppTextStyles.titleMedium),
          if (hasMacros) ...[
            const SizedBox(height: 2),
            Text(
              _macroLine(),
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
            ),
          ],
          if (meal.isHomemade || meal.isJunk) ...[
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                if (meal.isHomemade) _Tag(label: '🏠 Homemade'),
                if (meal.isHomemade && meal.isJunk)
                  const SizedBox(width: AppSpacing.xs),
                if (meal.isJunk) _Tag(label: '🍔 Junk food'),
              ],
            ),
          ],
        ],
      ),
    );

    return Dismissible(
      key: Key('meal_${meal.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(AppSpacing.md),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: tile,
    );
  }

  String _macroLine() {
    final parts = <String>[];
    if (meal.proteinG > 0) parts.add('${meal.proteinG}g protein');
    if (meal.carbsG > 0) parts.add('${meal.carbsG}g carbs');
    if (meal.calories > 0) parts.add('${meal.calories} kcal');
    return parts.join(' · ');
  }
}

class _Tag extends StatelessWidget {
  final String label;
  const _Tag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppSpacing.xs),
      ),
      child: Text(label, style: AppTextStyles.labelSmall),
    );
  }
}
```

- [ ] **Step 2: Create `lib/features/meals/widgets/macro_summary_bar.dart`**

```dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

class MacroSummaryBar extends StatelessWidget {
  final int proteinG;
  final int carbsG;
  final int fatG;
  final int calories;

  const MacroSummaryBar({
    super.key,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.calories,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Row(
        children: [
          _MacroChip(label: '🥩 ${proteinG}g', sublabel: 'protein'),
          const SizedBox(width: AppSpacing.sm),
          _MacroChip(label: '🍞 ${carbsG}g', sublabel: 'carbs'),
          const SizedBox(width: AppSpacing.sm),
          _MacroChip(label: '🧈 ${fatG}g', sublabel: 'fat'),
          const SizedBox(width: AppSpacing.sm),
          _MacroChip(label: '🔥 $calories', sublabel: 'kcal'),
        ],
      ),
    );
  }
}

class _MacroChip extends StatelessWidget {
  final String label;
  final String sublabel;

  const _MacroChip({required this.label, required this.sublabel});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.xs, horizontal: AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(AppSpacing.sm),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(label,
                style: AppTextStyles.labelSmall
                    .copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center),
            Text(sublabel,
                style: AppTextStyles.labelSmall
                    .copyWith(color: AppColors.textMuted),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 3: Commit**

```bash
git add lib/features/meals/widgets/meal_entry_tile.dart lib/features/meals/widgets/macro_summary_bar.dart
git commit -m "feat: add MealEntryTile and MacroSummaryBar widgets"
```

---

## Task 5: WaterTrackerRow + AddMealSheet

**Files:**
- Create: `lib/features/meals/widgets/water_tracker_row.dart`
- Create: `lib/features/meals/widgets/add_meal_sheet.dart`

- [ ] **Step 1: Create `lib/features/meals/widgets/water_tracker_row.dart`**

```dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

class WaterTrackerRow extends StatelessWidget {
  final int glasses; // current count (0–12)
  final ValueChanged<int> onChanged;

  const WaterTrackerRow({
    super.key,
    required this.glasses,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final litres = (glasses * 0.25).toStringAsFixed(1);

    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Row(
        children: [
          const Text('💧', style: TextStyle(fontSize: 20)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              '$glasses / 12 glasses (${litres}ℓ)',
              style: AppTextStyles.bodyLarge,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.remove_rounded),
            color: glasses > 0 ? AppColors.accent : AppColors.textMuted,
            onPressed: glasses > 0 ? () => onChanged(glasses - 1) : null,
          ),
          IconButton(
            icon: const Icon(Icons.add_rounded),
            color: glasses < 12 ? AppColors.accent : AppColors.textMuted,
            onPressed: glasses < 12 ? () => onChanged(glasses + 1) : null,
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: Create `lib/features/meals/widgets/add_meal_sheet.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../providers/meals_provider.dart';

class AddMealSheet extends ConsumerStatefulWidget {
  final String initialMealType;
  const AddMealSheet({super.key, this.initialMealType = 'breakfast'});

  @override
  ConsumerState<AddMealSheet> createState() => _AddMealSheetState();
}

class _AddMealSheetState extends ConsumerState<AddMealSheet> {
  final _nameController     = TextEditingController();
  final _proteinController  = TextEditingController();
  final _carbsController    = TextEditingController();
  final _fatController      = TextEditingController();
  final _caloriesController = TextEditingController();

  late String _mealType;
  bool _isHomemade = false;
  bool _isJunk     = false;
  bool _isLoading  = false;

  @override
  void initState() {
    super.initState();
    _mealType = widget.initialMealType;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _caloriesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(mealsNotifierProvider.notifier).addMeal(
            mealType: _mealType,
            name: name,
            proteinG:  int.tryParse(_proteinController.text)  ?? 0,
            carbsG:    int.tryParse(_carbsController.text)    ?? 0,
            fatG:      int.tryParse(_fatController.text)      ?? 0,
            calories:  int.tryParse(_caloriesController.text) ?? 0,
            isHomemade: _isHomemade,
            isJunk:     _isJunk,
          );
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.lg,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add Meal', style: AppTextStyles.titleLarge),
            const SizedBox(height: AppSpacing.md),
            // Meal type chips
            Wrap(
              spacing: AppSpacing.sm,
              children: ['breakfast', 'lunch', 'dinner', 'snack'].map((t) {
                return ChoiceChip(
                  label: Text(_capitalize(t)),
                  selected: _mealType == t,
                  onSelected: (_) => setState(() => _mealType = t),
                  selectedColor: AppColors.accent,
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Meal name',
                hintText: 'e.g. Chicken rice, Oats',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Macros (optional)',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _proteinController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Protein (g)'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: TextField(
                    controller: _carbsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Carbs (g)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _fatController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Fat (g)'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: TextField(
                    controller: _caloriesController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Calories'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            SwitchListTile(
              value: _isHomemade,
              onChanged: (v) => setState(() => _isHomemade = v),
              title: const Text('🏠 Homemade'),
              activeColor: AppColors.accent,
              contentPadding: EdgeInsets.zero,
            ),
            SwitchListTile(
              value: _isJunk,
              onChanged: (v) => setState(() => _isJunk = v),
              title: const Text('🍔 Junk food'),
              activeColor: AppColors.error,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(vertical: AppSpacing.md),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Add Meal'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
```

- [ ] **Step 3: Commit**

```bash
git add lib/features/meals/widgets/water_tracker_row.dart lib/features/meals/widgets/add_meal_sheet.dart
git commit -m "feat: add WaterTrackerRow and AddMealSheet widgets"
```

---

## Task 6: MealsScreen

**Files:**
- Modify: `lib/features/meals/screens/meals_screen.dart` (replace stub)

- [ ] **Step 1: Replace `lib/features/meals/screens/meals_screen.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/meal_entry.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../providers/meals_provider.dart';
import '../widgets/add_meal_sheet.dart';
import '../widgets/macro_summary_bar.dart';
import '../widgets/meal_entry_tile.dart';
import '../widgets/water_tracker_row.dart';

class MealsScreen extends ConsumerWidget {
  const MealsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mealsAsync = ref.watch(mealsNotifierProvider);

    return AppScaffold(
      body: mealsAsync.when(
        loading: () => const _MealsLoading(),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (state) => _MealsBody(state: state),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: AppColors.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (_) => const AddMealSheet(),
        ),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

class _MealsBody extends ConsumerWidget {
  final MealsState state;
  const _MealsBody({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          backgroundColor: AppColors.background,
          pinned: true,
          expandedHeight: 0,
          elevation: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Meals & Nutrition', style: AppTextStyles.titleLarge),
              Text(
                '${state.todayMeals.length} meal${state.todayMeals.length == 1 ? '' : 's'} today',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        if (state.hasMacros)
          SliverToBoxAdapter(
            child: MacroSummaryBar(
              proteinG: state.totalProteinG,
              carbsG: state.totalCarbsG,
              fatG: state.totalFatG,
              calories: state.totalCalories,
            ),
          ),
        SliverToBoxAdapter(
          child: WaterTrackerRow(
            glasses: state.waterGlasses,
            onChanged: (v) =>
                ref.read(mealsNotifierProvider.notifier).setWaterGlasses(v),
          ),
        ),
        const SliverToBoxAdapter(
          child: Divider(height: 1, color: AppColors.surfaceAlt),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.md),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _MealSection(
                title: '🌅 Breakfast',
                meals: state.breakfast,
                onAddTap: () => _openSheet(context, 'breakfast'),
                onDelete: (id) => ref
                    .read(mealsNotifierProvider.notifier)
                    .deleteMeal(id),
              ),
              _MealSection(
                title: '☀️ Lunch',
                meals: state.lunch,
                onAddTap: () => _openSheet(context, 'lunch'),
                onDelete: (id) => ref
                    .read(mealsNotifierProvider.notifier)
                    .deleteMeal(id),
              ),
              _MealSection(
                title: '🌙 Dinner',
                meals: state.dinner,
                onAddTap: () => _openSheet(context, 'dinner'),
                onDelete: (id) => ref
                    .read(mealsNotifierProvider.notifier)
                    .deleteMeal(id),
              ),
              _MealSection(
                title: '🍎 Snacks',
                meals: state.snacks,
                onAddTap: () => _openSheet(context, 'snack'),
                onDelete: (id) => ref
                    .read(mealsNotifierProvider.notifier)
                    .deleteMeal(id),
              ),
              const SizedBox(height: AppSpacing.xxl + 72),
            ]),
          ),
        ),
      ],
    );
  }

  void _openSheet(BuildContext context, String mealType) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AddMealSheet(initialMealType: mealType),
    );
  }
}

class _MealSection extends StatelessWidget {
  final String title;
  final List<MealEntry> meals;
  final VoidCallback onAddTap;
  final void Function(int id) onDelete;

  const _MealSection({
    required this.title,
    required this.meals,
    required this.onAddTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(title, style: AppTextStyles.titleMedium),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.add_rounded, size: 20),
              color: AppColors.accent,
              onPressed: onAddTap,
            ),
          ],
        ),
        ...meals.map((m) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: MealEntryTile(
                meal: m,
                onDelete: () {
                  onDelete(m.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Meal deleted')),
                  );
                },
              ),
            )),
        const SizedBox(height: AppSpacing.sm),
      ],
    );
  }
}

class _MealsLoading extends StatelessWidget {
  const _MealsLoading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: List.generate(
          4,
          (i) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: const LoadingShimmer(height: 64),
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Build to verify compilation**

```bash
cd /Users/apple/StudioProjects/life_level_up && flutter build apk --debug 2>&1 | tail -5
```

Expected: `✓ Built build/app/outputs/flutter-apk/app-debug.apk`

Fix any compilation errors before committing.

- [ ] **Step 3: Commit**

```bash
git add lib/features/meals/screens/meals_screen.dart
git commit -m "feat: Phase 3a complete — Meals & Nutrition screen with macros, water tracking, habit auto-checks"
```

---

## Self-Review

**Spec coverage:**
- MealEntry Isar model — Task 1 ✓
- build_runner + IsarService MealEntrySchema — Task 2 ✓
- MealsState (breakfast/lunch/dinner/snacks grouping, totals, hasMacros) — Task 3 ✓
- MealsNotifier addMeal / deleteMeal / setWaterGlasses — Task 3 ✓
- Auto-habit sync: cooking, no_junk, protein — Task 3 `_syncHabits` ✓
- Auto-habit sync: water at 12 glasses — Task 3 `setWaterGlasses` ✓
- MacroSummaryBar (hidden when no macros) — Tasks 4 + 6 ✓
- WaterTrackerRow (0–12, disabled buttons at limits) — Task 5 ✓
- AddMealSheet (type selector, name, macros 2×2, homemade/junk toggles) — Task 5 ✓
- MealsScreen (FAB + section + buttons open AddMealSheet with pre-selected type) — Task 6 ✓
- MealEntryTile (swipe-to-delete, macro line, tags) — Task 4 ✓
- Section `+` buttons open sheet with pre-selected meal type — Task 6 ✓

**Type consistency:**
- `MealsNotifier.addMeal(mealType, name, proteinG, carbsG, fatG, calories, isHomemade, isJunk)` matches `AddMealSheet._submit()` call ✓
- `MealsNotifier.deleteMeal(Id id)` matches `_MealSection.onDelete` and `MealEntryTile.onDelete` calls ✓
- `MealsNotifier.setWaterGlasses(int count)` matches `WaterTrackerRow.onChanged` call ✓
- `MealsState.waterGlasses` matches `WaterTrackerRow.glasses` param ✓
- `mealsNotifierProvider` used consistently across all widgets ✓
