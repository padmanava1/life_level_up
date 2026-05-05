# LifeLevelUp Phase 3c — Stats & Analytics Design Spec
**Date:** 2026-05-03  
**Status:** Approved  
**Platform:** Flutter (Android-first, iOS-ready)  
**Owner:** Padmanava Karmakar

---

## 1. Purpose

Phase 3c adds a Stats & Analytics screen accessible from More → Stats & Analytics. It is read-only — it aggregates existing Isar data (DailyScore, HabitEntry, WorkoutLog, MealEntry, UserProfile) and displays them as summary cards and `fl_chart` bar charts. No new Isar collections. No XP or habit writes.

---

## 2. Navigation

New route added to `app_router.dart` as a sub-route under the More branch:

```
/more/stats  →  StatsScreen
```

`RouteConstants.stats = '/more/stats'`

`MoreScreen` — "Stats & Analytics" tile changed from `isComingSoon: true` to a live tile with `onTap: () => context.push(RouteConstants.stats)`.

---

## 3. Architecture — Feature-first (matches Phase 1–3b)

```
lib/
  features/
    stats/
      screens/
        stats_screen.dart        # StatsScreen — TabController + range toggle
      providers/
        stats_provider.dart      # StatsState + StatsNotifier (@riverpod, family)
        stats_provider.g.dart    # generated
      widgets/
        stat_card.dart           # Reusable summary card (label + bold value)
        xp_bar_chart.dart        # fl_chart BarChart — XP per day
        habit_dot_grid.dart      # N-day × 10-habit done/not-done dot grid
        workout_bar_chart.dart   # fl_chart BarChart — workouts per day
        protein_bar_chart.dart   # fl_chart BarChart — protein per day
  core/
    router/
      route_constants.dart       # MODIFY — add stats = '/more/stats'
      app_router.dart            # MODIFY — add stats sub-route under More branch
  features/
    more/
      screens/
        more_screen.dart         # MODIFY — promote Stats tile (remove isComingSoon)
```

---

## 4. Provider

### StatsNotifier

```dart
@riverpod
class StatsNotifier extends _$StatsNotifier {
  @override
  Future<StatsState> build({required bool isThirtyDay}) async { ... }
}
```

- **Family parameter:** `isThirtyDay` (bool) — `false` = last 7 days, `true` = last 30 days.
- **No `watchLazy`** — stats are read-only snapshots, no reactive updates needed.
- **`autoDispose`** — provider is disposed when the screen leaves the tree.
- Queries Isar once on build for all four data domains.

### StatsState

```dart
class StatsState {
  // Overview
  final List<({String dateKey, int xp})> xpPerDay;      // oldest → newest
  final int currentStreak;
  final int longestStreak;
  final int currentLevel;
  final int totalXp;

  // Habits
  final List<({String dateKey, String habitType, bool isDone})> habitHistory;
  final double overallCompletionPercent; // avg completion % across all days in range

  // Fitness
  final List<({String dateKey, int count})> workoutsPerDay;
  final int totalWorkouts;

  // Nutrition
  final List<({String dateKey, int proteinG})> proteinPerDay;
  final double avgDailyProteinG;
  final int totalHomemade;
  final int totalJunk;
}
```

All fields computed from Isar queries scoped to the last N days. `UserProfile` fields (streak, level, XP) are read from `IsarService` directly.

---

## 5. Screen Design

### 5.1 StatsScreen

**Header**
- `SliverAppBar` — back button + title "Stats & Analytics"

**Range toggle** (pinned below app bar, above tabs)
- Two-segment pill toggle: **7 Days** / **30 Days**
- Implemented as a `SegmentedButton<bool>` (Material 3)
- Tapping rebuilds the provider via `ref.watch(statsNotifierProvider(isThirtyDay: _thirtyDay))`

**Tabs**
- `TabBar` with 4 tabs: Overview / Habits / Fitness / Nutrition
- `TabBarView` — each tab is a scrollable `ListView` (or `SingleChildScrollView` + `Column`)

