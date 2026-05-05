# LifeLevelUp Phase 2 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build Phase 2 — Fitness workout logging (auto-XP), Daily Planner (morning/afternoon/evening tasks), per-habit notification reminders, and a real More screen.

**Architecture:** Feature-first Flutter following Phase 1 patterns exactly. Two new Isar collections (WorkoutLog, PlannerTask). SharedPreferences for notification on/off + time settings. Fitness auto-checks the "Workout" habit on first log of the day. No tests per user preference.

**Tech Stack:** Same as Phase 1 + `timezone ^0.9.4` (required by flutter_local_notifications for daily scheduled notifications).

---

## File Map

```
lib/
  shared/models/
    workout_log.dart           CREATE — Isar @collection: dateKey, exerciseName, isCardio, sets, reps, durationMinutes, loggedAtMs
    planner_task.dart          CREATE — Isar @collection: dateKey, title, timeBlock, isDone, createdAtMs
  core/
    services/
      isar_service.dart        MODIFY — add WorkoutLogSchema + PlannerTaskSchema to Isar.open()
      notification_service.dart  CREATE — scheduleHabitReminder() + cancelHabitReminder() singleton
  features/
    fitness/
      screens/
        fitness_screen.dart    MODIFY — replace stub with full ConsumerWidget + FAB
      providers/
        fitness_provider.dart  CREATE — FitnessState + FitnessNotifier (@riverpod)
        fitness_provider.g.dart  GENERATED
      widgets/
        workout_log_tile.dart  CREATE — dismissible tile with exercise name + detail
        add_workout_sheet.dart CREATE — bottom sheet form (name, type toggle, sets/reps or duration)
    planner/
      screens/
        planner_screen.dart    CREATE — PlannerScreen ConsumerWidget
      providers/
        planner_provider.dart  CREATE — PlannerState + PlannerNotifier (@riverpod)
        planner_provider.g.dart  GENERATED
      widgets/
        task_tile.dart         CREATE — dismissible task row with done toggle
        time_block_section.dart  CREATE — morning/afternoon/evening section with inline add
    more/
      screens/
        more_screen.dart       MODIFY — replace stub with card menu
        notification_settings_screen.dart  CREATE — per-habit toggle + time picker
      providers/
        notification_settings_provider.dart  CREATE — reads/writes SharedPreferences, calls NotificationService
        notification_settings_provider.g.dart  GENERATED
  core/
    router/
      route_constants.dart     MODIFY — add planner + notifications constants
      app_router.dart          MODIFY — add sub-routes under More branch

android/app/src/main/AndroidManifest.xml  MODIFY — add SCHEDULE_EXACT_ALARM + POST_NOTIFICATIONS permissions
pubspec.yaml                  MODIFY — add timezone ^0.9.4
```

---

## Task 1: New Isar Models — WorkoutLog + PlannerTask

**Files:**
- Create: `lib/shared/models/workout_log.dart`
- Create: `lib/shared/models/planner_task.dart`

- [ ] **Step 1: Create `lib/shared/models/workout_log.dart`**

```dart
import 'package:isar/isar.dart';

part 'workout_log.g.dart';

@collection
class WorkoutLog {
  Id id = Isar.autoIncrement;

  @Index()
  late String dateKey; // 'YYYY-MM-DD'

  late String exerciseName;
  late bool isCardio;
  late int sets;            // 0 for cardio
  late int reps;            // 0 for cardio
  late int durationMinutes; // 0 for sets-based
  late int loggedAtMs;      // milliseconds since epoch
}
```

- [ ] **Step 2: Create `lib/shared/models/planner_task.dart`**

```dart
import 'package:isar/isar.dart';

part 'planner_task.g.dart';

@collection
class PlannerTask {
  Id id = Isar.autoIncrement;

  @Index()
  late String dateKey; // 'YYYY-MM-DD'

  late String title;
  late String timeBlock; // 'morning' | 'afternoon' | 'evening'
  late bool isDone;
  late int createdAtMs; // milliseconds since epoch
}
```

- [ ] **Step 3: Commit**

