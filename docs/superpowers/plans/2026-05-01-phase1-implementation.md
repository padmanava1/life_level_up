# LifeLevelUp Phase 1 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a fully working Phase 1 of LifeLevelUp — App Shell with bottom navigation, Dashboard screen (score ring, XP bar, streak, habits summary), Habits screen (10 daily habits with XP gamification), and the complete XP/level/streak engine — all persisted in Isar.

**Architecture:** Feature-first Flutter with Riverpod (riverpod_annotation code-gen), Isar 3 local DB (singleton), GoRouter StatefulShellRoute (tabs keepAlive), and pure-Dart utility classes (XpEngine, StreakCalculator, AppDateUtils) that are 100% unit-testable without any Flutter or Isar dependency.

**Tech Stack:** Flutter latest stable, Dart, flutter_riverpod ^2.6.1, riverpod_annotation ^2.6.1, isar ^3.1.0+1, isar_flutter_libs ^3.1.0+1, go_router ^14.2.7, google_fonts ^6.2.1, flutter_animate ^4.5.0, lottie ^3.1.3, path_provider ^2.1.4, flutter_local_notifications ^17.2.4, shared_preferences ^2.3.3.

---

## File Map

```
lib/
  core/
    theme/
      app_colors.dart           # Color constants
      app_spacing.dart          # Spacing tokens
      app_text_styles.dart      # TextStyle definitions
      app_theme.dart            # MaterialApp dark theme
    router/
      route_constants.dart      # Route path strings
      app_router.dart           # GoRouter config (StatefulShellRoute)
    services/
      isar_service.dart         # IsarService singleton
      isar_provider.dart        # isarDbProvider (keepAlive Riverpod provider)
    extensions/
      context_extensions.dart   # BuildContext responsive helpers
    constants/
      xp_constants.dart         # XP values, level thresholds, streak bonuses
      habit_constants.dart      # HabitDefinition model + 10 habits list
      quotes_constants.dart     # 30 daily motivational quotes + quoteForDay()
    utils/
      app_date_utils.dart       # toDateKey(), today(), todayKey()
      xp_engine.dart            # xpForHabit(), levelForXp(), streakBonusXp(), levelName()
      streak_calculator.dart    # compute() — pure streak logic
  features/
    dashboard/
      screens/
        dashboard_screen.dart   # DashboardScreen (ConsumerWidget)
      providers/
        dashboard_provider.dart # DashboardState + DashboardNotifier (@riverpod)
      widgets/
        score_ring.dart         # Animated arc ring + % text
        xp_bar.dart             # Level badge + XP progress bar
        streak_card.dart        # Streak count + longest streak
        quote_card.dart         # Daily quote display
        habit_summary_card.dart # Compact today's habits list
    habits/
      screens/
        habits_screen.dart      # HabitsScreen (ConsumerStatefulWidget)
      providers/
        habits_state.dart       # HabitsState data class
        habits_provider.dart    # HabitsNotifier (@riverpod) — XP engine lives here
      widgets/
        habit_tile.dart         # Single habit row (icon + label + XP + checkbox)
        date_strip.dart         # Horizontal scrollable date picker
        day_completion_ring.dart # Small score ring for habits header
    fitness/screens/fitness_screen.dart    # Stub
    meals/screens/meals_screen.dart        # Stub
    more/screens/more_screen.dart          # Stub
  shared/
    models/
      user_profile.dart         # Isar @collection: id, name, totalXp, level, streak
      habit_entry.dart          # Isar @collection: dateKey, habitType, isDone, xpEarned
      daily_score.dart          # Isar @collection: dateKey, completedCount, scorePercent
    widgets/
      app_card.dart             # Dark card with blue border
      app_scaffold.dart         # Scaffold wrapper with theme bg
      app_bottom_nav.dart       # BottomNavigationBar (5 tabs)
      app_shell.dart            # StatefulShellRoute wrapper + WidgetsBindingObserver
      loading_shimmer.dart      # Shimmer placeholder for async data
      coming_soon_card.dart     # Stub screen placeholder card
      xp_animation_overlay.dart # levelUpEventProvider + level-up Lottie overlay
  main.dart

test/
  unit/
    app_date_utils_test.dart
    xp_engine_test.dart
    streak_calculator_test.dart
  widget/
    habit_tile_test.dart
    dashboard_screen_test.dart
  helpers/
    fake_notifiers.dart         # Fake Riverpod notifiers for widget tests
```

---

## Task 1: pubspec.yaml — Add All Dependencies

**Files:**
- Modify: `pubspec.yaml`

- [ ] **Step 1: Replace pubspec.yaml with full dependency set**

```yaml
name: life_level_up
description: "LifeLevelUp — personal habit & XP tracker"
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: ^3.9.2

dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod: ^2.6.1
  riverpod_annotation: ^2.6.1
  isar: ^3.1.0+1
  isar_flutter_libs: ^3.1.0+1
  go_router: ^14.2.7
  flutter_local_notifications: ^17.2.4
  shared_preferences: ^2.3.3
  google_fonts: ^6.2.1
  fl_chart: ^0.69.0
  lottie: ^3.1.3
  flutter_animate: ^4.5.0
  path_provider: ^2.1.4
  cupertino_icons: ^1.0.8

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0
  isar_generator: ^3.1.0+1
  riverpod_generator: ^2.6.1
  build_runner: ^2.4.13
  custom_lint: ^0.7.0
  riverpod_lint: ^2.6.1

flutter:
  uses-material-design: true
```

- [ ] **Step 2: Get packages**

```bash
cd /Users/apple/StudioProjects/life_level_up
flutter pub get
```

Expected: no errors, `pubspec.lock` updated.

- [ ] **Step 3: Create folder structure**

```bash
mkdir -p lib/core/theme lib/core/router lib/core/services lib/core/extensions lib/core/constants lib/core/utils
mkdir -p lib/features/dashboard/screens lib/features/dashboard/providers lib/features/dashboard/widgets
mkdir -p lib/features/habits/screens lib/features/habits/providers lib/features/habits/widgets
mkdir -p lib/features/fitness/screens lib/features/meals/screens lib/features/more/screens
mkdir -p lib/shared/models lib/shared/widgets
mkdir -p test/unit test/widget test/helpers
```

- [ ] **Step 4: Commit**

```bash
git init
git add pubspec.yaml pubspec.lock
git commit -m "chore: add all Phase 1 dependencies"
```

---

## Task 2: Core Theme — AppColors, AppSpacing, AppTextStyles, AppTheme

**Files:**
- Create: `lib/core/theme/app_colors.dart`
- Create: `lib/core/theme/app_spacing.dart`
- Create: `lib/core/theme/app_text_styles.dart`
- Create: `lib/core/theme/app_theme.dart`

- [ ] **Step 1: Create `lib/core/theme/app_colors.dart`**

```dart
import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color background  = Color(0xFF0A0A0F);
  static const Color surface     = Color(0xFF13131A);
  static const Color surfaceAlt  = Color(0xFF1C1C26);
  static const Color accent      = Color(0xFF007AFF);
  static const Color accentGlow  = Color(0x33007AFF);
  static const Color textPrimary    = Color(0xFFFFFFFF);
  static const Color textSecondary  = Color(0xFF8E8E9A);
  static const Color textMuted      = Color(0xFF44444F);
  static const Color success     = Color(0xFF34C759);
  static const Color warning     = Color(0xFFFF9500);
  static const Color error       = Color(0xFFFF3B30);
}
```

- [ ] **Step 2: Create `lib/core/theme/app_spacing.dart`**

```dart
abstract final class AppSpacing {
  static const double xs  = 4.0;
  static const double sm  = 8.0;
  static const double md  = 16.0;
  static const double lg  = 24.0;
  static const double xl  = 32.0;
  static const double xxl = 48.0;
}
```

- [ ] **Step 3: Create `lib/core/theme/app_text_styles.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

abstract final class AppTextStyles {
  static TextStyle get displayLarge => GoogleFonts.inter(
    fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
  );
  static TextStyle get titleLarge => GoogleFonts.inter(
    fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
  );
  static TextStyle get titleMedium => GoogleFonts.inter(
    fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
  );
  static TextStyle get bodyLarge => GoogleFonts.inter(
    fontSize: 15, fontWeight: FontWeight.w400, color: AppColors.textPrimary,
  );
  static TextStyle get bodyMedium => GoogleFonts.inter(
    fontSize: 13, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
  );
  static TextStyle get labelSmall => GoogleFonts.inter(
    fontSize: 11, fontWeight: FontWeight.w500,
    letterSpacing: 0.5, color: AppColors.textSecondary,
  );
}
```

