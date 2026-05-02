# LifeLevelUp — Design Spec
**Date:** 2026-05-01  
**Status:** Approved  
**Platform:** Flutter (Android-first, iOS-ready)  
**Owner:** Padmanava Karmakar

---

## 1. Purpose

A personal life-upgrade Flutter app for a busy software engineer who cooks, studies AI/ML 4 hours daily, and wants belly fat loss, posture improvement, better sleep, and career growth. The app gamifies daily habits with XP, levels, and streaks to build consistency.

---

## 2. Tech Stack

| Layer | Choice | Reason |
|---|---|---|
| Framework | Flutter (latest stable, null-safe) | Cross-platform, single codebase |
| Language | Dart | Flutter native |
| State Management | Riverpod (riverpod_annotation + code gen) | Surgical rebuilds, autoDispose, no boilerplate |
| Local Database | Isar | Fastest Flutter embedded DB, Isolate-safe, indexed queries |
| Navigation | GoRouter | Deep links, background resume, no stack restart |
| Notifications | flutter_local_notifications | Foreground + background, Android + iOS |
| Charts | fl_chart | Phase 3+ stats graphs |
| Animations | flutter_animate + lottie | Micro-animations, confetti/badge events |
| Typography | google_fonts | Premium feel, consistent cross-device |
| Light prefs | shared_preferences | Onboarding flag, theme toggle |

---

## 3. Architecture — Feature-first (Approach A)

```
lib/
  core/
    theme/          # AppTheme, AppColors, AppTextStyles, AppSpacing
    router/         # AppRouter (GoRouter), RouteConstants
    services/       # IsarService (singleton), NotificationService (singleton)
    extensions/     # BuildContext extensions: screenWidth, isSmallPhone, etc.
    constants/      # XpConstants, HabitConstants, MealData, WorkoutData, Quotes
    utils/          # DateUtils, Formatters
  features/
    dashboard/
      screens/      # DashboardScreen
      providers/    # dashboardProvider (AsyncNotifier)
      widgets/      # ScoreRing, XpBar, StreakCard, HabitSummaryCard, QuoteCard
    habits/
      screens/      # HabitsScreen
      providers/    # habitsProvider (AsyncNotifier)
      widgets/      # HabitTile, DateStrip, DayCompletionRing
    fitness/        # Phase 2 (stub screen in Phase 1)
    meals/          # Phase 3 (stub screen in Phase 1)
    study/          # Phase 3 (stub screen in Phase 1)
    grocery/        # Phase 4 (stub screen in Phase 1)
    stats/          # Phase 4 (stub screen in Phase 1)
    planner/        # Phase 2 (stub screen in Phase 1)
    rewards/        # Phase 2 (stub screen in Phase 1)
  shared/
    models/         # All Isar @Collection classes
    widgets/        # AppBottomNav, AppCard, AppButton, AppScaffold, LoadingShimmer, ComingSoonCard
  main.dart
```

---

## 4. Performance Guarantees

### Rendering
- `const` constructor on every stateless widget — Flutter skips diff entirely
- `RepaintBoundary` wraps: ScoreRing, XpBar, Lottie animations, fl_chart widgets
- `ListView.builder` / `SliverList` for all scrollable lists — never `Column` inside `SingleChildScrollView` with list children
- No `AutoSizeText` unless text genuinely overflows on small devices

### State — surgical rebuilds
- `ref.watch(provider.select(...))` on every Consumer — widget rebuilds only when its specific slice changes
- All providers `autoDispose` — memory freed when screen is popped
- Bottom-nav root screens use `keepAlive` modifier — stay alive while switching tabs
- Zero `setState` — 100% Riverpod

### Database
- `IsarService` opened once in `main()`, provided as singleton via `Riverpod`
- All writes: `isar.writeTxn()` (async) — never blocks UI thread
- Heavy aggregations (weekly stats, chart data): `compute()` in separate Isolate
- Isar indexes: `date` on HabitEntry and DailyScore, `habitType` on HabitEntry

### App Lifecycle
- `GoRouter` with global `navigatorKey` — OS resume lands on exact screen
- `WidgetsBindingObserver` in `AppShell`: saves in-progress XP + study timer to Isar on `AppLifecycleState.paused`
- `flutter_local_notifications` initialized before `runApp` — works in background
- All `AnimationController`s disposed in `dispose()` — zero leaks

### Responsive / Pixel-perfect
- All spacing and font sizes via `AppSpacing` and `AppTextStyles` tokens — never hardcoded
- `LayoutBuilder` + `context.screenWidth` extension for breakpoints
- Tested against: small phone (360dp), standard (390dp), large (430dp+)

---

## 5. Data Models (Isar Collections — Phase 1)

### UserProfile
```dart
id: int (Isar auto)
name: String
totalXp: int
currentLevel: int          // 1–5 (Elite)
currentStreak: int         // consecutive days with ≥1 habit done
longestStreak: int
lastActiveDate: DateTime
```

### HabitEntry
```dart
id: int (Isar auto)
date: DateTime             // @Index
habitType: String          // @Index — e.g. 'wake', 'workout', 'water'
isDone: bool
xpEarned: int
completedAt: DateTime?
```