```bash
git add lib/shared/models/workout_log.dart lib/shared/models/planner_task.dart
git commit -m "feat: add WorkoutLog and PlannerTask Isar models"
```

---

## Task 2: Add timezone Dependency + Code Generation + IsarService Update

**Files:**
- Modify: `pubspec.yaml`
- Modify: `lib/core/services/isar_service.dart`
- Modify: `android/app/src/main/AndroidManifest.xml`
- Generated: `lib/shared/models/workout_log.g.dart`
- Generated: `lib/shared/models/planner_task.g.dart`

- [ ] **Step 1: Add timezone to `pubspec.yaml`**

In `pubspec.yaml`, under `dependencies:`, add after `path_provider`:

```yaml
  timezone: ^0.9.4
```

Run:
```bash
flutter pub get
```

Expected: `timezone 0.9.x` appears in `pubspec.lock`.

- [ ] **Step 2: Run build_runner to generate Isar schemas**

```bash
dart run build_runner build --delete-conflicting-outputs
```

Expected output: includes lines like:
```
[INFO] Generating build script...
...
[INFO] Succeeded after ...
```

Verify both files exist:
```bash
ls lib/shared/models/workout_log.g.dart lib/shared/models/planner_task.g.dart
```

- [ ] **Step 3: Update `lib/core/services/isar_service.dart`**

Add imports for the two new models and add their schemas to `Isar.open()`:

```dart
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../../shared/models/user_profile.dart';
import '../../shared/models/habit_entry.dart';
import '../../shared/models/daily_score.dart';
import '../../shared/models/workout_log.dart';
import '../../shared/models/planner_task.dart';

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

- [ ] **Step 4: Add Android permissions to `android/app/src/main/AndroidManifest.xml`**

Inside the `<manifest>` tag (before `<application>`), add:

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
```

- [ ] **Step 5: Commit**

```bash
git add pubspec.yaml pubspec.lock lib/core/services/isar_service.dart \
  lib/shared/models/workout_log.g.dart lib/shared/models/planner_task.g.dart \
  android/app/src/main/AndroidManifest.xml
git commit -m "feat: add timezone dep, generate WorkoutLog/PlannerTask schemas, update IsarService"
```

---

## Task 3: NotificationService

**Files:**
- Create: `lib/core/services/notification_service.dart`

- [ ] **Step 1: Create `lib/core/services/notification_service.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../constants/habit_constants.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const _channelId = 'habit_reminders';
  static const _channelName = 'Habit Reminders';

  final _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(initSettings);

    // Request POST_NOTIFICATIONS permission on Android 13+
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  Future<void> scheduleHabitReminder(
      String habitType, TimeOfDay time) async {
    final def = HabitConstants.byType(habitType);
    if (def == null) return;

    final id = _idForHabit(habitType);
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, time.hour, time.minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id,
      'Time for: ${def.label}',
      'Keep your streak going! Check off ${def.label} today.',
      scheduled,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelHabitReminder(String habitType) async {
    await _plugin.cancel(_idForHabit(habitType));
  }

  // Deterministic ID 0–9 from HabitConstants.habits index
  int _idForHabit(String habitType) {
    final index =
        HabitConstants.habits.indexWhere((h) => h.type == habitType);
    return index >= 0 ? index : 0;
  }
}
```

- [ ] **Step 2: Initialize NotificationService in `lib/main.dart`**

In `main()`, after the existing `await IsarService.instance.db` line, add:

```dart
await NotificationService.instance.init();
```

Also add the import at the top of `main.dart`:

```dart
import 'core/services/notification_service.dart';
```

- [ ] **Step 3: Commit**

```bash
git add lib/core/services/notification_service.dart lib/main.dart
git commit -m "feat: add NotificationService with daily habit reminder scheduling"
```

---

## Task 4: FitnessState + FitnessNotifier

**Files:**
- Create: `lib/features/fitness/providers/fitness_provider.dart`
- Create: `lib/features/fitness/providers/fitness_provider.g.dart` (generated)

- [ ] **Step 1: Create `lib/features/fitness/providers/fitness_provider.dart`**