- [ ] **Step 4: Create `lib/core/theme/app_theme.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

abstract final class AppTheme {
  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.accent,
      surface: AppColors.surface,
      error: AppColors.error,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      elevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.surface,
      selectedItemColor: AppColors.accent,
      unselectedItemColor: AppColors.textMuted,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    textTheme: TextTheme(
      displayLarge: AppTextStyles.displayLarge,
      titleLarge: AppTextStyles.titleLarge,
      titleMedium: AppTextStyles.titleMedium,
      bodyLarge: AppTextStyles.bodyLarge,
      bodyMedium: AppTextStyles.bodyMedium,
      labelSmall: AppTextStyles.labelSmall,
    ),
  );
}
```

- [ ] **Step 5: Commit**

```bash
git add lib/core/theme/
git commit -m "feat: add core theme (colors, spacing, text styles, dark theme)"
```

---

## Task 3: Core Constants — XpConstants, HabitConstants, QuotesConstants

**Files:**
- Create: `lib/core/constants/xp_constants.dart`
- Create: `lib/core/constants/habit_constants.dart`
- Create: `lib/core/constants/quotes_constants.dart`

- [ ] **Step 1: Create `lib/core/constants/xp_constants.dart`**

```dart
abstract final class XpConstants {
  static const Map<String, int> xpMap = {
    'wake':     10,
    'workout':  20,
    'walk':     15,
    'protein':  15,
    'water':    10,
    'study':    30,
    'sleep':    15,
    'no_junk':  10,
    'cooking':  10,
    'kitchen':  10,
  };

  static const int level2     = 100;
  static const int level3     = 250;
  static const int level4     = 500;
  static const int levelElite = 1000;

  static const int streak7Bonus  = 50;
  static const int streak30Bonus = 200;
}
```

- [ ] **Step 2: Create `lib/core/constants/habit_constants.dart`**

```dart
import 'package:flutter/material.dart';

class HabitDefinition {
  final String type;
  final String label;
  final IconData icon;
  final int xp;

  const HabitDefinition({
    required this.type,
    required this.label,
    required this.icon,
    required this.xp,
  });
}

abstract final class HabitConstants {
  static const List<HabitDefinition> habits = [
    HabitDefinition(type: 'wake',    label: 'Wake on time',    icon: Icons.alarm,                xp: 10),
    HabitDefinition(type: 'workout', label: 'Workout',          icon: Icons.fitness_center,       xp: 20),
    HabitDefinition(type: 'walk',    label: 'Walk 8k steps',    icon: Icons.directions_walk,      xp: 15),
    HabitDefinition(type: 'protein', label: 'Protein goal',     icon: Icons.restaurant,           xp: 15),
    HabitDefinition(type: 'water',   label: 'Water 3L',         icon: Icons.water_drop,           xp: 10),
    HabitDefinition(type: 'study',   label: 'Study 4h',         icon: Icons.menu_book,            xp: 30),
    HabitDefinition(type: 'sleep',   label: 'Sleep on time',    icon: Icons.bedtime,              xp: 15),
    HabitDefinition(type: 'no_junk', label: 'No junk food',     icon: Icons.no_food,              xp: 10),
    HabitDefinition(type: 'cooking', label: 'Cooking done',     icon: Icons.kitchen,              xp: 10),
    HabitDefinition(type: 'kitchen', label: 'Kitchen cleanup',  icon: Icons.cleaning_services,    xp: 10),
  ];

  static HabitDefinition? byType(String type) {
    try {
      return habits.firstWhere((h) => h.type == type);
    } catch (_) {
      return null;
    }
  }
}
```

- [ ] **Step 3: Create `lib/core/constants/quotes_constants.dart`**

```dart
abstract final class QuotesConstants {
  static const List<String> quotes = [
    'Consistency beats intensity. Show up every day.',
    'Your future self is watching. Make them proud.',
    'Small daily improvements lead to stunning results.',
    'The secret of your future is hidden in your daily routine.',
    'Success is the sum of small efforts repeated day in and day out.',
    'Do something today that your future self will thank you for.',
    'You don\'t rise to the level of your goals. You fall to the level of your systems.',
    'Motivation gets you started. Habit keeps you going.',
    'Every day you miss playing is a day you get better.',
    'Build today so you can enjoy tomorrow.',
    'The only bad workout is the one that didn\'t happen.',
    'Discipline is choosing what you want most over what you want now.',
    'One percent better every day is 37x better in a year.',
    'Your habits are your identity. Choose wisely.',
    'The pain of discipline is far less than the pain of regret.',
    'Champions train, losers complain.',
    'Eat right. Train hard. Think positive. Sleep well. Repeat.',
    'Take care of your body. It\'s the only place you have to live.',
    'Study hard. Work smart. Live well.',
    'You are what you repeatedly do.',
    'The difference between who you are and who you want to be is what you do.',
    'Energy flows where attention goes.',
    'Excellence is not a destination, it\'s a continuous journey.',
    'Fall seven times. Stand up eight.',
    'Push yourself because no one else is going to do it for you.',
    'Dream it. Wish it. Do it.',
    'Little by little, a little becomes a lot.',
    'The harder you work, the luckier you get.',
    'Believe you can and you\'re halfway there.',
    'Make today count. Future you is watching.',
  ];

  static String quoteForDay(DateTime date) {
    return quotes[date.day % quotes.length];
  }
}
```

- [ ] **Step 4: Commit**

```bash
git add lib/core/constants/
git commit -m "feat: add XP, habit, and quotes constants"
```

---

## Task 4: AppDateUtils — with Unit Tests

**Files:**
- Create: `lib/core/utils/app_date_utils.dart`
- Create: `test/unit/app_date_utils_test.dart`

- [ ] **Step 1: Write failing tests**

Create `test/unit/app_date_utils_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:life_level_up/core/utils/app_date_utils.dart';

void main() {
  group('AppDateUtils', () {
    test('toDateKey formats date as YYYY-MM-DD', () {
      final date = DateTime(2026, 5, 1);
      expect(AppDateUtils.toDateKey(date), '2026-05-01');
    });

    test('toDateKey pads single-digit month and day', () {
      final date = DateTime(2026, 1, 9);
      expect(AppDateUtils.toDateKey(date), '2026-01-09');
    });

    test('today() returns date with time zeroed', () {
      final today = AppDateUtils.today();
      expect(today.hour, 0);
      expect(today.minute, 0);
      expect(today.second, 0);
      expect(today.millisecond, 0);
    });

    test('todayKey() matches toDateKey(today())', () {
      expect(AppDateUtils.todayKey(), AppDateUtils.toDateKey(AppDateUtils.today()));
    });
  });
}
```

- [ ] **Step 2: Run test — expect failure**

```bash
flutter test test/unit/app_date_utils_test.dart
```

Expected: FAIL — `Target of URI doesn't exist`.

- [ ] **Step 3: Create `lib/core/utils/app_date_utils.dart`**

```dart
abstract final class AppDateUtils {
  static String toDateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static DateTime today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static String todayKey() => toDateKey(today());
}
```

- [ ] **Step 4: Run tests — expect pass**

```bash
flutter test test/unit/app_date_utils_test.dart
```

Expected: All 4 tests PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/core/utils/app_date_utils.dart test/unit/app_date_utils_test.dart
git commit -m "feat: add AppDateUtils with unit tests"
```

---

## Task 5: XpEngine — with Unit Tests

**Files:**
- Create: `lib/core/utils/xp_engine.dart`
- Create: `test/unit/xp_engine_test.dart`

- [ ] **Step 1: Write failing tests**

Create `test/unit/xp_engine_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:life_level_up/core/utils/xp_engine.dart';

