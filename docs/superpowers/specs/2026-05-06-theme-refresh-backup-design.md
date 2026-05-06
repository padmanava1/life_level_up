# Theme Refresh + Backup & Restore Design

**Date:** 2026-05-06
**Scope:** Two independent improvements — full multi-chromatic theme refresh + manual JSON backup/restore feature

---

## Part 1: Multi-chromatic Theme Refresh

### Goal
Replace the monotonous purple-on-black palette with a vibrant dark theme where each feature has its own accent color — making the app feel alive and varied ("rays of hope").

### New Base Palette

| Token | Old | New | Notes |
|---|---|---|---|
| `background` | `#0A0A0F` | `#0A0C14` | Subtle midnight blue lift |
| `surface` | `#13131A` | `#13151F` | Slightly cooler |
| `surfaceAlt` | `#1C1C26` | `#1C1E2A` | Consistent shift |
| `accent` | `#7C3AED` | `#FF6B00` | Neutral fallback for shared widgets |
| `accentGlow` | `0x337C3AED` | **removed** | Use `.withOpacity(0.2)` inline per feature |
| `textPrimary` | `#FFFFFF` | `#FFFFFF` | Unchanged |
| `textSecondary` | `#8E8E9A` | `#8E8EA8` | Slightly cooler |
| `textMuted` | `#44444F` | `#44445A` | Slightly cooler |
| `success` | `#34C759` | `#00D4A0` | Aligned with Habits green |
| `warning` | `#FF9500` | `#FF9500` | Unchanged |
| `error` | `#FF3B30` | `#FF4D6D` | Aligned with Fitness coral |

### Feature Colors (new tokens)

| Token | Color | Screen |
|---|---|---|
| `AppColors.dashboard` | `#FF6B00` | Dashboard, XP bar, score ring, streak |
| `AppColors.habits` | `#00D4A0` | Habits screen, habit checkboxes |
| `AppColors.fitness` | `#FF4D6D` | Fitness screen, workout cards |
| `AppColors.meals` | `#FFD700` | Meals screen, water tracker, health tab |
| `AppColors.planner` | `#4DA6FF` | More screen, Planner, Stats, Notifications, Grocery |
| `AppColors.rewards` | `#B76CFD` | Rewards screen |

### Bottom Navigation Bar

`AppBottomNav` receives a `selectedColor` parameter derived from `currentIndex`:

```
0 → AppColors.dashboard  (orange)
1 → AppColors.habits     (teal-green)
2 → AppColors.fitness    (coral-pink)
3 → AppColors.meals      (amber-gold)
4 → AppColors.planner    (sky blue)
```

Selected icon + label render in `selectedColor`. Unselected stays `AppColors.textMuted`.

`AppShell` computes and passes `selectedColor` to `AppBottomNav`.

### Per-Screen Accent Replacement

Every `AppColors.accent` reference is replaced with the screen's feature color:

| Feature dir | Replace `AppColors.accent` with |
|---|---|
| `features/dashboard/` | `AppColors.dashboard` |
| `features/habits/` | `AppColors.habits` |
| `features/fitness/` | `AppColors.fitness` |
| `features/meals/` | `AppColors.meals` |
| `features/planner/` | `AppColors.planner` |
| `features/rewards/` | `AppColors.rewards` |
| `features/more/` | `AppColors.planner` |
| `features/grocery/` | `AppColors.meals` |
| `features/stats/` | `AppColors.planner` |
| `shared/widgets/` | Keep `AppColors.accent` (now `#FF6B00`) — shared widgets not feature-specific |

### ThemeData Updates

- `colorScheme.primary` → `#FF6B00` (dashboard orange as system default)
- `bottomNavigationBarTheme.selectedItemColor` → removed (handled per-widget in `AppBottomNav`)
- `switchTheme` → `thumbColor` and `trackColor` use `MaterialStateProperty` resolving to feature color (handled per-screen via `Switch(activeColor: featureColor)`)

### Files Changed

| File | Change |
|---|---|
| `lib/core/theme/app_colors.dart` | New palette + 6 feature color tokens, remove `accent`/`accentGlow` |
| `lib/core/theme/app_theme.dart` | Update `colorScheme`, remove `bottomNavigationBarTheme.selectedItemColor` |
| `lib/shared/widgets/app_bottom_nav.dart` | Add `selectedColor` param, pass to `BottomNavigationBar.selectedItemColor` |
| `lib/shared/widgets/app_shell.dart` | Compute `selectedColor` from index, pass to `AppBottomNav` |
| All feature screens/widgets | Replace `AppColors.accent` with feature color (see table above) |