```dart
import 'package:isar/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/services/isar_provider.dart';
import '../../../core/utils/app_date_utils.dart';
import '../../../features/habits/providers/habits_provider.dart';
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
```

- [ ] **Step 2: Run build_runner**

```bash
dart run build_runner build --delete-conflicting-outputs
```

Expected: `lib/features/fitness/providers/fitness_provider.g.dart` created.

- [ ] **Step 3: Commit**

```bash
git add lib/features/fitness/providers/
git commit -m "feat: add FitnessState and FitnessNotifier"
```

---

## Task 5: Fitness Widgets — WorkoutLogTile + AddWorkoutSheet

**Files:**
- Create: `lib/features/fitness/widgets/workout_log_tile.dart`
- Create: `lib/features/fitness/widgets/add_workout_sheet.dart`

- [ ] **Step 1: Create `lib/features/fitness/widgets/workout_log_tile.dart`**

```dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/workout_log.dart';
import '../../../shared/widgets/app_card.dart';

class WorkoutLogTile extends StatelessWidget {
  final WorkoutLog log;
  final VoidCallback? onDelete; // null = read-only (past week)

  const WorkoutLogTile({super.key, required this.log, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final subtitle = log.isCardio
        ? '${log.durationMinutes} min'
        : '${log.sets} sets × ${log.reps} reps';

    final tile = AppCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppSpacing.sm),
            ),
            child: Icon(
              log.isCardio ? Icons.directions_run_rounded : Icons.fitness_center_rounded,
              color: AppColors.accent,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(log.exerciseName, style: AppTextStyles.titleMedium),
                Text(
                  subtitle,
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (onDelete == null) return tile;

    return Dismissible(
      key: Key('workout_${log.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete!(),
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
}
```

- [ ] **Step 2: Create `lib/features/fitness/widgets/add_workout_sheet.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../providers/fitness_provider.dart';

class AddWorkoutSheet extends ConsumerStatefulWidget {
  const AddWorkoutSheet({super.key});

  @override
  ConsumerState<AddWorkoutSheet> createState() => _AddWorkoutSheetState();
}

class _AddWorkoutSheetState extends ConsumerState<AddWorkoutSheet> {
  final _nameController = TextEditingController();
  final _setsController = TextEditingController();
  final _repsController = TextEditingController();
  final _durationController = TextEditingController();
  bool _isCardio = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _setsController.dispose();
    _repsController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(fitnessNotifierProvider.notifier).addWorkout(
            exerciseName: name,
            isCardio: _isCardio,
            sets: int.tryParse(_setsController.text) ?? 0,
            reps: int.tryParse(_repsController.text) ?? 0,
            durationMinutes: int.tryParse(_durationController.text) ?? 0,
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Log Exercise', style: AppTextStyles.titleLarge),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _nameController,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Exercise name',
              hintText: 'e.g. Push-ups, Running',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Text('Type:', style: AppTextStyles.bodyLarge),
              const SizedBox(width: AppSpacing.sm),
              ChoiceChip(
                label: const Text('Sets / Reps'),
                selected: !_isCardio,
                onSelected: (_) => setState(() => _isCardio = false),
                selectedColor: AppColors.accent,
              ),
              const SizedBox(width: AppSpacing.sm),
              ChoiceChip(
                label: const Text('Cardio'),
                selected: _isCardio,
                onSelected: (_) => setState(() => _isCardio = true),
                selectedColor: AppColors.accent,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (!_isCardio)
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _setsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Sets'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: TextField(
                    controller: _repsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Reps'),
                  ),
                ),
              ],
            )
          else
            TextField(
              controller: _durationController,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Duration (minutes)'),
            ),
          const SizedBox(height: AppSpacing.lg),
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
                  : const Text('Log Exercise'),
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 3: Commit**

```bash
git add lib/features/fitness/widgets/
git commit -m "feat: add WorkoutLogTile and AddWorkoutSheet widgets"
```

---

## Task 6: FitnessScreen

**Files:**
- Modify: `lib/features/fitness/screens/fitness_screen.dart` (replace stub)

- [ ] **Step 1: Replace `lib/features/fitness/screens/fitness_screen.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../providers/fitness_provider.dart';
import '../widgets/add_workout_sheet.dart';
import '../widgets/workout_log_tile.dart';