void main() {
  group('XpEngine.xpForHabit', () {
    test('returns correct XP for known habit types', () {
      expect(XpEngine.xpForHabit('wake'),    10);
      expect(XpEngine.xpForHabit('workout'), 20);
      expect(XpEngine.xpForHabit('walk'),    15);
      expect(XpEngine.xpForHabit('protein'), 15);
      expect(XpEngine.xpForHabit('water'),   10);
      expect(XpEngine.xpForHabit('study'),   30);
      expect(XpEngine.xpForHabit('sleep'),   15);
      expect(XpEngine.xpForHabit('no_junk'), 10);
      expect(XpEngine.xpForHabit('cooking'), 10);
      expect(XpEngine.xpForHabit('kitchen'), 10);
    });

    test('returns 0 for unknown habit type', () {
      expect(XpEngine.xpForHabit('unknown'), 0);
    });
  });

  group('XpEngine.levelForXp', () {
    test('0 XP = Level 1', () => expect(XpEngine.levelForXp(0), 1));
    test('99 XP = Level 1', () => expect(XpEngine.levelForXp(99), 1));
    test('100 XP = Level 2', () => expect(XpEngine.levelForXp(100), 2));
    test('249 XP = Level 2', () => expect(XpEngine.levelForXp(249), 2));
    test('250 XP = Level 3', () => expect(XpEngine.levelForXp(250), 3));
    test('499 XP = Level 3', () => expect(XpEngine.levelForXp(499), 3));
    test('500 XP = Level 4', () => expect(XpEngine.levelForXp(500), 4));
    test('999 XP = Level 4', () => expect(XpEngine.levelForXp(999), 4));
    test('1000 XP = Level 5 (Elite)', () => expect(XpEngine.levelForXp(1000), 5));
    test('9999 XP = Level 5 (Elite)', () => expect(XpEngine.levelForXp(9999), 5));
  });

  group('XpEngine.streakBonusXp', () {
    test('returns 50 for 7-day streak', () => expect(XpEngine.streakBonusXp(7), 50));
    test('returns 200 for 30-day streak', () => expect(XpEngine.streakBonusXp(30), 200));
    test('returns null for other streaks', () {
      expect(XpEngine.streakBonusXp(1), isNull);
      expect(XpEngine.streakBonusXp(6), isNull);
      expect(XpEngine.streakBonusXp(8), isNull);
      expect(XpEngine.streakBonusXp(29), isNull);
      expect(XpEngine.streakBonusXp(31), isNull);
    });
  });

  group('XpEngine.levelName', () {
    test('maps level numbers to names', () {
      expect(XpEngine.levelName(1), 'Beginner');
      expect(XpEngine.levelName(2), 'Rising');
      expect(XpEngine.levelName(3), 'Focused');
      expect(XpEngine.levelName(4), 'Champion');
      expect(XpEngine.levelName(5), 'Elite');
    });
  });
}
```

- [ ] **Step 2: Run test — expect failure**

```bash
flutter test test/unit/xp_engine_test.dart
```

Expected: FAIL.

- [ ] **Step 3: Create `lib/core/utils/xp_engine.dart`**

```dart
import '../constants/xp_constants.dart';

abstract final class XpEngine {
  static int xpForHabit(String habitType) =>
      XpConstants.xpMap[habitType] ?? 0;

  static int levelForXp(int totalXp) {
    if (totalXp >= XpConstants.levelElite) return 5;
    if (totalXp >= XpConstants.level4) return 4;
    if (totalXp >= XpConstants.level3) return 3;
    if (totalXp >= XpConstants.level2) return 2;
    return 1;
  }

  static int? streakBonusXp(int newStreak) {
    if (newStreak == 7) return XpConstants.streak7Bonus;
    if (newStreak == 30) return XpConstants.streak30Bonus;
    return null;
  }

  static String levelName(int level) {
    const names = {
      1: 'Beginner',
      2: 'Rising',
      3: 'Focused',
      4: 'Champion',
      5: 'Elite',
    };
    return names[level] ?? 'Beginner';
  }

  static int xpNeededForLevel(int level) {
    const thresholds = {1: 0, 2: 100, 3: 250, 4: 500, 5: 1000};
    return thresholds[level] ?? 0;
  }

  static int? xpNeededForNextLevel(int level) {
    const thresholds = {1: 100, 2: 250, 3: 500, 4: 1000};
    return thresholds[level];
  }
}
```

- [ ] **Step 4: Run tests — expect pass**

```bash
flutter test test/unit/xp_engine_test.dart
```

Expected: All tests PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/core/utils/xp_engine.dart test/unit/xp_engine_test.dart
git commit -m "feat: add XpEngine with unit tests"
```

---

## Task 6: StreakCalculator — with Unit Tests

**Files:**
- Create: `lib/core/utils/streak_calculator.dart`
- Create: `test/unit/streak_calculator_test.dart`

- [ ] **Step 1: Write failing tests**

Create `test/unit/streak_calculator_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:life_level_up/core/utils/streak_calculator.dart';

void main() {
  group('StreakCalculator.compute', () {
    test('returns 1 when no prior activity (empty lastActiveDateKey)', () {
      final result = StreakCalculator.compute(
        currentStreak: 0,
        lastActiveDateKey: '',
        todayKey: '2026-05-01',
      );
      expect(result, 1);
    });

    test('returns same streak when called again on same day', () {
      final result = StreakCalculator.compute(
        currentStreak: 5,
        lastActiveDateKey: '2026-05-01',
        todayKey: '2026-05-01',
      );
      expect(result, 5);
    });

    test('increments streak for consecutive day', () {
      final result = StreakCalculator.compute(
        currentStreak: 5,
        lastActiveDateKey: '2026-04-30',
        todayKey: '2026-05-01',
      );
      expect(result, 6);
    });

    test('resets streak to 1 after gap of 2+ days', () {
      final result = StreakCalculator.compute(
        currentStreak: 10,
        lastActiveDateKey: '2026-04-28',
        todayKey: '2026-05-01',
      );
      expect(result, 1);
    });

    test('resets streak to 1 after gap of 1 month', () {
      final result = StreakCalculator.compute(
        currentStreak: 30,
        lastActiveDateKey: '2026-04-01',
        todayKey: '2026-05-01',
      );
      expect(result, 1);
    });
  });
}
```

- [ ] **Step 2: Run test — expect failure**

```bash
flutter test test/unit/streak_calculator_test.dart
```

Expected: FAIL.

- [ ] **Step 3: Create `lib/core/utils/streak_calculator.dart`**

```dart
abstract final class StreakCalculator {
  static int compute({
    required int currentStreak,
    required String lastActiveDateKey,
    required String todayKey,
  }) {
    if (lastActiveDateKey.isEmpty) return 1;
    if (lastActiveDateKey == todayKey) return currentStreak;

    final last = DateTime.parse(lastActiveDateKey);
    final today = DateTime.parse(todayKey);
    final diff = today.difference(last).inDays;

    if (diff == 1) return currentStreak + 1;
    return 1;
  }
}
```

- [ ] **Step 4: Run tests — expect pass**

```bash
flutter test test/unit/streak_calculator_test.dart
```

Expected: All 5 tests PASS.

- [ ] **Step 5: Run all unit tests**

```bash
flutter test test/unit/
```

Expected: All 14 tests PASS across 3 test files.

- [ ] **Step 6: Commit**

```bash
git add lib/core/utils/streak_calculator.dart test/unit/streak_calculator_test.dart
git commit -m "feat: add StreakCalculator with unit tests"
```

---

## Task 7: Isar Models — UserProfile, HabitEntry, DailyScore

**Files:**
- Create: `lib/shared/models/user_profile.dart`
- Create: `lib/shared/models/habit_entry.dart`
- Create: `lib/shared/models/daily_score.dart`

- [ ] **Step 1: Create `lib/shared/models/user_profile.dart`**

```dart
import 'package:isar/isar.dart';

part 'user_profile.g.dart';

@collection
class UserProfile {
  Id id = Isar.autoIncrement;

  late String name;
  late int totalXp;
  late int currentLevel;
  late int currentStreak;
  late int longestStreak;

  // 'YYYY-MM-DD' format. Empty string means never active.
  late String lastActiveDateKey;
}
```

- [ ] **Step 2: Create `lib/shared/models/habit_entry.dart`**

