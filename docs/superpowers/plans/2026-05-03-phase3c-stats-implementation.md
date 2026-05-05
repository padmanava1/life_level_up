# Phase 3c Stats & Analytics Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a Stats & Analytics screen (4 tabs: Overview / Habits / Fitness / Nutrition) accessible from More, showing last 7 or 30 days of data aggregated from existing Isar collections.

**Architecture:** Read-only Riverpod family provider (`StatsNotifier`) loads all data for the selected range on build; no reactive updates. `StatsScreen` is a `ConsumerStatefulWidget` with a `TabController` and a `bool _thirtyDay` toggle. Three fl_chart `BarChart` widgets plus a custom `HabitDotGrid` widget render the data.

**Tech Stack:** Flutter 3.39, Dart 3.9, Riverpod codegen (riverpod_annotation), Isar 3, fl_chart 0.69.2, Material 3 `SegmentedButton`.

---

## File Map

| Action | Path | Purpose |
|--------|------|---------|
| Modify | `lib/core/router/route_constants.dart` | Add `stats = '/more/stats'` |
| Modify | `lib/core/router/app_router.dart` | Add stats sub-route + import |
| Modify | `lib/features/more/screens/more_screen.dart` | Promote Stats tile from Coming Soon |
| Create | `lib/features/stats/providers/stats_provider.dart` | `StatsState` + `StatsNotifier` |
| Create | `lib/features/stats/providers/stats_provider.g.dart` | generated (build_runner) |
| Create | `lib/features/stats/widgets/stat_card.dart` | Reusable summary card |
| Create | `lib/features/stats/widgets/xp_bar_chart.dart` | XP per day bar chart |
| Create | `lib/features/stats/widgets/workout_bar_chart.dart` | Workouts per day bar chart |
| Create | `lib/features/stats/widgets/protein_bar_chart.dart` | Protein per day bar chart |
| Create | `lib/features/stats/widgets/habit_dot_grid.dart` | Done/not-done dot grid |
| Create | `lib/features/stats/screens/stats_screen.dart` | Full tabbed stats screen |

---

### Task 1: Route + Navigation Wiring

**Files:**
- Modify: `lib/core/router/route_constants.dart`
- Modify: `lib/core/router/app_router.dart`
- Modify: `lib/features/more/screens/more_screen.dart`

- [ ] **Step 1: Add the stats route constant**

Replace the full contents of `lib/core/router/route_constants.dart` with:

```dart
abstract final class RouteConstants {
  static const String dashboard     = '/';
  static const String habits        = '/habits';
  static const String fitness       = '/fitness';
  static const String meals         = '/meals';
  static const String more          = '/more';
  static const String planner       = '/more/planner';
  static const String notifications = '/more/notifications';
  static const String grocery       = '/more/grocery';
  static const String stats         = '/more/stats';
}
```

- [ ] **Step 2: Add the stats sub-route and import to app_router.dart**

In `lib/core/router/app_router.dart`, add the import after the grocery import:

```dart
import '../../features/stats/screens/stats_screen.dart';
```

Then add the stats route inside the `routes:` list of the More `GoRoute`, after the grocery route:

```dart
GoRoute(
  path: 'stats',
  builder: (_, __) => const StatsScreen(),
),
```

The More branch routes list should look like:
```dart
routes: [
  GoRoute(
    path: 'planner',
    builder: (_, __) => const PlannerScreen(),
  ),
  GoRoute(
    path: 'notifications',
    builder: (_, __) => const NotificationSettingsScreen(),
  ),
  GoRoute(
    path: 'grocery',
    builder: (_, __) => const GroceryScreen(),
  ),
  GoRoute(
    path: 'stats',
    builder: (_, __) => const StatsScreen(),
  ),
],
```

- [ ] **Step 3: Promote the Stats tile in more_screen.dart**

In `lib/features/more/screens/more_screen.dart`, find the Stats & Analytics tile (currently has `isComingSoon: true`) and replace it with:

```dart
_MoreTile(
  icon: Icons.bar_chart_rounded,
  label: 'Stats & Analytics',
  onTap: () => context.push(RouteConstants.stats),
),
```

- [ ] **Step 4: Run flutter analyze**

```bash
cd /Users/apple/StudioProjects/life_level_up && flutter analyze
```

Expected: no errors (StatsScreen doesn't exist yet so this will fail — that's OK, the import error will be fixed in Task 6. For now, just confirm route_constants.dart and more_screen.dart changes are clean).

Actually: skip analyze until Task 6 when StatsScreen is created.