class FitnessScreen extends ConsumerWidget {
  const FitnessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fitnessAsync = ref.watch(fitnessNotifierProvider);

    return AppScaffold(
      body: fitnessAsync.when(
        loading: () => const _FitnessLoading(),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (state) => _FitnessBody(state: state),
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
          builder: (_) => const AddWorkoutSheet(),
        ),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

class _FitnessBody extends ConsumerStatefulWidget {
  final FitnessState state;
  const _FitnessBody({required this.state});

  @override
  ConsumerState<_FitnessBody> createState() => _FitnessBodyState();
}

class _FitnessBodyState extends ConsumerState<_FitnessBody> {
  bool _showPastWeek = false;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final pastTotal = state.pastWeekLogs.values
        .fold(0, (sum, logs) => sum + logs.length);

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
              Text('Fitness', style: AppTextStyles.titleLarge),
              Text(
                '${state.todayCount} exercise${state.todayCount == 1 ? '' : 's'} today',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        if (state.todayLogs.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                'No exercises logged yet.\nTap + to add.',
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.md),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: WorkoutLogTile(
                    log: state.todayLogs[i],
                    onDelete: () async {
                      await ref
                          .read(fitnessNotifierProvider.notifier)
                          .deleteWorkout(state.todayLogs[i].id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Exercise deleted')),
                        );
                      }
                    },
                  ),
                ),
                childCount: state.todayLogs.length,
              ),
            ),
          ),
        if (state.pastWeekLogs.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: TextButton.icon(
                onPressed: () =>
                    setState(() => _showPastWeek = !_showPastWeek),
                icon: Icon(_showPastWeek
                    ? Icons.expand_less
                    : Icons.expand_more),
                label: Text(
                    'Past 7 Days ($pastTotal logged)'),
              ),
            ),
          ),
        if (_showPastWeek && state.pastWeekLogs.isNotEmpty)
          SliverPadding(
            padding:
                const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                for (final entry in state.pastWeekLogs.entries) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm),
                    child: Text(
                      entry.key,
                      style: AppTextStyles.labelSmall
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                  for (final log in entry.value)
                    Padding(
                      padding:
                          const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: WorkoutLogTile(log: log),
                    ),
                ],
              ]),
            ),
          ),
        const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.xxl + 72)),
      ],
    );
  }
}