```dart
import 'package:isar/isar.dart';

part 'habit_entry.g.dart';

@collection
class HabitEntry {
  Id id = Isar.autoIncrement;

  // Composite unique index: one entry per (date, habitType)
  @Index(composite: [CompositeIndex('habitType')], unique: true)
  late String dateKey; // 'YYYY-MM-DD'

  @Index()
  late String habitType; // e.g. 'wake', 'workout'

  late bool isDone;
  late int xpEarned;

  int? completedAtMs; // milliseconds since epoch, null when not done
}
```

- [ ] **Step 3: Create `lib/shared/models/daily_score.dart`**

```dart
import 'package:isar/isar.dart';

part 'daily_score.g.dart';

@collection
class DailyScore {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String dateKey; // 'YYYY-MM-DD'

  late int completedCount;
  late int totalCount;        // always 10
  late double scorePercent;   // completedCount / totalCount * 100
  late int totalXpEarned;
}
```

- [ ] **Step 4: Commit (before code gen)**

```bash
git add lib/shared/models/
git commit -m "feat: add Isar collection models (UserProfile, HabitEntry, DailyScore)"
```

---

## Task 8: Code Generation — build_runner

**Files:**
- Create (generated): `lib/shared/models/user_profile.g.dart`
- Create (generated): `lib/shared/models/habit_entry.g.dart`
- Create (generated): `lib/shared/models/daily_score.g.dart`

- [ ] **Step 1: Run build_runner**

```bash
dart run build_runner build --delete-conflicting-outputs
```

Expected output includes:
```
[INFO] Writing lib/shared/models/user_profile.g.dart
[INFO] Writing lib/shared/models/habit_entry.g.dart
[INFO] Writing lib/shared/models/daily_score.g.dart
[INFO] Succeeded after ...
```

- [ ] **Step 2: Verify generated files exist**

```bash
ls lib/shared/models/*.g.dart
```

Expected: 3 `.g.dart` files listed.

- [ ] **Step 3: Commit generated files**

```bash
git add lib/shared/models/*.g.dart
git commit -m "chore: add Isar generated model files"
```

---

## Task 9: IsarService + isarDbProvider

**Files:**
- Create: `lib/core/services/isar_service.dart`
- Create: `lib/core/services/isar_provider.dart`

- [ ] **Step 1: Create `lib/core/services/isar_service.dart`**

```dart
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../../shared/models/user_profile.dart';
import '../../shared/models/habit_entry.dart';
import '../../shared/models/daily_score.dart';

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
      [UserProfileSchema, HabitEntrySchema, DailyScoreSchema],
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

- [ ] **Step 2: Create `lib/core/services/isar_provider.dart`**

```dart
import 'package:isar/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'isar_service.dart';

part 'isar_provider.g.dart';

@Riverpod(keepAlive: true)
Future<Isar> isarDb(IsarDbRef ref) async {
  return IsarService.instance.db;
}
```

- [ ] **Step 3: Run build_runner to generate isar_provider.g.dart**

```bash
dart run build_runner build --delete-conflicting-outputs
```

Expected: `lib/core/services/isar_provider.g.dart` created.

- [ ] **Step 4: Commit**

```bash
git add lib/core/services/ 
git commit -m "feat: add IsarService singleton and isarDbProvider"
```

---

## Task 10: Context Extensions

**Files:**
- Create: `lib/core/extensions/context_extensions.dart`

- [ ] **Step 1: Create `lib/core/extensions/context_extensions.dart`**

```dart
import 'package:flutter/material.dart';

extension BuildContextX on BuildContext {
  double get screenWidth  => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;

  // Treat anything under 380dp logical width as a small phone
  bool get isSmallPhone => screenWidth < 380;

  ThemeData get theme    => Theme.of(this);
  TextTheme  get textTheme => Theme.of(this).textTheme;
}
```

- [ ] **Step 2: Commit**

```bash
git add lib/core/extensions/context_extensions.dart
git commit -m "feat: add BuildContext responsive extensions"
```

---

## Task 11: GoRouter — RouteConstants + AppRouter

**Files:**
- Create: `lib/core/router/route_constants.dart`
- Create: `lib/core/router/app_router.dart`

Note: AppShell and the screen imports are wired here. Screen files are created in later tasks. Write imports pointing to the correct future paths — the app won't compile until all screens exist (Task 14).

- [ ] **Step 1: Create `lib/core/router/route_constants.dart`**

```dart
abstract final class RouteConstants {
  static const String dashboard = '/';
  static const String habits    = '/habits';
  static const String fitness   = '/fitness';
  static const String meals     = '/meals';
  static const String more      = '/more';
}
```

- [ ] **Step 2: Create `lib/core/router/app_router.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/habits/screens/habits_screen.dart';
import '../../features/fitness/screens/fitness_screen.dart';
import '../../features/meals/screens/meals_screen.dart';
import '../../features/more/screens/more_screen.dart';
import '../../shared/widgets/app_shell.dart';
import 'route_constants.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: RouteConstants.dashboard,
  // Auth guard slot: return '/login' when unauthenticated, null when ok.
  redirect: (context, state) => null,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(navigationShell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: RouteConstants.dashboard, builder: (_, __) => const DashboardScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: RouteConstants.habits,   builder: (_, __) => const HabitsScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: RouteConstants.fitness,  builder: (_, __) => const FitnessScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: RouteConstants.meals,    builder: (_, __) => const MealsScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: RouteConstants.more,     builder: (_, __) => const MoreScreen()),
        ]),
      ],
    ),
  ],
);
```

- [ ] **Step 3: Commit**

```bash
git add lib/core/router/
git commit -m "feat: add GoRouter config with StatefulShellRoute (tab keepAlive)"
```

---

## Task 12: Shared Widgets — AppCard, AppScaffold, LoadingShimmer, ComingSoonCard

**Files:**
- Create: `lib/shared/widgets/app_card.dart`
- Create: `lib/shared/widgets/app_scaffold.dart`
- Create: `lib/shared/widgets/loading_shimmer.dart`
- Create: `lib/shared/widgets/coming_soon_card.dart`

- [ ] **Step 1: Create `lib/shared/widgets/app_card.dart`**

```dart
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const AppCard({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.accentGlow, width: 1),
      ),
      child: child,
    );
  }
}
```

- [ ] **Step 2: Create `lib/shared/widgets/app_scaffold.dart`**

```dart
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class AppScaffold extends StatelessWidget {
  final Widget body;
  final String? title;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  const AppScaffold({
    super.key,
    required this.body,
    this.title,
    this.actions,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: title != null
          ? AppBar(
              title: Text(title!),
              actions: actions,
              backgroundColor: AppColors.background,
              elevation: 0,
            )
          : null,
      body: body,
      floatingActionButton: floatingActionButton,
    );
  }
}
```

- [ ] **Step 3: Create `lib/shared/widgets/loading_shimmer.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';

class LoadingShimmer extends StatelessWidget {
  final double height;
  final double? width;
  final double borderRadius;

  const LoadingShimmer({
    super.key,
    required this.height,
    this.width,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    )
        .animate(onPlay: (c) => c.repeat())
        .shimmer(
          duration: 1200.ms,
          color: AppColors.textMuted.withOpacity(0.3),
        );
  }
}
```

- [ ] **Step 4: Create `lib/shared/widgets/coming_soon_card.dart`**

```dart
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_scaffold.dart';

class ComingSoonCard extends StatelessWidget {
  final String moduleName;
  final IconData icon;