`StatsScreen` is a `ConsumerStatefulWidget` holding a `bool _thirtyDay = false` state variable. The range toggle sets `setState(() => _thirtyDay = v)`, which drives `ref.watch(statsNotifierProvider(isThirtyDay: _thirtyDay))`.

---

### 5.2 Overview Tab

1. **Stat cards row** (3 cards in a `Row`):
   - "Current Streak" / value = `${currentStreak}d`
   - "Longest Streak" / value = `${longestStreak}d`
   - "Level" / value = `$currentLevel`
2. **XpBarChart** — daily XP earned over N days
   - X-axis: day labels (e.g. "Mon", "Tue" for 7-day; "1", "5", "10"… for 30-day)
   - Y-axis: auto-scaled to max XP in range
   - Bar color: `AppColors.accent`
   - Days with no score = 0 bar

---

### 5.3 Habits Tab

1. **Stat card** (full-width):
   - "Avg Completion" / value = `${overallCompletionPercent.round()}%`
2. **HabitDotGrid** — matrix of dots
   - Rows = 10 habits in `HabitConstants.habits` order; label = `HabitConstants.byType(habitType)?.label ?? habitType`
   - Columns = N days (oldest left, newest right)
   - Filled dot (`AppColors.accent`) = `isDone == true`; outlined dot (`AppColors.surfaceAlt`) = not done
   - Column header: abbreviated day (7-day: "M T W T F S S"; 30-day: no column labels, too many to fit)

---

### 5.4 Fitness Tab

1. **Stat card** (full-width):
   - "Workouts" / value = `$totalWorkouts` + subtext "this week" or "this month"
2. **WorkoutBarChart** — workouts logged per day
   - X-axis: day labels (same scheme as XpBarChart)
   - Y-axis: 0–max (integer ticks)
   - Bar color: `AppColors.accent`
   - Days with no workout = 0 bar

---

### 5.5 Nutrition Tab

1. **Stat cards row** (2 cards):
   - "Avg Protein" / value = `${avgDailyProteinG.round()}g`
   - "Homemade" / value = `$totalHomemade meals`
2. **ProteinBarChart** — protein logged per day
   - X-axis: day labels
   - Y-axis: grams, auto-scaled
   - Bar color: `AppColors.accent`
   - Days with no meals = 0 bar
   - Dashed horizontal reference line at 120g (the protein goal)

---

## 6. StatCard Widget

```dart
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  // optional
  final String? subtext;
}
```

- Background: `AppColors.surface`
- Rounded corners: `AppSpacing.md`
- Label: `AppTextStyles.labelSmall` in `AppColors.textMuted`
- Value: `AppTextStyles.titleLarge` (bold) in `AppColors.textPrimary`
- Subtext (optional): `AppTextStyles.labelSmall` in `AppColors.textMuted`

---

## 7. fl_chart Usage

All three bar charts (`XpBarChart`, `WorkoutBarChart`, `ProteinBarChart`) use `fl_chart`'s `BarChart` widget with:
- `BarChartGroupData` — one group per day
- `BarChartRodData` — single rod per group, color = `AppColors.accent`, `borderRadius` rounded top
- `FlTitlesData` — left axis (y values), bottom axis (day labels); top/right axes hidden
- `GridData` — horizontal lines only, `AppColors.surfaceAlt`
- `BorderData` — hidden
- Touch interaction: disabled (no tooltips needed)

`ProteinBarChart` additionally draws a `HorizontalLine` extra at y=120 with a dashed effect (`dashArray: [4, 4]`, color `AppColors.textMuted`).

---

## 8. Performance

Same rules as Phase 1–3b:
- `const` constructors everywhere possible
- Provider `autoDispose`
- All Isar reads via `.filter().dateKeyGreaterThan(rangeStart).findAll()`
- Charts rendered with fixed-size data lists (7 or 30 items max)
- No `watchLazy` — one-shot load on build

---

## 9. Out of Scope (Phase 3c)

- No tests (user preference)
- No water intake chart (SharedPreferences data, low value for charting)
- No calorie / carbs / fat charts
- No per-habit individual history drill-down
- No export / share functionality
- No Rewards tab analytics
- No all-time history beyond 30 days