class _FitnessLoading extends StatelessWidget {
  const _FitnessLoading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: List.generate(
          3,
          (i) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: const LoadingShimmer(height: 72),
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add lib/features/fitness/screens/fitness_screen.dart
git commit -m "feat: implement FitnessScreen with workout logging and past-week history"
```

---

## Task 7: PlannerState + PlannerNotifier

**Files:**
- Create: `lib/features/planner/providers/planner_provider.dart`
- Create: `lib/features/planner/providers/planner_provider.g.dart` (generated)

- [ ] **Step 1: Create directory and file `lib/features/planner/providers/planner_provider.dart`**

```dart
import 'package:isar/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/services/isar_provider.dart';
import '../../../core/utils/app_date_utils.dart';
import '../../../shared/models/planner_task.dart';

part 'planner_provider.g.dart';

class PlannerState {
  final List<PlannerTask> morning;
  final List<PlannerTask> afternoon;
  final List<PlannerTask> evening;

  const PlannerState({
    required this.morning,
    required this.afternoon,
    required this.evening,
  });

  int get totalCount => morning.length + afternoon.length + evening.length;
  int get doneCount =>
      [...morning, ...afternoon, ...evening].where((t) => t.isDone).length;
}

@riverpod
class PlannerNotifier extends _$PlannerNotifier {
  @override
  Future<PlannerState> build() async {
    final isar = await ref.watch(isarDbProvider.future);
    final todayKey = AppDateUtils.todayKey();

    final sub =
        isar.plannerTasks.watchLazy().listen((_) => ref.invalidateSelf());
    ref.onDispose(sub.cancel);

    final tasks = await isar.plannerTasks
        .filter()
        .dateKeyEqualTo(todayKey)
        .findAll();

    return PlannerState(
      morning: tasks.where((t) => t.timeBlock == 'morning').toList(),
      afternoon: tasks.where((t) => t.timeBlock == 'afternoon').toList(),
      evening: tasks.where((t) => t.timeBlock == 'evening').toList(),
    );
  }

  Future<void> addTask(String title, String timeBlock) async {
    final isar = await ref.read(isarDbProvider.future);
    final task = PlannerTask()
      ..dateKey = AppDateUtils.todayKey()
      ..title = title
      ..timeBlock = timeBlock
      ..isDone = false
      ..createdAtMs = DateTime.now().millisecondsSinceEpoch;

    await isar.writeTxn(() async {
      await isar.plannerTasks.put(task);
    });
  }

  Future<void> toggleTask(Id id) async {
    final isar = await ref.read(isarDbProvider.future);
    await isar.writeTxn(() async {
      final task = await isar.plannerTasks.get(id);
      if (task == null) return;
      task.isDone = !task.isDone;
      await isar.plannerTasks.put(task);
    });
  }

  Future<void> deleteTask(Id id) async {
    final isar = await ref.read(isarDbProvider.future);
    await isar.writeTxn(() async {
      await isar.plannerTasks.delete(id);
    });
  }
}
```

- [ ] **Step 2: Run build_runner**

```bash
dart run build_runner build --delete-conflicting-outputs
```

Expected: `lib/features/planner/providers/planner_provider.g.dart` created.

- [ ] **Step 3: Commit**

```bash
git add lib/features/planner/providers/
git commit -m "feat: add PlannerState and PlannerNotifier"
```

---

## Task 8: Planner Widgets — TaskTile + TimeBlockSection

**Files:**
- Create: `lib/features/planner/widgets/task_tile.dart`
- Create: `lib/features/planner/widgets/time_block_section.dart`

- [ ] **Step 1: Create `lib/features/planner/widgets/task_tile.dart`**

```dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/planner_task.dart';

class TaskTile extends StatelessWidget {
  final PlannerTask task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key('task_${task.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.md),
        color: AppColors.error,
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(AppSpacing.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: [
              Icon(
                task.isDone
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: task.isDone ? AppColors.success : AppColors.textMuted,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  task.title,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: task.isDone
                        ? AppColors.textMuted
                        : AppColors.textPrimary,
                    decoration: task.isDone
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                    decorationColor: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Create `lib/features/planner/widgets/time_block_section.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/planner_task.dart';
import '../providers/planner_provider.dart';
import 'task_tile.dart';

class TimeBlockSection extends ConsumerStatefulWidget {
  final String block; // 'morning' | 'afternoon' | 'evening'
  final List<PlannerTask> tasks;

  const TimeBlockSection({
    super.key,
    required this.block,
    required this.tasks,
  });

  @override
  ConsumerState<TimeBlockSection> createState() => _TimeBlockSectionState();
}

class _TimeBlockSectionState extends ConsumerState<TimeBlockSection> {
  bool _isAdding = false;
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _emoji => switch (widget.block) {
        'morning' => '🌅',
        'afternoon' => '☀️',
        _ => '🌙',
      };

  String get _label => switch (widget.block) {
        'morning' => 'Morning',
        'afternoon' => 'Afternoon',
        _ => 'Evening',
      };

  Future<void> _commitAdd() async {
    final title = _controller.text.trim();
    setState(() => _isAdding = false);
    _controller.clear();
    if (title.isEmpty) return;
    await ref
        .read(plannerNotifierProvider.notifier)
        .addTask(title, widget.block);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('$_emoji $_label', style: AppTextStyles.titleMedium),
            const SizedBox(width: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(AppSpacing.sm),
              ),
              child: Text('${widget.tasks.length}',
                  style: AppTextStyles.labelSmall),
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.add_rounded, size: 20),
              color: AppColors.accent,
              onPressed: () => setState(() => _isAdding = true),
            ),
          ],
        ),
        ...widget.tasks.map((task) => TaskTile(
              task: task,
              onToggle: () => ref
                  .read(plannerNotifierProvider.notifier)
                  .toggleTask(task.id),
              onDelete: () => ref
                  .read(plannerNotifierProvider.notifier)
                  .deleteTask(task.id),
            )),
        if (_isAdding)
          Padding(
            padding: const EdgeInsets.only(
                top: AppSpacing.xs, bottom: AppSpacing.xs),
            child: TextField(
              controller: _controller,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'New task...',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.check_rounded),
                  onPressed: _commitAdd,
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              ),
              onSubmitted: (_) => _commitAdd(),
            ),
          ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }
}
```

- [ ] **Step 3: Commit**

```bash
git add lib/features/planner/widgets/
git commit -m "feat: add TaskTile and TimeBlockSection planner widgets"
```

---

## Task 9: PlannerScreen

**Files:**
- Create: `lib/features/planner/screens/planner_screen.dart`

- [ ] **Step 1: Create `lib/features/planner/screens/planner_screen.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../providers/planner_provider.dart';
import '../widgets/time_block_section.dart';

class PlannerScreen extends ConsumerWidget {
  const PlannerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plannerAsync = ref.watch(plannerNotifierProvider);

    return AppScaffold(
      body: plannerAsync.when(
        loading: () => const _PlannerLoading(),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (state) => CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: AppColors.background,
              pinned: true,
              expandedHeight: 0,
              elevation: 0,
              leading: const BackButton(color: AppColors.textPrimary),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Daily Planner', style: AppTextStyles.titleLarge),
                  Text(
                    '${state.doneCount} of ${state.totalCount} done',
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.md),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  TimeBlockSection(
                      block: 'morning', tasks: state.morning),
                  TimeBlockSection(
                      block: 'afternoon', tasks: state.afternoon),
                  TimeBlockSection(
                      block: 'evening', tasks: state.evening),
                  const SizedBox(height: AppSpacing.xxl),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlannerLoading extends StatelessWidget {
  const _PlannerLoading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: List.generate(
          4,
          (i) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: const LoadingShimmer(height: 48),
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add lib/features/planner/screens/planner_screen.dart
git commit -m "feat: implement PlannerScreen with morning/afternoon/evening blocks"
```

---

## Task 10: NotificationSettingsProvider

**Files:**
- Create: `lib/features/more/providers/notification_settings_provider.dart`
- Create: `lib/features/more/providers/notification_settings_provider.g.dart` (generated)

- [ ] **Step 1: Create `lib/features/more/providers/notification_settings_provider.dart`**

```dart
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
```

- [ ] **Step 2: Run build_runner**

```bash
dart run build_runner build --delete-conflicting-outputs
```

Expected: `lib/features/more/providers/notification_settings_provider.g.dart` created.

- [ ] **Step 3: Commit**

```bash
git add lib/features/more/providers/
git commit -m "feat: add NotificationSettingsNotifier with SharedPreferences persistence"
```

---

## Task 11: NotificationSettingsScreen

**Files:**
- Create: `lib/features/more/screens/notification_settings_screen.dart`

- [ ] **Step 1: Create `lib/features/more/screens/notification_settings_screen.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/habit_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../providers/notification_settings_provider.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync =
        ref.watch(notificationSettingsNotifierProvider);

    return AppScaffold(
      body: Column(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xs, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
              child: Row(
                children: [
                  const BackButton(color: AppColors.textPrimary),
                  Text('Notifications', style: AppTextStyles.titleLarge),
                ],
              ),
            ),
          ),
          Expanded(
            child: settingsAsync.when(
              loading: () => Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: List.generate(
                    10,
                    (i) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: const LoadingShimmer(height: 56),
                    ),
                  ),
                ),
              ),
              error: (e, _) =>
                  Center(child: Text('Error: $e')),
              data: (settings) => ListView.separated(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                itemCount: settings.length,
                separatorBuilder: (_, __) => const Divider(
                    height: 1, color: AppColors.surfaceAlt),
                itemBuilder: (context, i) {
                  final s = settings[i];
                  final def = HabitConstants.byType(s.habitType)!;
                  final timeLabel =
                      '${s.time.hour.toString().padLeft(2, '0')}:${s.time.minute.toString().padLeft(2, '0')}';

                  return ListTile(
                    leading:
                        Icon(def.icon, color: AppColors.accent, size: 22),
                    title: Text(def.label,
                        style: AppTextStyles.bodyLarge),
                    subtitle: s.enabled
                        ? Text(timeLabel,
                            style: AppTextStyles.bodyMedium
                                .copyWith(color: AppColors.accent))
                        : null,
                    trailing: Switch(
                      value: s.enabled,
                      activeColor: AppColors.accent,
                      onChanged: (_) => ref
                          .read(notificationSettingsNotifierProvider
                              .notifier)
                          .toggleHabit(s.habitType),
                    ),
                    onTap: s.enabled
                        ? () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: s.time,
                            );
                            if (picked != null && context.mounted) {
                              await ref
                                  .read(notificationSettingsNotifierProvider
                                      .notifier)
                                  .setTime(s.habitType, picked);
                            }
                          }
                        : null,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add lib/features/more/screens/notification_settings_screen.dart
git commit -m "feat: implement NotificationSettingsScreen with per-habit toggle and time picker"
```

---

## Task 12: MoreScreen + RouteConstants + Router Update

**Files:**
- Modify: `lib/features/more/screens/more_screen.dart` (replace stub)
- Modify: `lib/core/router/route_constants.dart`
- Modify: `lib/core/router/app_router.dart`

- [ ] **Step 1: Replace `lib/features/more/screens/more_screen.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/route_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_scaffold.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.background,
            pinned: true,
            expandedHeight: 0,
            elevation: 0,
            title: Text('More', style: AppTextStyles.titleLarge),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.md),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _MoreTile(
                  icon: Icons.calendar_today_rounded,
                  label: 'Daily Planner',
                  onTap: () => context.push(RouteConstants.planner),
                ),
                const SizedBox(height: AppSpacing.sm),
                _MoreTile(
                  icon: Icons.notifications_outlined,
                  label: 'Notification Settings',
                  onTap: () => context.push(RouteConstants.notifications),
                ),
                const SizedBox(height: AppSpacing.lg),
                Padding(
                  padding:
                      const EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.sm),
                  child: Text(
                    'COMING SOON',
                    style: AppTextStyles.labelSmall
                        .copyWith(color: AppColors.textMuted),
                  ),
                ),
                _MoreTile(
                  icon: Icons.restaurant_menu_rounded,
                  label: 'Meals & Nutrition',
                  isComingSoon: true,
                ),
                const SizedBox(height: AppSpacing.sm),
                _MoreTile(
                  icon: Icons.bar_chart_rounded,
                  label: 'Stats & Analytics',
                  isComingSoon: true,
                ),
                const SizedBox(height: AppSpacing.sm),
                _MoreTile(
                  icon: Icons.shopping_cart_outlined,
                  label: 'Grocery List',
                  isComingSoon: true,
                ),
                const SizedBox(height: AppSpacing.sm),
                _MoreTile(
                  icon: Icons.emoji_events_outlined,
                  label: 'Rewards',
                  isComingSoon: true,
                ),
                const SizedBox(height: AppSpacing.xxl),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isComingSoon;

  const _MoreTile({
    required this.icon,
    required this.label,
    this.onTap,
    this.isComingSoon = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Icon(icon,
                  color: isComingSoon
                      ? AppColors.textMuted
                      : AppColors.accent,
                  size: 22),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: isComingSoon
                        ? AppColors.textMuted
                        : AppColors.textPrimary,
                  ),
                ),
              ),
              if (!isComingSoon)
                const Icon(Icons.chevron_right_rounded,
                    color: AppColors.textMuted, size: 20),
              if (isComingSoon)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius:
                        BorderRadius.circular(AppSpacing.xs),
                  ),
                  child: Text('Soon',
                      style: AppTextStyles.labelSmall
                          .copyWith(color: AppColors.textMuted)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Update `lib/core/router/route_constants.dart`**

```dart
abstract final class RouteConstants {
  static const String dashboard     = '/';
  static const String habits        = '/habits';
  static const String fitness       = '/fitness';
  static const String meals         = '/meals';
  static const String more          = '/more';
  static const String planner       = '/more/planner';
  static const String notifications = '/more/notifications';
}
```

- [ ] **Step 3: Update `lib/core/router/app_router.dart`**

Add imports for the new screens and add sub-routes under the More branch:

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/habits/screens/habits_screen.dart';
import '../../features/fitness/screens/fitness_screen.dart';
import '../../features/meals/screens/meals_screen.dart';
import '../../features/more/screens/more_screen.dart';
import '../../features/more/screens/notification_settings_screen.dart';
import '../../features/planner/screens/planner_screen.dart';
import '../../shared/widgets/app_shell.dart';
import 'route_constants.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: RouteConstants.dashboard,
  redirect: (context, state) => null,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(navigationShell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(
              path: RouteConstants.dashboard,
              builder: (_, __) => const DashboardScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
              path: RouteConstants.habits,
              builder: (_, __) => const HabitsScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
              path: RouteConstants.fitness,
              builder: (_, __) => const FitnessScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
              path: RouteConstants.meals,
              builder: (_, __) => const MealsScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: RouteConstants.more,
            builder: (_, __) => const MoreScreen(),
            routes: [
              GoRoute(
                path: 'planner',
                builder: (_, __) => const PlannerScreen(),
              ),
              GoRoute(
                path: 'notifications',
                builder: (_, __) => const NotificationSettingsScreen(),
              ),
            ],
          ),
        ]),
      ],
    ),
  ],
);
```

- [ ] **Step 4: Build to verify compilation**

```bash
flutter build apk --debug 2>&1 | tail -5
```

Expected: `✓ Built build/app/outputs/flutter-apk/app-debug.apk`

- [ ] **Step 5: Commit**

```bash
git add lib/features/more/screens/more_screen.dart \
  lib/core/router/route_constants.dart \
  lib/core/router/app_router.dart
git commit -m "feat: Phase 2 complete — MoreScreen, Planner/Notification routes wired"
```

---

## Self-Review Notes

**Spec coverage:**
- WorkoutLog + PlannerTask Isar models — Task 1 ✓
- timezone dependency + build_runner + IsarService update — Task 2 ✓
- NotificationService (scheduleHabitReminder, cancelHabitReminder) — Task 3 ✓
- FitnessNotifier (add/delete workout, auto-check habit) — Task 4 ✓
- WorkoutLogTile (dismissible, read-only variant) + AddWorkoutSheet — Task 5 ✓
- FitnessScreen (FAB, today list, collapsible past-week) — Task 6 ✓
- PlannerNotifier (add/toggle/delete tasks) — Task 7 ✓
- TaskTile (dismissible, done toggle) + TimeBlockSection (inline add) — Task 8 ✓
- PlannerScreen (morning/afternoon/evening blocks) — Task 9 ✓
- NotificationSettingsNotifier (SharedPreferences + schedule/cancel) — Task 10 ✓
- NotificationSettingsScreen (switch + time picker per habit) — Task 11 ✓
- MoreScreen (card menu) + RouteConstants + Router — Task 12 ✓

**Type consistency:**
- `FitnessNotifier.addWorkout(exerciseName, isCardio, sets, reps, durationMinutes)` matches `AddWorkoutSheet._submit()` call ✓
- `PlannerNotifier.addTask(title, timeBlock)` matches `TimeBlockSection._commitAdd()` call ✓
- `NotificationSettingsNotifier.toggleHabit(habitType)` + `.setTime(habitType, TimeOfDay)` match `NotificationSettingsScreen` calls ✓
- `RouteConstants.planner = '/more/planner'` matches GoRouter `path: 'planner'` under `/more` parent ✓
- `WorkoutLogTile(log: log, onDelete: null)` for read-only past-week tiles ✓