  const ComingSoonCard({super.key, required this.moduleName, required this.icon});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.accent, size: 56),
            const SizedBox(height: AppSpacing.md),
            Text(moduleName, style: AppTextStyles.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Coming in Phase 2',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 5: Commit**

```bash
git add lib/shared/widgets/app_card.dart lib/shared/widgets/app_scaffold.dart \
        lib/shared/widgets/loading_shimmer.dart lib/shared/widgets/coming_soon_card.dart
git commit -m "feat: add shared widgets (AppCard, AppScaffold, LoadingShimmer, ComingSoonCard)"
```

---

## Task 13: AppBottomNav + AppShell

**Files:**
- Create: `lib/shared/widgets/app_bottom_nav.dart`
- Create: `lib/shared/widgets/app_shell.dart`

- [ ] **Step 1: Create `lib/shared/widgets/app_bottom_nav.dart`**

```dart
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNav({super.key, required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.surfaceAlt, width: 1)),
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.check_circle_outline_rounded), label: 'Habits'),
          BottomNavigationBarItem(icon: Icon(Icons.fitness_center_rounded), label: 'Fitness'),
          BottomNavigationBarItem(icon: Icon(Icons.restaurant_menu_rounded), label: 'Meals'),
          BottomNavigationBarItem(icon: Icon(Icons.more_horiz_rounded), label: 'More'),
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: Create `lib/shared/widgets/app_shell.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import 'app_bottom_nav.dart';
import 'xp_animation_overlay.dart';

class AppShell extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // All Isar writes are async and immediate in HabitsNotifier,
  // so no explicit save is needed on pause in Phase 1.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          widget.navigationShell,
          const XpAnimationOverlay(),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: widget.navigationShell.currentIndex,
        onTap: (index) => widget.navigationShell.goBranch(
          index,
          initialLocation: index == widget.navigationShell.currentIndex,
        ),
      ),
    );
  }
}
```

- [ ] **Step 3: Commit**

```bash
git add lib/shared/widgets/app_bottom_nav.dart lib/shared/widgets/app_shell.dart
git commit -m "feat: add AppBottomNav and AppShell with lifecycle observer"
```

---

## Task 14: Stub Screens + main.dart

**Files:**
- Create: `lib/features/fitness/screens/fitness_screen.dart`
- Create: `lib/features/meals/screens/meals_screen.dart`
- Create: `lib/features/more/screens/more_screen.dart`
- Modify: `lib/main.dart`

Note: DashboardScreen and HabitsScreen are created in later tasks. For now, create placeholder files so the router compiles.

- [ ] **Step 1: Create stub DashboardScreen placeholder**

Create `lib/features/dashboard/screens/dashboard_screen.dart`:

```dart
import 'package:flutter/material.dart';
import '../../../shared/widgets/coming_soon_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonCard(moduleName: 'Dashboard', icon: Icons.dashboard_rounded);
  }
}
```

- [ ] **Step 2: Create stub HabitsScreen placeholder**

Create `lib/features/habits/screens/habits_screen.dart`:

```dart
import 'package:flutter/material.dart';
import '../../../shared/widgets/coming_soon_card.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonCard(moduleName: 'Habits', icon: Icons.check_circle_outline_rounded);
  }
}
```

- [ ] **Step 3: Create `lib/features/fitness/screens/fitness_screen.dart`**

```dart
import 'package:flutter/material.dart';
import '../../../shared/widgets/coming_soon_card.dart';

class FitnessScreen extends StatelessWidget {
  const FitnessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonCard(moduleName: 'Fitness', icon: Icons.fitness_center_rounded);
  }
}
```

- [ ] **Step 4: Create `lib/features/meals/screens/meals_screen.dart`**

```dart
import 'package:flutter/material.dart';
import '../../../shared/widgets/coming_soon_card.dart';

class MealsScreen extends StatelessWidget {
  const MealsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonCard(moduleName: 'Meals & Nutrition', icon: Icons.restaurant_menu_rounded);
  }
}
```

- [ ] **Step 5: Create `lib/features/more/screens/more_screen.dart`**

```dart
import 'package:flutter/material.dart';
import '../../../shared/widgets/coming_soon_card.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonCard(moduleName: 'More', icon: Icons.more_horiz_rounded);
  }
}
```

- [ ] **Step 6: Write `lib/main.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'core/router/app_router.dart';
import 'core/services/isar_service.dart';
import 'core/theme/app_theme.dart';

final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Open Isar and create default UserProfile on first launch
  await IsarService.instance.db;
  await IsarService.instance.getOrCreateProfile();

  // Initialize local notifications
  const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  const initSettings = InitializationSettings(android: androidInit);
  await flutterLocalNotificationsPlugin.initialize(initSettings);

  runApp(const ProviderScope(child: LifeLevelUpApp()));
}

class LifeLevelUpApp extends StatelessWidget {
  const LifeLevelUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'LifeLevelUp',
      theme: AppTheme.dark,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
```

- [ ] **Step 7: Verify app compiles and launches**

```bash
flutter run
```

Expected: App launches with dark background, bottom nav with 5 tabs, each showing a "Coming Soon" card. No errors in console.

- [ ] **Step 8: Commit**

```bash
git add lib/features/ lib/main.dart lib/shared/widgets/app_shell.dart
git commit -m "feat: add stub screens and main.dart — app boots with navigation"
```

---

## Task 15: levelUpEventProvider + XpAnimationOverlay

**Files:**
- Create: `lib/shared/widgets/xp_animation_overlay.dart`

- [ ] **Step 1: Create `lib/shared/widgets/xp_animation_overlay.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/xp_engine.dart';

// Holds the level number when a level-up occurs. Null means no active event.
final levelUpEventProvider = StateProvider<int?>((ref) => null);

class XpAnimationOverlay extends ConsumerWidget {
  const XpAnimationOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final level = ref.watch(levelUpEventProvider);
    if (level == null) return const SizedBox.shrink();

    return _LevelUpOverlay(
      level: level,
      onComplete: () => ref.read(levelUpEventProvider.notifier).state = null,
    );
  }
}

class _LevelUpOverlay extends StatefulWidget {
  final int level;
  final VoidCallback onComplete;

  const _LevelUpOverlay({required this.level, required this.onComplete});

  @override
  State<_LevelUpOverlay> createState() => _LevelUpOverlayState();
}

class _LevelUpOverlayState extends State<_LevelUpOverlay> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2500), widget.onComplete);
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Container(
          color: Colors.black54,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.emoji_events, color: AppColors.accent, size: 80)
                    .animate()
                    .scale(begin: const Offset(0, 0), end: const Offset(1, 1), duration: 400.ms, curve: Curves.elasticOut)
                    .then()
                    .shake(duration: 300.ms),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Level ${widget.level} Unlocked!',
                  style: AppTextStyles.displayLarge.copyWith(color: AppColors.accent),
                )
                    .animate(delay: 300.ms)
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.3, end: 0),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  XpEngine.levelName(widget.level),
                  style: AppTextStyles.titleLarge.copyWith(color: AppColors.textSecondary),
                )
                    .animate(delay: 500.ms)
                    .fadeIn(duration: 300.ms),
              ],
            ),
          ),
        )
            .animate()
            .fadeIn(duration: 300.ms)
            .then(delay: 1800.ms)
            .fadeOut(duration: 400.ms),
      ),
    );
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add lib/shared/widgets/xp_animation_overlay.dart
git commit -m "feat: add levelUpEventProvider and XpAnimationOverlay"
```

---

## Task 16: HabitsState + HabitsNotifier

**Files:**
- Create: `lib/features/habits/providers/habits_state.dart`
- Create: `lib/features/habits/providers/habits_provider.dart`
- Create: `lib/features/habits/providers/habits_provider.g.dart` (generated)

- [ ] **Step 1: Create `lib/features/habits/providers/habits_state.dart`**

```dart
import '../../../core/utils/app_date_utils.dart';
import '../../../shared/models/habit_entry.dart';
import '../../../shared/models/daily_score.dart';

class HabitsState {
  final List<HabitEntry> entries;
  final String selectedDateKey;
  final DailyScore? dailyScore;

  const HabitsState({
    required this.entries,
    required this.selectedDateKey,
    this.dailyScore,
  });

  bool get isToday => selectedDateKey == AppDateUtils.todayKey();

  int get completedCount => entries.where((e) => e.isDone).length;

  double get completionPercent =>
      entries.isEmpty ? 0.0 : completedCount / entries.length;

  HabitsState copyWith({
    List<HabitEntry>? entries,
    String? selectedDateKey,
    DailyScore? dailyScore,
  }) {
    return HabitsState(
      entries: entries ?? this.entries,
      selectedDateKey: selectedDateKey ?? this.selectedDateKey,
      dailyScore: dailyScore ?? this.dailyScore,
    );
  }
}
```

- [ ] **Step 2: Create `lib/features/habits/providers/habits_provider.dart`**

```dart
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
```

- [ ] **Step 3: Run build_runner**

```bash
dart run build_runner build --delete-conflicting-outputs
```

Expected: `lib/features/habits/providers/habits_provider.g.dart` created.

- [ ] **Step 4: Commit**

```bash
git add lib/features/habits/providers/
git commit -m "feat: add HabitsState and HabitsNotifier with full XP engine"
```

---

## Task 17: Habit Widgets — HabitTile, DateStrip, DayCompletionRing

**Files:**
- Create: `lib/features/habits/widgets/habit_tile.dart`
- Create: `lib/features/habits/widgets/date_strip.dart`
- Create: `lib/features/habits/widgets/day_completion_ring.dart`

- [ ] **Step 1: Create `lib/features/habits/widgets/habit_tile.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/habit_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/habit_entry.dart';
import '../../../shared/widgets/app_card.dart';

