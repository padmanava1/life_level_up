# LifeLevelUp Phase 2 — Design Spec
**Date:** 2026-05-03  
**Status:** Approved  
**Platform:** Flutter (Android-first, iOS-ready)  
**Owner:** Padmanava Karmakar

---

## 1. Purpose

Phase 2 extends the Phase 1 core (Dashboard + Habits + XP engine) with three new modules:
- **Fitness** — log workouts (sets/reps or cardio), auto-checks the "Workout" habit
- **Daily Planner** — morning/afternoon/evening task list for the day
- **Notifications** — per-habit daily reminders with configurable times

---

## 2. New Data Models (Isar Collections)

### WorkoutLog
```dart
id: int (Isar auto)
dateKey: String          // @Index — 'YYYY-MM-DD'
exerciseName: String
isCardio: bool
sets: int                // 0 for cardio
reps: int                // 0 for cardio
durationMinutes: int     // 0 for sets-based
loggedAtMs: int          // milliseconds since epoch
```

### PlannerTask
```dart
id: int (Isar auto)
dateKey: String          // @Index — 'YYYY-MM-DD'
title: String
timeBlock: String        // 'morning' | 'afternoon' | 'evening'
isDone: bool
createdAtMs: int         // milliseconds since epoch
```

### Notification Settings
Stored in `shared_preferences` (no new Isar collection needed).
- Key pattern: `notif_enabled_{habitType}` → `bool`
- Key pattern: `notif_time_{habitType}` → `String` ('HH:mm', e.g. '07:30')

---

## 3. Architecture — Feature-first (matches Phase 1)

```
lib/
  features/
    fitness/
      screens/
        fitness_screen.dart          # FitnessScreen (ConsumerWidget)
      providers/
        fitness_provider.dart        # FitnessState + FitnessNotifier (@riverpod)
        fitness_provider.g.dart      # generated
      widgets/
        workout_log_tile.dart        # Single workout row + swipe-to-delete
        add_workout_sheet.dart       # Bottom sheet form for logging
    planner/
      screens/
        planner_screen.dart          # PlannerScreen (ConsumerWidget)
      providers/
        planner_provider.dart        # PlannerState + PlannerNotifier (@riverpod)
        planner_provider.g.dart      # generated
      widgets/
        task_tile.dart               # Single task row (toggle + swipe delete)
        time_block_section.dart      # Morning/Afternoon/Evening section header + tasks
    more/
      screens/
        more_screen.dart             # Real MoreScreen (replaces stub)
        notification_settings_screen.dart  # Per-habit notification config
      providers/
        notification_settings_provider.dart  # Reads/writes SharedPreferences
  shared/
    models/
      workout_log.dart               # Isar @collection
      planner_task.dart              # Isar @collection
  core/
    services/
      notification_service.dart      # flutter_local_notifications wrapper (schedule/cancel)
```

---

## 4. Screen Designs

### 4.1 Fitness Screen

**Header**
- Title: "Fitness"
- Subtitle: "X exercises today" (live count)
- Day completion ring showing today's workout logs count

**Body**
- `ListView` of `WorkoutLogTile`s for today's logs
- Empty state: "No exercises logged yet. Tap + to add."
- Collapsible "Past 7 Days" section (grouped by dateKey, read-only)

**FAB** (electric blue, bottom-right)
- Opens `AddWorkoutSheet` bottom sheet

**AddWorkoutSheet**
- Exercise name text field (autocomplete from past exercises)
- Type toggle: Sets/Reps ↔ Cardio
- If Sets/Reps: Sets input + Reps input (number fields)
- If Cardio: Duration (minutes) input
- "Log" button → saves WorkoutLog, auto-checks "Workout" habit if not already done today

**WorkoutLogTile**
- Exercise name + sets×reps or duration
- Time logged
- Swipe left → delete (with undo snackbar)

**XP Integration**
- On first workout log of the day: calls `HabitsNotifier.toggleHabit('workout')` if not already done → awards 20 XP, updates streak

### 4.2 Daily Planner Screen

**Accessed via:** More tab → "Daily Planner" row

**Layout**
- Three `TimeBlockSection`s: Morning / Afternoon / Evening
- Each section: header with emoji (🌅 / ☀️ / 🌙) + task count chip + "+" add button
- Tasks listed inside each section

**TaskTile**
- Title text (strikethrough when done)
- Tap → toggle `isDone`
- Swipe left → delete

**Adding a task**
- Tap "+" → inline `TextField` appears at bottom of section
- Press enter or tap "Add" → saves, field clears
- Tap outside → dismisses

**No XP** — planner is a productivity tool, not part of the habit XP system.

### 4.3 More Screen

Replaces the `ComingSoonCard` stub. Card-based menu:

| Row | Icon | Label | Action |
|---|---|---|---|
| 1 | calendar_today | Daily Planner | GoRouter push `/planner` |
| 2 | notifications | Notification Settings | GoRouter push `/notifications` |
| 3 | restaurant_menu | Meals & Nutrition | Coming Soon badge |
| 4 | bar_chart | Stats & Analytics | Coming Soon badge |
| 5 | shopping_cart | Grocery List | Coming Soon badge |
| 6 | emoji_events | Rewards | Coming Soon badge |

### 4.4 Notification Settings Screen

**Accessed via:** More → "Notification Settings"

**Layout**
- `ListView` of all 10 habits
- Each row:
  - Habit icon + label
  - `Switch` toggle (enabled/disabled)
  - Time display (e.g. "07:30") — tappable when enabled
  - Tap time → `showTimePicker` → saves new time + reschedules notification

**Behaviour**
- Toggle ON: schedule daily repeating notification at saved time (default 08:00 if no time set)
- Toggle OFF: cancel notification for that habit
- All settings persisted to SharedPreferences immediately on change

---

## 5. Navigation Changes

New GoRouter routes added to `app_router.dart`:

```
/more             → MoreScreen (real, replaces stub)
/planner          → PlannerScreen
/notifications    → NotificationSettingsScreen
```

The existing 5-tab shell route is unchanged. Planner and Notification Settings are pushed on top of the More tab's navigator stack (not new tabs).

---

## 6. Notification Implementation

Uses `flutter_local_notifications` (already installed and initialised in `main.dart`).

**NotificationService** (`lib/core/services/notification_service.dart`)
- `scheduleHabitReminder(String habitType, TimeOfDay time)` — schedules a daily repeating notification
- `cancelHabitReminder(String habitType)` — cancels the scheduled notification
- Notification ID: deterministic from habitType index (0–9) to allow easy cancel/reschedule
- Channel: `habit_reminders` (Android)
- Notification body: habit label from `HabitConstants`

---

## 7. IsarService Update

`IsarService._open()` must add `WorkoutLog` and `PlannerTask` to the schema:

```dart
_isar = await Isar.open(
  [UserProfileSchema, HabitEntrySchema, DailyScoreSchema,
   WorkoutLogSchema, PlannerTaskSchema],   // ← add these two
  directory: dir.path,
);
```

---

## 8. Performance

Same rules as Phase 1:
- `const` constructors everywhere
- `RepaintBoundary` around animated widgets
- `ListView.builder` for all lists
- All Isar writes in `writeTxn()`
- All providers `autoDispose`

---

## 9. Out of Scope (Phase 2)

- No tests (deferred by user preference)
- Meals, Stats, Grocery, Rewards — Phase 3/4
- Wearable / step counter integration
- Cloud sync
- Workout templates / programs