- [ ] **Step 5: Commit**

```bash
cd /Users/apple/StudioProjects/life_level_up
git add lib/core/router/route_constants.dart lib/core/router/app_router.dart lib/features/more/screens/more_screen.dart
git commit -m "feat: add stats route constant and wire More tile"
```

---

### Task 2: StatsState + StatsNotifier

**Files:**
- Create: `lib/features/stats/providers/stats_provider.dart`
- Create: `lib/features/stats/providers/stats_provider.g.dart` (generated)

- [ ] **Step 1: Create the provider file**

Create `lib/features/stats/providers/stats_provider.dart` with the full content:

```dart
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
```

- [ ] **Step 2: Run code generation**

```bash
cd /Users/apple/StudioProjects/life_level_up && dart run build_runner build --delete-conflicting-outputs
```

Expected: generates `lib/features/stats/providers/stats_provider.g.dart` with no errors.

- [ ] **Step 3: Commit**

```bash
cd /Users/apple/StudioProjects/life_level_up
git add lib/features/stats/providers/
git commit -m "feat: add StatsState and StatsNotifier provider"
```

---

### Task 3: StatCard Widget

**Files:**
- Create: `lib/features/stats/widgets/stat_card.dart`

- [ ] **Step 1: Create stat_card.dart**

```dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? subtext;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.subtext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: 4),
          Text(value, style: AppTextStyles.titleLarge),
          if (subtext != null) ...[
            const SizedBox(height: 2),
            Text(
              subtext!,
              style: AppTextStyles.labelSmall
                  .copyWith(color: AppColors.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: Commit**

```bash
cd /Users/apple/StudioProjects/life_level_up
git add lib/features/stats/widgets/stat_card.dart
git commit -m "feat: add StatCard widget"
```

---

### Task 4: Bar Chart Widgets

**Files:**
- Create: `lib/features/stats/widgets/xp_bar_chart.dart`
- Create: `lib/features/stats/widgets/workout_bar_chart.dart`
- Create: `lib/features/stats/widgets/protein_bar_chart.dart`

- [ ] **Step 1: Create xp_bar_chart.dart**

```dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class XpBarChart extends StatelessWidget {
  final List<({String dateKey, int xp})> data;
  final bool isThirtyDay;

  const XpBarChart({
    super.key,
    required this.data,
    required this.isThirtyDay,
  });

  String _label(int index) {
    if (index < 0 || index >= data.length) return '';
    final date = DateTime.parse(data[index].dateKey);
    if (isThirtyDay) return '${date.day}';
    const abbr = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];
    return abbr[date.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();
    final maxRaw = data.fold(0, (m, e) => e.xp > m ? e.xp : m).toDouble();
    final effectiveMax = maxRaw == 0 ? 50.0 : (maxRaw * 1.2).ceilToDouble();

    return SizedBox(
      height: 180,
      child: BarChart(
        BarChartData(
          maxY: effectiveMax,
          alignment: BarChartAlignment.spaceAround,
          barGroups: data.asMap().entries.map((entry) {
            return BarChartGroupData(
              x: entry.key,
              barRods: [
                BarChartRodData(
                  toY: entry.value.xp.toDouble(),
                  color: AppColors.accent,
                  width: isThirtyDay ? 6.0 : 14.0,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(4)),
                ),
              ],
            );
          }).toList(),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (isThirtyDay &&
                      idx % 10 != 0 &&
                      idx != data.length - 1) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(_label(idx), style: AppTextStyles.labelSmall),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 36,
                getTitlesWidget: (value, meta) {
                  if (value == 0 || value != value.roundToDouble()) {
                    return const SizedBox.shrink();
                  }
                  return Text(
                    value.toInt().toString(),
                    style: AppTextStyles.labelSmall,
                    textAlign: TextAlign.right,
                  );
                },
              ),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => const FlLine(
              color: AppColors.surfaceAlt,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(enabled: false),
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Create workout_bar_chart.dart**

```dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class WorkoutBarChart extends StatelessWidget {
  final List<({String dateKey, int count})> data;
  final bool isThirtyDay;

  const WorkoutBarChart({
    super.key,
    required this.data,
    required this.isThirtyDay,
  });

  String _label(int index) {
    if (index < 0 || index >= data.length) return '';
    final date = DateTime.parse(data[index].dateKey);
    if (isThirtyDay) return '${date.day}';
    const abbr = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];
    return abbr[date.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();
    final maxRaw =
        data.fold(0, (m, e) => e.count > m ? e.count : m).toDouble();
    final effectiveMax = maxRaw == 0 ? 5.0 : (maxRaw + 1).ceilToDouble();

    return SizedBox(
      height: 180,
      child: BarChart(
        BarChartData(
          maxY: effectiveMax,
          alignment: BarChartAlignment.spaceAround,
          barGroups: data.asMap().entries.map((entry) {
            return BarChartGroupData(
              x: entry.key,
              barRods: [
                BarChartRodData(
                  toY: entry.value.count.toDouble(),
                  color: AppColors.accent,
                  width: isThirtyDay ? 6.0 : 14.0,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(4)),
                ),
              ],
            );
          }).toList(),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (isThirtyDay &&
                      idx % 10 != 0 &&
                      idx != data.length - 1) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(_label(idx), style: AppTextStyles.labelSmall),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 36,
                getTitlesWidget: (value, meta) {
                  if (value == 0 || value != value.roundToDouble()) {
                    return const SizedBox.shrink();
                  }
                  return Text(
                    value.toInt().toString(),
                    style: AppTextStyles.labelSmall,
                    textAlign: TextAlign.right,
                  );
                },
              ),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => const FlLine(
              color: AppColors.surfaceAlt,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(enabled: false),
        ),
      ),
    );
  }
}
```

- [ ] **Step 3: Create protein_bar_chart.dart**

```dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class ProteinBarChart extends StatelessWidget {
  final List<({String dateKey, int proteinG})> data;
  final bool isThirtyDay;

  const ProteinBarChart({
    super.key,
    required this.data,
    required this.isThirtyDay,
  });

  String _label(int index) {
    if (index < 0 || index >= data.length) return '';
    final date = DateTime.parse(data[index].dateKey);
    if (isThirtyDay) return '${date.day}';
    const abbr = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];
    return abbr[date.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();
    final maxRaw =
        data.fold(0, (m, e) => e.proteinG > m ? e.proteinG : m).toDouble();
    final effectiveMax =
        maxRaw == 0 ? 150.0 : (maxRaw * 1.2).clamp(150.0, double.infinity).ceilToDouble();

    return SizedBox(
      height: 180,
      child: BarChart(
        BarChartData(
          maxY: effectiveMax,
          alignment: BarChartAlignment.spaceAround,
          barGroups: data.asMap().entries.map((entry) {
            return BarChartGroupData(
              x: entry.key,
              barRods: [
                BarChartRodData(
                  toY: entry.value.proteinG.toDouble(),
                  color: AppColors.accent,
                  width: isThirtyDay ? 6.0 : 14.0,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(4)),
                ),
              ],
            );
          }).toList(),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              HorizontalLine(
                y: 120,
                color: AppColors.textMuted,
                strokeWidth: 1,
                dashArray: [4, 4],
                label: HorizontalLineLabel(
                  show: true,
                  labelResolver: (_) => '120g goal',
                  style: AppTextStyles.labelSmall
                      .copyWith(color: AppColors.textMuted),
                  alignment: Alignment.topRight,
                ),
              ),
            ],
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (isThirtyDay &&
                      idx % 10 != 0 &&
                      idx != data.length - 1) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(_label(idx), style: AppTextStyles.labelSmall),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 36,
                getTitlesWidget: (value, meta) {
                  if (value == 0 || value != value.roundToDouble()) {
                    return const SizedBox.shrink();
                  }
                  return Text(
                    '${value.toInt()}g',
                    style: AppTextStyles.labelSmall,
                    textAlign: TextAlign.right,
                  );
                },
              ),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => const FlLine(
              color: AppColors.surfaceAlt,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(enabled: false),
        ),
      ),
    );
  }
}
```

- [ ] **Step 4: Commit**

```bash
cd /Users/apple/StudioProjects/life_level_up
git add lib/features/stats/widgets/xp_bar_chart.dart \
        lib/features/stats/widgets/workout_bar_chart.dart \
        lib/features/stats/widgets/protein_bar_chart.dart
git commit -m "feat: add XpBarChart, WorkoutBarChart, ProteinBarChart widgets"
```

---

### Task 5: HabitDotGrid Widget

**Files:**
- Create: `lib/features/stats/widgets/habit_dot_grid.dart`

- [ ] **Step 1: Create habit_dot_grid.dart**

```dart
import 'package:flutter/material.dart';
import '../../../core/constants/habit_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class HabitDotGrid extends StatelessWidget {
  final List<({String dateKey, String habitType, bool isDone})> habitHistory;
  final List<String> dateKeys;
  final bool isThirtyDay;

  const HabitDotGrid({
    super.key,
    required this.habitHistory,
    required this.dateKeys,
    required this.isThirtyDay,
  });

  @override
  Widget build(BuildContext context) {
    final lookup = <String, bool>{};
    for (final e in habitHistory) {
      lookup['${e.habitType}_${e.dateKey}'] = e.isDone;
    }

    const labelWidth = 90.0;
    const gap = 6.0;
    const dotSpacingThirty = 2.0;
    const dotSpacingSeven = 4.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final dotSpacing = isThirtyDay ? dotSpacingThirty : dotSpacingSeven;
        final n = dateKeys.length;
        final available = constraints.maxWidth - labelWidth - gap;
        final dotSize =
            ((available - (n - 1) * dotSpacing) / n).clamp(6.0, 28.0);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Column headers — 7-day only
            if (!isThirtyDay) ...[
              Row(
                children: [
                  const SizedBox(width: labelWidth + gap),
                  ...dateKeys.asMap().entries.map((entry) {
                    final date = DateTime.parse(entry.value);
                    const abbr = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                    return Padding(
                      padding: EdgeInsets.only(
                        right: entry.key < dateKeys.length - 1
                            ? dotSpacing
                            : 0,
                      ),
                      child: SizedBox(
                        width: dotSize,
                        child: Center(
                          child: Text(
                            abbr[date.weekday - 1],
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.textMuted,
                              fontSize: 9,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 6),
            ],
            // One row per habit
            ...HabitConstants.habits.map((habit) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: labelWidth,
                      child: Text(
                        habit.label,
                        style: AppTextStyles.labelSmall
                            .copyWith(color: AppColors.textSecondary),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    SizedBox(width: gap),
                    ...dateKeys.asMap().entries.map((entry) {
                      final isDone =
                          lookup['${habit.type}_${entry.value}'] ?? false;
                      return Padding(
                        padding: EdgeInsets.only(
                          right: entry.key < dateKeys.length - 1
                              ? dotSpacing
                              : 0,
                        ),
                        child: Container(
                          width: dotSize,
                          height: dotSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isDone
                                ? AppColors.accent
                                : const Color(0x00000000),
                            border: isDone
                                ? null
                                : Border.all(
                                    color: AppColors.surfaceAlt,
                                    width: 1.5,
                                  ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              );
            }),
          ],
        );
      },
    );
  }
}
```

- [ ] **Step 2: Commit**

```bash
cd /Users/apple/StudioProjects/life_level_up
git add lib/features/stats/widgets/habit_dot_grid.dart
git commit -m "feat: add HabitDotGrid widget"
```

---

### Task 6: StatsScreen + Final Verification

**Files:**
- Create: `lib/features/stats/screens/stats_screen.dart`

- [ ] **Step 1: Create stats_screen.dart**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../providers/stats_provider.dart';
import '../widgets/habit_dot_grid.dart';
import '../widgets/protein_bar_chart.dart';
import '../widgets/stat_card.dart';
import '../widgets/workout_bar_chart.dart';
import '../widgets/xp_bar_chart.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _thirtyDay = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync =
        ref.watch(statsNotifierProvider(isThirtyDay: _thirtyDay));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(color: AppColors.textPrimary),
        title: Text('Stats & Analytics', style: AppTextStyles.titleLarge),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.accent,
          labelColor: AppColors.accent,
          unselectedLabelColor: AppColors.textMuted,
          labelStyle: AppTextStyles.labelSmall,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Habits'),
            Tab(text: 'Fitness'),
            Tab(text: 'Nutrition'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Range toggle
          Container(
            color: AppColors.background,
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.sm,
              horizontal: AppSpacing.md,
            ),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('7 Days')),
                ButtonSegment(value: true, label: Text('30 Days')),
              ],
              selected: {_thirtyDay},
              onSelectionChanged: (Set<bool> s) =>
                  setState(() => _thirtyDay = s.first),
            ),
          ),
          Expanded(
            child: statsAsync.when(
              loading: () => const _StatsLoading(),
              error: (e, _) => Center(
                child: Text(
                  'Error loading stats',
                  style: AppTextStyles.bodyMedium,
                ),
              ),
              data: (state) => TabBarView(
                controller: _tabController,
                children: [
                  _OverviewTab(state: state, isThirtyDay: _thirtyDay),
                  _HabitsTab(state: state, isThirtyDay: _thirtyDay),
                  _FitnessTab(state: state, isThirtyDay: _thirtyDay),
                  _NutritionTab(state: state, isThirtyDay: _thirtyDay),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Overview ────────────────────────────────────────────────────────────────

class _OverviewTab extends StatelessWidget {
  final StatsState state;
  final bool isThirtyDay;

  const _OverviewTab({required this.state, required this.isThirtyDay});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Current Streak',
                  value: '${state.currentStreak}d',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: StatCard(
                  label: 'Longest Streak',
                  value: '${state.longestStreak}d',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: StatCard(
                  label: 'Level',
                  value: '${state.currentLevel}',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'XP Earned',
            style: AppTextStyles.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          XpBarChart(data: state.xpPerDay, isThirtyDay: isThirtyDay),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

// ── Habits ───────────────────────────────────────────────────────────────────

class _HabitsTab extends StatelessWidget {
  final StatsState state;
  final bool isThirtyDay;

  const _HabitsTab({required this.state, required this.isThirtyDay});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatCard(
            label: 'Avg Completion',
            value: '${state.overallCompletionPercent.round()}%',
            subtext: isThirtyDay ? 'this month' : 'this week',
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Daily Habits', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          HabitDotGrid(
            habitHistory: state.habitHistory,
            dateKeys: state.dateKeys,
            isThirtyDay: isThirtyDay,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

// ── Fitness ──────────────────────────────────────────────────────────────────

class _FitnessTab extends StatelessWidget {
  final StatsState state;
  final bool isThirtyDay;

  const _FitnessTab({required this.state, required this.isThirtyDay});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatCard(
            label: 'Workouts',
            value: '${state.totalWorkouts}',
            subtext: isThirtyDay ? 'this month' : 'this week',
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Workouts Per Day', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          WorkoutBarChart(
            data: state.workoutsPerDay,
            isThirtyDay: isThirtyDay,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

// ── Nutrition ─────────────────────────────────────────────────────────────────

class _NutritionTab extends StatelessWidget {
  final StatsState state;
  final bool isThirtyDay;

  const _NutritionTab({required this.state, required this.isThirtyDay});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Avg Protein',
                  value: '${state.avgDailyProteinG.round()}g',
                  subtext: 'per day',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: StatCard(
                  label: 'Homemade',
                  value: '${state.totalHomemade}',
                  subtext: 'meals',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Protein Per Day', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          ProteinBarChart(
            data: state.proteinPerDay,
            isThirtyDay: isThirtyDay,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

// ── Loading ───────────────────────────────────────────────────────────────────

class _StatsLoading extends StatelessWidget {
  const _StatsLoading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: List.generate(
          4,
          (i) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: LoadingShimmer(height: i == 0 ? 80 : 180),
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Run flutter analyze**

```bash
cd /Users/apple/StudioProjects/life_level_up && flutter analyze
```

Expected: no errors.

- [ ] **Step 3: Build APK to verify full compilation**

```bash
cd /Users/apple/StudioProjects/life_level_up && flutter build apk --debug
```

Expected: Build succeeded.

- [ ] **Step 4: Commit**

```bash
cd /Users/apple/StudioProjects/life_level_up
git add lib/features/stats/
git commit -m "feat: Phase 3c complete — Stats & Analytics screen with 4 tabs"
```

---

## Self-Review

**Spec coverage check:**

| Spec Requirement | Task |
|---|---|
| `/more/stats` route | Task 1 |
| `RouteConstants.stats` | Task 1 |
| MoreScreen tile promoted | Task 1 |
| `StatsNotifier` family provider with `isThirtyDay` | Task 2 |
| `StatsState` with all fields | Task 2 |
| `autoDispose`, no `watchLazy` | Task 2 (autoDispose is default for `@riverpod`) |
| `StatCard` widget | Task 3 |
| `XpBarChart` fl_chart | Task 4 |
| `WorkoutBarChart` fl_chart | Task 4 |
| `ProteinBarChart` + 120g dashed line | Task 4 |
| `HabitDotGrid` with dot lookup | Task 5 |
| `StatsScreen` `ConsumerStatefulWidget` + `TabController` | Task 6 |
| Range toggle `SegmentedButton<bool>` | Task 6 |
| 4 tab views (Overview, Habits, Fitness, Nutrition) | Task 6 |
| Overview: 3 stat cards + XP chart | Task 6 |
| Habits: completion % card + dot grid | Task 6 |
| Fitness: workouts card + workout chart | Task 6 |
| Nutrition: protein/homemade cards + protein chart | Task 6 |
| Loading shimmer state | Task 6 |

All requirements covered. No placeholders.