class HabitTile extends StatefulWidget {
  final HabitEntry entry;
  final HabitDefinition definition;
  final VoidCallback? onToggle; // null = read-only

  const HabitTile({
    super.key,
    required this.entry,
    required this.definition,
    this.onToggle,
  });

  @override
  State<HabitTile> createState() => _HabitTileState();
}

class _HabitTileState extends State<HabitTile> {
  bool _showXpBadge = false;

  void _handleToggle() {
    if (widget.onToggle == null) return;
    HapticFeedback.lightImpact();
    if (!widget.entry.isDone) {
      setState(() => _showXpBadge = true);
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) setState(() => _showXpBadge = false);
      });
    }
    widget.onToggle!();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: _handleToggle,
          child: AppCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                _HabitIcon(
                  icon: widget.definition.icon,
                  isDone: widget.entry.isDone,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.definition.label,
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: widget.entry.isDone
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        '+${widget.definition.xp} XP',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
                _HabitCheckbox(isDone: widget.entry.isDone),
              ],
            ),
          ),
        ),
        if (_showXpBadge)
          Positioned(
            right: 48,
            top: -8,
            child: Text(
              '+${widget.definition.xp} XP',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.accent,
                fontWeight: FontWeight.w700,
              ),
            )
                .animate()
                .fadeIn(duration: 150.ms)
                .slideY(begin: 0, end: -1.5, duration: 800.ms, curve: Curves.easeOut)
                .fadeOut(delay: 500.ms, duration: 300.ms),
          ),
      ],
    );
  }
}

class _HabitIcon extends StatelessWidget {
  final IconData icon;
  final bool isDone;

  const _HabitIcon({required this.icon, required this.isDone});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isDone
            ? AppColors.accent.withOpacity(0.15)
            : AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        color: isDone ? AppColors.accent : AppColors.textMuted,
        size: 20,
      ),
    );
  }
}

class _HabitCheckbox extends StatelessWidget {
  final bool isDone;

  const _HabitCheckbox({required this.isDone});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: isDone ? AppColors.accent : Colors.transparent,
        border: Border.all(
          color: isDone ? AppColors.accent : AppColors.textMuted,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: isDone
          ? const Icon(Icons.check, color: Colors.white, size: 18)
          : null,
    );
  }
}
```

- [ ] **Step 2: Create `lib/features/habits/widgets/date_strip.dart`**

```dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_date_utils.dart';

class DateStrip extends StatefulWidget {
  final String selectedDateKey;
  final ValueChanged<String> onDateSelected;

  const DateStrip({
    super.key,
    required this.selectedDateKey,
    required this.onDateSelected,
  });

  @override
  State<DateStrip> createState() => _DateStripState();
}