### DailyScore
```dart
id: int (Isar auto)
date: DateTime             // @Index, unique per day
completedCount: int
totalCount: int            // always 10
scorePercent: double       // completedCount / 10 * 100
totalXpEarned: int
```

---

## 6. XP & Gamification System

### XP per habit
| Habit | XP |
|---|---|
| Wake on time | 10 |
| Workout | 20 |
| Walk 8k steps | 15 |
| Protein goal | 15 |
| Water 3L | 10 |
| Study 4h | 30 |
| Sleep on time | 15 |
| No junk food | 10 |
| Cooking done | 10 |
| Kitchen cleanup | 10 |
| **Max daily** | **145** |

### Level thresholds
| Level | XP Required |
|---|---|
| Level 1 | 0 – 99 |
| Level 2 | 100 |
| Level 3 | 250 |
| Level 4 | 500 |
| Elite | 1000+ |

### Streak bonuses
- 7-day streak: +50 XP — awarded each time a fresh 7-consecutive-day streak is achieved (resets if streak breaks, can trigger multiple times over app lifetime)
- 30-day streak: +200 XP — same rule, awarded each time 30 consecutive days are hit

### Level-up event
- Lottie confetti plays fullscreen on level-up
- SnackBar message: "Level [X] unlocked!"
- Persisted to `UserProfile.currentLevel` in Isar immediately

---

## 7. UI Design Language

### Colors
```dart
background:     #0A0A0F   (deep black)
surface:        #13131A   (card background)
surfaceAlt:     #1C1C26   (elevated card)
accent:         #007AFF   (electric blue — primary actions, rings, highlights)
accentGlow:     #007AFF33 (blue glow for rings/borders)
textPrimary:    #FFFFFF
textSecondary:  #8E8E9A
textMuted:      #44444F
success:        #34C759
warning:        #FF9500
error:          #FF3B30
```

### Typography (Google Fonts — Inter)
```dart
displayLarge:  Inter 28sp, w700
titleLarge:    Inter 20sp, w600
titleMedium:   Inter 16sp, w600
bodyLarge:     Inter 15sp, w400
bodyMedium:    Inter 13sp, w400
labelSmall:    Inter 11sp, w500, letterSpacing 0.5
```

### Spacing tokens
```dart
xs:  4.0
sm:  8.0
md:  16.0
lg:  24.0
xl:  32.0
xxl: 48.0
```

### Card style
- Background: `surfaceAlt`
- Border: 1px `accentGlow` (subtle blue border)
- Border radius: 16dp
- Shadow: none (flat dark design)

### Bottom navigation
- 5 tabs: Dashboard · Habits · Fitness · Meals · More
- Active tab: electric blue icon + label
- Inactive: `textMuted`
- Background: `surface` with top border `surfaceAlt`

---

## 8. Phase 1 Screens

### Dashboard Screen
- Greeting text (time-aware: morning/afternoon/evening)
- Score ring (animated arc showing daily completion %)
- XP bar (current XP, level badge, progress to next level)
- Streak counter card
- Habits summary list (today's habits, done/pending indicator)
- Daily motivational quote (rotates from local list of 30)

### Habits Screen
- Date strip (horizontal scroll, today highlighted, past days tappable)
- 10 habit tiles (icon + label + XP chip + checkbox)
- Tap checkbox → XP animation (number flies up) + haptic feedback
- Day completion ring in header (live-updates as habits are checked)
- Past days are read-only (checked state visible, no editing)

### Stub Screens (Phase 2+)
- Fitness, Meals, Study, Grocery, Stats, Planner: each renders `ComingSoonCard` with module name and icon — navigation works end-to-end

---

## 9. Navigation (GoRouter)

```
/                 → DashboardScreen
/habits           → HabitsScreen
/fitness          → FitnessScreen (stub)
/meals            → MealsScreen (stub)
/more             → MoreScreen (stub — links to Grocery, Stats, Planner, Rewards)
```

- Shell route wraps all tabs with `AppBottomNav` (persistent)
- `GoRouter` `navigatorKey` at app root — background resume works correctly
- Auth guard slot pre-wired as `redirect` in GoRouter config (returns null now, accepts auth check function later)

---

## 10. Phase Roadmap

| Phase | Modules | Goal |
|---|---|---|
| **Phase 1** | Dashboard, Habits, XP/Gamification, App Shell | Fully working, addictive core |
| **Phase 2** | Fitness, Daily Planner, Notifications | Daily scheduling + workout tracking |
| **Phase 3** | Meals & Nutrition, Study Tracker | Health + career growth tracking |
| **Phase 4** | Grocery, Stats/Analytics, full Rewards | Complete app, charts, achievements |

---

## 11. Scalability — Auth-ready

- `GoRouter` redirect callback is pre-wired. Adding auth = implement `AuthService`, return `/login` from redirect when unauthenticated. Zero structural refactoring.
- `IsarService` and all providers are singleton/scoped via Riverpod. Auth user ID can be added to `UserProfile` and used as a query filter instantly.
- Feature folders are independent — auth UI drops in as `features/auth/` with no changes to other features.

---

## 12. Out of Scope (This Phase)

- Authentication (designed for, not implemented)
- AI coach chatbot
- Wearable / Google Fit sync
- Cloud backup
- Community leaderboard
- Voice reminders
- PDF export