---

## Part 2: Backup & Restore

### Goal
Allow user to manually export all app data to a JSON file (shared via OS share sheet) and restore it later — reliable data persistence that survives uninstall, independent of Auto Backup timing.

### New Packages

| Package | Use |
|---|---|
| `share_plus` | Export: share JSON file via OS share sheet (no storage permission needed) |
| `file_picker` | Import: user picks the `.json` backup file |

### BackupService

`lib/core/services/backup_service.dart` — singleton, no Riverpod dependency.

**Export:**
1. Read all 8 Isar collections: `UserProfile`, `HabitEntry`, `DailyScore`, `WorkoutLog`, `PlannerTask`, `MealEntry`, `GroceryItem`, `RewardItem`
2. Read all relevant SharedPreferences keys (notif settings, routine settings, nutrition targets, grocery seeding flags)
3. Serialize to JSON: `{ version: 1, exportedAt: ISO8601, isar: {...}, prefs: {...} }`
4. Write to `getTemporaryDirectory()/lifelevelup_backup_YYYY-MM-DD.json`
5. Share via `SharePlus.instance.shareXFiles([XFile(path)])`
6. Save `backup_last_exported` timestamp to SharedPreferences

**Import:**
1. `FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json'])`
2. Parse JSON, validate `version == 1`
3. Show `AlertDialog` confirmation: "Replace all current data with backup?"
4. On confirm: wipe all Isar collections, insert backup records, restore SharedPreferences keys
5. Show success SnackBar: "Data restored. Restart the app for changes to take full effect."

### JSON Structure

```json
{
  "version": 1,
  "exportedAt": "2026-05-06T10:30:00.000",
  "isar": {
    "userProfiles": [{ "id": 1, "name": "...", "totalXp": 0, ... }],
    "habitEntries": [...],
    "dailyScores": [...],
    "workoutLogs": [...],
    "plannerTasks": [...],
    "mealEntries": [...],
    "groceryItems": [...],
    "rewardItems": [...]
  },
  "prefs": {
    "notif_enabled_wake": false,
    "notif_time_wake": "06:30",
    "routine_enabled_wake": false,
    "routine_time_wake": "06:30",
    "grocery_seeded_weekly": true,
    "grocery_seeded_monthly": true,
    "nutrition_protein_g": 100.0,
    "nutrition_calories": 2000.0,
    "nutrition_water_glasses": 12
  }
}
```

### BackupScreen UI

`lib/features/more/screens/backup_screen.dart`

Two sections stacked vertically:

**Export section:**
```
📦  Export Backup
    Save all your data — habits, meals, XP, streaks,
    grocery lists, workout logs — to a file.

    Last exported: Never / "6 May 2026, 10:30 AM"

    [ Export Backup ]   (teal-green button)
```

**Import section:**
```
📥  Restore From Backup

    ⚠️  Warning: This will permanently replace ALL current
        data with the contents of the backup file.
        This action cannot be undone.

    How to restore:
    1. Tap "Choose Backup File" below
    2. Navigate to your saved .json file
    3. Confirm the restore prompt

    [ Choose Backup File ]   (outlined button)
```

Divider between sections. Both sections live in a `SingleChildScrollView` with `AppSpacing.md` padding.

### More Screen

Add tile above "Notification Settings":
```dart
_MoreTile(
  icon: Icons.cloud_download_outlined,
  label: 'Backup & Restore',
  onTap: () => context.push(RouteConstants.backup),
),
```

Add `RouteConstants.backup` and register route in router.

### Files Changed

| File | Change |
|---|---|
| `pubspec.yaml` | Add `share_plus`, `file_picker` |
| `lib/core/services/backup_service.dart` | New singleton |
| `lib/features/more/screens/backup_screen.dart` | New screen |
| `lib/core/router/route_constants.dart` | Add `backup` constant |
| `lib/core/router/app_router.dart` | Register `/backup` route |
| `lib/features/more/screens/more_screen.dart` | Add Backup & Restore tile |

---

## Implementation Order

1. Theme refresh (base palette → feature colors → bottom nav → per-screen replacements)
2. Backup & Restore (packages → service → screen → routing)