class _DateStripState extends State<DateStrip> {
  late final ScrollController _scrollController;
  late final List<DateTime> _dates;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    final today = AppDateUtils.today();
    _dates = List.generate(30, (i) => today.subtract(Duration(days: 29 - i)));
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToEnd());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  static const List<String> _dayAbbrs = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72,
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        itemCount: _dates.length,
        itemExtent: 56,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemBuilder: (context, i) {
          final date = _dates[i];
          final key = AppDateUtils.toDateKey(date);
          final isSelected = key == widget.selectedDateKey;
          final isToday = key == AppDateUtils.todayKey();

          return GestureDetector(
            onTap: () => widget.onDateSelected(key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.accent : AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(12),
                border: isToday && !isSelected
                    ? Border.all(color: AppColors.accent, width: 1)
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _dayAbbrs[date.weekday - 1],
                    style: AppTextStyles.labelSmall.copyWith(
                      color: isSelected ? Colors.white : AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${date.day}',
                    style: AppTextStyles.titleMedium.copyWith(
                      color: isSelected ? Colors.white : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
```

- [ ] **Step 3: Create `lib/features/habits/widgets/day_completion_ring.dart`**

```dart
import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class DayCompletionRing extends StatelessWidget {
  final double percent; // 0.0 to 1.0
  final double size;
  final bool showLabel;

  const DayCompletionRing({
    super.key,
    required this.percent,
    this.size = 80,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: percent.clamp(0.0, 1.0)),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOutCubic,
          builder: (context, value, _) => CustomPaint(
            painter: _RingPainter(value),
            child: showLabel
                ? Center(
                    child: Text(
                      '${(value * 100).round()}%',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double percent;

  const _RingPainter(this.percent);

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 6.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.surfaceAlt
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke,
    );

    if (percent > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * percent,
        false,
        Paint()
          ..color = AppColors.accent
          ..strokeWidth = strokeWidth
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.percent != percent;
}
```

- [ ] **Step 4: Commit**

```bash
git add lib/features/habits/widgets/
git commit -m "feat: add HabitTile, DateStrip, and DayCompletionRing widgets"
```

---

## Task 18: HabitsScreen

**Files:**
- Modify: `lib/features/habits/screens/habits_screen.dart` (replace stub)

- [ ] **Step 1: Replace `lib/features/habits/screens/habits_screen.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/habit_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/app_date_utils.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../providers/habits_provider.dart';
import '../widgets/date_strip.dart';
import '../widgets/day_completion_ring.dart';
import '../widgets/habit_tile.dart';

class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitsNotifierProvider);

    return AppScaffold(
      body: habitsAsync.when(
        loading: () => const _HabitsLoading(),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (state) => Column(
          children: [
            _HabitsHeader(
              completionPercent: state.completionPercent,
              completedCount: state.completedCount,
              totalCount: state.entries.length,
              selectedDateKey: state.selectedDateKey,
            ),
            DateStrip(
              selectedDateKey: state.selectedDateKey,
              onDateSelected: (key) =>
                  ref.read(habitsNotifierProvider.notifier).selectDate(key),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                itemCount: state.entries.length,
                separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, i) {
                  final entry = state.entries[i];
                  final def = HabitConstants.byType(entry.habitType);
                  if (def == null) return const SizedBox.shrink();
                  return HabitTile(
                    entry: entry,
                    definition: def,
                    onToggle: state.isToday
                        ? () => ref
                            .read(habitsNotifierProvider.notifier)
                            .toggleHabit(entry.habitType)
                        : null,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitsHeader extends StatelessWidget {
  final double completionPercent;
  final int completedCount;
  final int totalCount;
  final String selectedDateKey;

  const _HabitsHeader({
    required this.completionPercent,
    required this.completedCount,
    required this.totalCount,
    required this.selectedDateKey,
  });

  @override
  Widget build(BuildContext context) {
    final isToday = selectedDateKey == AppDateUtils.todayKey();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
        child: Row(
          children: [
            DayCompletionRing(percent: completionPercent),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isToday ? "Today's Habits" : selectedDateKey,
                    style: AppTextStyles.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '$completedCount of $totalCount completed',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitsLoading extends StatelessWidget {
  const _HabitsLoading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: List.generate(
          10,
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

- [ ] **Step 2: Hot reload and test manually**

Run `flutter run` and navigate to Habits tab.

Expected:
- Date strip shows last 30 days, scrolled to today
- 10 habit tiles showing icons, labels, XP chips
- Tapping a tile toggles its checkbox with animation
- `+XP` badge floats up on check
- Day completion ring updates live

- [ ] **Step 3: Commit**

```bash
git add lib/features/habits/screens/habits_screen.dart
git commit -m "feat: implement HabitsScreen with XP toggle and date navigation"
```

---

## Task 19: DashboardState + DashboardNotifier

**Files:**
- Create: `lib/features/dashboard/providers/dashboard_provider.dart`
- Create: `lib/features/dashboard/providers/dashboard_provider.g.dart` (generated)

- [ ] **Step 1: Create `lib/features/dashboard/providers/dashboard_provider.dart`**

```dart
import 'package:isar/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/constants/quotes_constants.dart';
import '../../../core/services/isar_provider.dart';
import '../../../core/utils/app_date_utils.dart';
import '../../../shared/models/daily_score.dart';
import '../../../shared/models/habit_entry.dart';
import '../../../shared/models/user_profile.dart';

part 'dashboard_provider.g.dart';

class DashboardState {
  final UserProfile? profile;
  final DailyScore? todayScore;
  final List<HabitEntry> todayHabits;
  final String quote;

  const DashboardState({
    this.profile,
    this.todayScore,
    required this.todayHabits,
    required this.quote,
  });

  double get scorePercent => todayScore?.scorePercent ?? 0.0;
  int get completedCount => todayScore?.completedCount ?? 0;
  int get totalXp => profile?.totalXp ?? 0;
  int get currentLevel => profile?.currentLevel ?? 1;
  int get currentStreak => profile?.currentStreak ?? 0;
  int get longestStreak => profile?.longestStreak ?? 0;
}

@riverpod
class DashboardNotifier extends _$DashboardNotifier {
  @override
  Future<DashboardState> build() async {
    final isar = await ref.watch(isarDbProvider.future);
    final todayKey = AppDateUtils.todayKey();

    // Re-run whenever habits or profile change in Isar
    final habitSub = isar.habitEntrys.watchLazy().listen((_) => ref.invalidateSelf());
    final profileSub = isar.userProfiles.watchLazy().listen((_) => ref.invalidateSelf());
    ref.onDispose(() {
      habitSub.cancel();
      profileSub.cancel();
    });

    final profile = await isar.userProfiles.where().findFirst();
    final todayScore = await isar.dailyScores.filter().dateKeyEqualTo(todayKey).findFirst();
    final todayHabits = await isar.habitEntrys.filter().dateKeyEqualTo(todayKey).findAll();

    return DashboardState(
      profile: profile,
      todayScore: todayScore,
      todayHabits: todayHabits,
      quote: QuotesConstants.quoteForDay(DateTime.now()),
    );
  }
}
```

- [ ] **Step 2: Run build_runner**

```bash
dart run build_runner build --delete-conflicting-outputs
```

Expected: `lib/features/dashboard/providers/dashboard_provider.g.dart` created.

- [ ] **Step 3: Commit**

```bash
git add lib/features/dashboard/providers/
git commit -m "feat: add DashboardState and DashboardNotifier with Isar watcher"
```

---

## Task 20: Dashboard Widgets — ScoreRing, XpBar, StreakCard, QuoteCard, HabitSummaryCard

**Files:**
- Create: `lib/features/dashboard/widgets/score_ring.dart`
- Create: `lib/features/dashboard/widgets/xp_bar.dart`
- Create: `lib/features/dashboard/widgets/streak_card.dart`
- Create: `lib/features/dashboard/widgets/quote_card.dart`
- Create: `lib/features/dashboard/widgets/habit_summary_card.dart`

- [ ] **Step 1: Create `lib/features/dashboard/widgets/score_ring.dart`**

```dart
import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class ScoreRing extends StatelessWidget {
  final double percent; // 0.0 to 1.0
  final double size;

  const ScoreRing({super.key, required this.percent, this.size = 160});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: percent.clamp(0.0, 1.0)),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeInOutCubic,
          builder: (context, value, _) => CustomPaint(
            painter: _ScoreRingPainter(value),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${(value * 100).round()}%',
                    style: AppTextStyles.displayLarge,
                  ),
                  Text(
                    'Daily Score',
                    style: AppTextStyles.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScoreRingPainter extends CustomPainter {
  final double percent;

  const _ScoreRingPainter(this.percent);

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 14.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.surfaceAlt
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke,
    );

    if (percent > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * percent,
        false,
        Paint()
          ..color = AppColors.accent
          ..strokeWidth = strokeWidth
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );

      // Glow effect at arc tip
      final tipAngle = -math.pi / 2 + 2 * math.pi * percent;
      final tipX = center.dx + radius * math.cos(tipAngle);
      final tipY = center.dy + radius * math.sin(tipAngle);
      canvas.drawCircle(
        Offset(tipX, tipY),
        strokeWidth / 2,
        Paint()..color = AppColors.accentGlow.withOpacity(0.6)..style = PaintingStyle.fill,
      );
    }
  }

  @override
  bool shouldRepaint(_ScoreRingPainter old) => old.percent != percent;
}
```

- [ ] **Step 2: Create `lib/features/dashboard/widgets/xp_bar.dart`**

```dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/xp_engine.dart';
import '../../../shared/widgets/app_card.dart';

class XpBar extends StatelessWidget {
  final int totalXp;
  final int currentLevel;

  const XpBar({super.key, required this.totalXp, required this.currentLevel});

  @override
  Widget build(BuildContext context) {
    final nextXp = XpEngine.xpNeededForNextLevel(currentLevel);
    final prevXp = XpEngine.xpNeededForLevel(currentLevel);
    final progress = nextXp == null
        ? 1.0
        : ((totalXp - prevXp) / (nextXp - prevXp)).clamp(0.0, 1.0);

    return RepaintBoundary(
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _LevelBadge(level: currentLevel),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$totalXp XP',
                        style: AppTextStyles.titleMedium,
                      ),
                      Text(
                        XpEngine.levelName(currentLevel),
                        style: AppTextStyles.bodyMedium,
                      ),
                    ],
                  ),
                ),
                if (nextXp != null)
                  Text(
                    '$nextXp XP',
                    style: AppTextStyles.labelSmall,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeInOutCubic,
              builder: (context, val, _) => ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: val,
                  minHeight: 6,
                  backgroundColor: AppColors.surfaceAlt,
                  valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelBadge extends StatelessWidget {
  final int level;

  const _LevelBadge({required this.level});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'L$level',
        style: AppTextStyles.labelSmall.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
```

- [ ] **Step 3: Create `lib/features/dashboard/widgets/streak_card.dart`**

```dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_card.dart';

class StreakCard extends StatelessWidget {
  final int currentStreak;
  final int longestStreak;

  const StreakCard({
    super.key,
    required this.currentStreak,
    required this.longestStreak,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          const Icon(Icons.local_fire_department, color: Colors.orangeAccent, size: 36),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$currentStreak day streak',
                  style: AppTextStyles.titleLarge,
                ),
                Text(
                  'Best: $longestStreak days',
                  style: AppTextStyles.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 4: Create `lib/features/dashboard/widgets/quote_card.dart`**

```dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_card.dart';

class QuoteCard extends StatelessWidget {
  final String quote;

  const QuoteCard({super.key, required this.quote});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.format_quote_rounded, color: AppColors.accent, size: 22),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              quote,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 5: Create `lib/features/dashboard/widgets/habit_summary_card.dart`**

```dart
import 'package:flutter/material.dart';
import '../../../core/constants/habit_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/habit_entry.dart';
import '../../../shared/widgets/app_card.dart';

class HabitSummaryCard extends StatelessWidget {
  final List<HabitEntry> habits;

  const HabitSummaryCard({super.key, required this.habits});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Today's Habits", style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          ...HabitConstants.habits.map((def) {
            final entry = habits.where((e) => e.habitType == def.type).firstOrNull;
            final isDone = entry?.isDone ?? false;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(
                    def.icon,
                    size: 16,
                    color: isDone ? AppColors.accent : AppColors.textMuted,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      def.label,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: isDone ? AppColors.textPrimary : AppColors.textSecondary,
                      ),
                    ),
                  ),
                  if (isDone)
                    const Icon(Icons.check_circle, size: 14, color: AppColors.success),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
```

- [ ] **Step 6: Commit**

```bash
git add lib/features/dashboard/widgets/
git commit -m "feat: add all dashboard widgets (ScoreRing, XpBar, StreakCard, QuoteCard, HabitSummaryCard)"
```

---

## Task 21: DashboardScreen

**Files:**
- Modify: `lib/features/dashboard/screens/dashboard_screen.dart` (replace stub)

- [ ] **Step 1: Replace `lib/features/dashboard/screens/dashboard_screen.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/habit_summary_card.dart';
import '../widgets/quote_card.dart';
import '../widgets/score_ring.dart';
import '../widgets/streak_card.dart';
import '../widgets/xp_bar.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashAsync = ref.watch(dashboardNotifierProvider);

    return AppScaffold(
      body: dashAsync.when(
        loading: () => const _DashboardLoading(),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (state) => CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: AppColors.background,
              pinned: true,
              expandedHeight: 0,
              title: _GreetingTitle(name: state.profile?.name ?? 'there'),
              elevation: 0,
            ),
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.md),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Center(
                    child: ScoreRing(percent: state.scorePercent / 100),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  XpBar(totalXp: state.totalXp, currentLevel: state.currentLevel),
                  const SizedBox(height: AppSpacing.sm),
                  StreakCard(
                    currentStreak: state.currentStreak,
                    longestStreak: state.longestStreak,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  HabitSummaryCard(habits: state.todayHabits),
                  const SizedBox(height: AppSpacing.sm),
                  QuoteCard(quote: state.quote),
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

class _GreetingTitle extends StatelessWidget {
  final String name;

  const _GreetingTitle({required this.name});

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';

    return Text(
      '$greeting, $name',
      style: AppTextStyles.titleLarge.copyWith(color: AppColors.textPrimary),
    );
  }
}

class _DashboardLoading extends StatelessWidget {
  const _DashboardLoading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          const LoadingShimmer(height: 160, width: 160, borderRadius: 80),
          const SizedBox(height: AppSpacing.md),
          const LoadingShimmer(height: 80),
          const SizedBox(height: AppSpacing.sm),
          const LoadingShimmer(height: 72),
          const SizedBox(height: AppSpacing.sm),
          const LoadingShimmer(height: 220),
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: Hot reload and test manually**

Run `flutter run` and check Dashboard tab.

Expected:
- Time-aware greeting ("Good morning/afternoon/evening, Padmanava")
- Animated score ring starts at 0% and animates to current completion
- XP bar with level badge and progress fill
- Streak card (starts at 0)
- Habits summary showing all 10 habits
- Daily quote at bottom
- When you go to Habits tab and check a habit, Dashboard auto-refreshes via Isar watcher

- [ ] **Step 3: Commit**

```bash
git add lib/features/dashboard/screens/dashboard_screen.dart
git commit -m "feat: implement DashboardScreen with all widgets"
```

---

## Task 22: Widget Tests

**Files:**
- Create: `test/helpers/fake_notifiers.dart`
- Create: `test/widget/habit_tile_test.dart`
- Create: `test/widget/dashboard_screen_test.dart`

- [ ] **Step 1: Create `test/helpers/fake_notifiers.dart`**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:life_level_up/features/dashboard/providers/dashboard_provider.dart';
import 'package:life_level_up/features/habits/providers/habits_provider.dart';
import 'package:life_level_up/features/habits/providers/habits_state.dart';

class FakeDashboardNotifier extends _$DashboardNotifier {
  final DashboardState fakeState;

  FakeDashboardNotifier(this.fakeState);

  @override
  Future<DashboardState> build() async => fakeState;
}

class FakeHabitsNotifier extends _$HabitsNotifier {
  final HabitsState fakeState;

  FakeHabitsNotifier(this.fakeState);

  @override
  Future<HabitsState> build() async => fakeState;
}
```

- [ ] **Step 2: Create `test/widget/habit_tile_test.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_level_up/core/constants/habit_constants.dart';
import 'package:life_level_up/core/theme/app_theme.dart';
import 'package:life_level_up/features/habits/widgets/habit_tile.dart';
import 'package:life_level_up/shared/models/habit_entry.dart';

HabitEntry _makeEntry({bool isDone = false}) {
  return HabitEntry()
    ..dateKey = '2026-05-01'
    ..habitType = 'workout'
    ..isDone = isDone
    ..xpEarned = isDone ? 20 : 0;
}

void main() {
  final def = HabitConstants.habits.firstWhere((h) => h.type == 'workout');

  testWidgets('HabitTile shows label and XP', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: HabitTile(entry: _makeEntry(), definition: def),
        ),
      ),
    );

    expect(find.text('Workout'), findsOneWidget);
    expect(find.text('+20 XP'), findsOneWidget);
  });

  testWidgets('HabitTile calls onToggle when tapped', (tester) async {
    bool toggled = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: HabitTile(
            entry: _makeEntry(),
            definition: def,
            onToggle: () => toggled = true,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(GestureDetector).first);
    expect(toggled, isTrue);
  });

  testWidgets('HabitTile does not call onToggle when read-only (onToggle null)', (tester) async {
    bool toggled = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: HabitTile(
            entry: _makeEntry(),
            definition: def,
            // onToggle not passed = read-only
          ),
        ),
      ),
    );

    await tester.tap(find.byType(GestureDetector).first);
    expect(toggled, isFalse);
  });
}
```

- [ ] **Step 3: Run widget tests**

```bash
flutter test test/widget/habit_tile_test.dart
```

Expected: All 3 tests PASS.

- [ ] **Step 4: Run all tests**

```bash
flutter test
```

Expected: All unit + widget tests PASS.

- [ ] **Step 5: Commit**

```bash
git add test/
git commit -m "test: add HabitTile widget tests and fake notifier helpers"
```

---

## Task 23: Final Smoke Run — Full User Flow

- [ ] **Step 1: Run the app**

```bash
flutter run
```

- [ ] **Step 2: Verify Dashboard tab**
- Greeting shows time-aware message with name "Padmanava"
- Score ring shows 0% (first launch)
- XP bar shows 0 XP, Level 1, Beginner
- Streak shows 0 day streak
- All 10 habits shown as unchecked in summary card
- Daily quote visible

- [ ] **Step 3: Verify Habits tab**
- Date strip shows 30 days, scrolled to today
- All 10 habit tiles visible with icons, labels, XP chips
- Tapping a habit toggles it (haptic + animation + `+XP` float)
- Completion ring updates live
- Navigate to Dashboard — score ring and XP bar update automatically

- [ ] **Step 4: Verify XP accumulation**
- Check "Study 4h" (30 XP) and "Workout" (20 XP) = 50 XP
- Dashboard XP bar shows 50 XP, progress toward Level 2 (100 XP)
- Check enough habits to reach 100 XP — level-up overlay fires

- [ ] **Step 5: Verify app background/resume**
- Press home button, wait 5 seconds, reopen app
- App resumes on the same screen (no flash, no restart)
- All checked habits remain checked

- [ ] **Step 6: Verify stub tabs**
- Fitness, Meals, More tabs show "Coming Soon" cards
- No errors in console

- [ ] **Step 7: Final commit**

```bash
git add -A
git commit -m "feat: Phase 1 complete — Dashboard, Habits, XP engine, gamification"
```

---

## Self-Review Notes

**Spec coverage:**
- Dashboard screen with score ring, XP bar, streak, habit summary, quote — Task 21 ✓
- Habits screen with date strip, 10 tiles, toggle, XP animation — Task 18 ✓
- XP engine (xpForHabit, levelForXp, streakBonus) — Task 5 + 16 ✓
- Streak calculator — Task 6 + 16 ✓
- Isar persistence (UserProfile, HabitEntry, DailyScore) — Tasks 7–9 ✓
- GoRouter with tab keepAlive (StatefulShellRoute) — Task 11 ✓
- App lifecycle (WidgetsBindingObserver) — Task 13 ✓
- Level-up animation overlay — Task 15 ✓
- Performance: const widgets, RepaintBoundary, autoDispose, select() — across all widgets ✓
- Stub screens for Phase 2+ — Task 14 ✓
- Auth-ready GoRouter redirect slot — Task 11 ✓
- Dark theme, Inter font, electric blue accent — Task 2 ✓

**Type consistency verified:**
- `HabitsNotifier.toggleHabit(String habitType)` used in HabitsScreen ✓
- `HabitsNotifier.selectDate(String dateKey)` used in DateStrip callback ✓
- `DashboardState.scorePercent` (double) divided by 100 for `ScoreRing.percent` (0.0–1.0) ✓
- `XpEngine.xpNeededForLevel(int)` and `xpNeededForNextLevel(int)` used in XpBar ✓
- `levelUpEventProvider` (StateProvider<int?>) read in HabitsNotifier, watched in XpAnimationOverlay ✓
- `AppDateUtils.todayKey()` used consistently across HabitsState.isToday, StreakCalculator, DashboardNotifier ✓
