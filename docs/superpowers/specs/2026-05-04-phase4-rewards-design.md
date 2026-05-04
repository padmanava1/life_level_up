# LifeLevelUp Phase 4 — Rewards Design Spec
**Date:** 2026-05-04  
**Status:** Approved  
**Platform:** Flutter (Android-first, iOS-ready)  
**Owner:** Padmanava Karmakar

---

## 1. Purpose

Phase 4 adds a Rewards screen with two tabs:
- **Achievements** — 13 predefined badges auto-unlocked when conditions are met, computed read-only from existing Isar data.
- **Rewards** — user-created redeemable rewards with an XP cost. Redeeming marks the reward as claimed but does **not** deduct XP (XP only ever increases).

---

## 2. New Data Model (Isar Collection)

### RewardItem

```dart
id: int (Isar auto)
name: String
costXp: int
isRedeemed: bool
createdAtMs: int   // milliseconds since epoch — default sort order
```

No `@Index` needed — full list is always loaded (typically < 50 items).

Achievements have no Isar collection — they are computed at load time from existing collections.

---

## 3. Architecture — Feature-first (matches Phase 1–3c)

```
lib/
  features/
    rewards/
      screens/
        rewards_screen.dart      # RewardsScreen (ConsumerStatefulWidget, 2 tabs)
      providers/
        rewards_provider.dart    # RewardsState + RewardsNotifier (@riverpod)
        rewards_provider.g.dart  # generated
      widgets/
        achievement_tile.dart    # Achievement card — locked/unlocked state
        reward_item_tile.dart    # Reward row — name, cost badge, Redeem button, swipe delete
  shared/
    models/
      reward_item.dart           # Isar @collection
  core/
    services/
      isar_service.dart          # MODIFY — add RewardItemSchema
    router/
      route_constants.dart       # MODIFY — add rewards = '/more/rewards'
      app_router.dart            # MODIFY — add rewards sub-route under More branch
  features/
    more/
      screens/
        more_screen.dart         # MODIFY — promote Rewards tile (remove isComingSoon)
```

---

## 4. Navigation

New route added as a sub-route under the More branch:

```
/more/rewards  →  RewardsScreen
```

`RouteConstants.rewards = '/more/rewards'`

`MoreScreen` — "Rewards" tile changed from `isComingSoon: true` to `onTap: () => context.push(RouteConstants.rewards)`.

---

## 5. IsarService Update

`IsarService._open()` must add `RewardItemSchema`:

```dart
_isar = await Isar.open(
  [UserProfileSchema, HabitEntrySchema, DailyScoreSchema,
   WorkoutLogSchema, PlannerTaskSchema, MealEntrySchema,
   GroceryItemSchema, RewardItemSchema],  // ← add
  directory: dir.path,
);
```

---

## 6. Provider

### RewardsState

```dart
class RewardsState {
  final List<RewardItem> rewards;          // user-created, sorted by createdAtMs
  final List<Achievement> achievements;   // 13 items, computed at load
  final int totalXp;                       // from UserProfile — for Redeem eligibility
}
```

### Achievement (plain Dart class, not Isar)

```dart
class Achievement {
  final String id;          // unique key e.g. 'first_steps'
  final String emoji;
  final String name;
  final String description;
  final bool isUnlocked;
}
```

### RewardsNotifier

```dart
@riverpod
class RewardsNotifier extends _$RewardsNotifier {
  @override
  Future<RewardsState> build() async { ... }

  Future<void> addReward(String name, int costXp) async { ... }
  Future<void> deleteReward(Id id) async { ... }
  Future<void> redeemReward(Id id) async { ... }
}
```

- `build()` uses `watchLazy()` on `isar.rewardItems` → `ref.invalidateSelf()` for reactive updates.
- Queries `isar.userProfiles`, `isar.habitEntrys`, `isar.workoutLogs`, `isar.mealEntrys` to compute achievement unlock states.
- `autoDispose`.

---

## 7. Achievements — Full List

All 13 achievements are defined as constants in the provider file. Unlock conditions use existing Isar data.

| id | Emoji | Name | Unlock Condition |
|----|-------|------|-----------------|
| `first_steps` | 🌟 | First Steps | Any `HabitEntry` with `isDone == true` |
| `century_club` | 💯 | Century Club | `profile.totalXp >= 100` |
| `high_achiever` | 🏆 | High Achiever | `profile.totalXp >= 500` |
| `rising_star` | ⭐ | Rising Star | `profile.currentLevel >= 2` |
| `focused` | 🎯 | Focused | `profile.currentLevel >= 3` |
| `champion` | 🥇 | Champion | `profile.currentLevel >= 4` |
| `elite` | 👑 | Elite | `profile.currentLevel >= 5` |
| `on_a_roll` | 🔥 | On a Roll | `profile.longestStreak >= 3` |
| `streak_week` | 📅 | Streak Week | `profile.longestStreak >= 7` |
| `monthly_warrior` | ⚡ | Monthly Warrior | `profile.longestStreak >= 30` |
| `iron_will` | 💪 | Iron Will | Any `dateKey` has all 10 habits `isDone == true` |
| `gym_rat` | 🏋️ | Gym Rat | Any `WorkoutLog` exists |
| `meal_prep_pro` | 🍳 | Meal Prep Pro | Any `MealEntry` exists |

**Iron Will** computation: group `HabitEntry` records by `dateKey`, find any date with ≥ 10 `isDone == true` entries.

---

## 8. Screen Design

### 8.1 RewardsScreen

- `ConsumerStatefulWidget` with `SingleTickerProviderStateMixin`
- `TabController(length: 2)`
- `AppBar` title "Rewards" + `TabBar` (Achievements | Rewards)
- `TabBarView` body

---

### 8.2 Achievements Tab

- `GridView.builder` — 2-column grid, `crossAxisSpacing` and `mainAxisSpacing` = `AppSpacing.sm`
- Each cell = `AchievementTile`

**AchievementTile:**
- Background: `AppColors.surface` (unlocked) or `AppColors.surfaceAlt` (locked)
- Large emoji centered at top
- Name: `AppTextStyles.labelSmall` bold
- Description: `AppTextStyles.labelSmall` in `AppColors.textMuted`
- Locked overlay: semi-transparent dark overlay + 🔒 icon centered

---

### 8.3 Rewards Tab

**Body:**
- `ListView.builder` of `RewardItemTile`s
- Empty state (no rewards): centered text "No rewards yet. Add one below."

**RewardItemTile:**
- Leading: green ✅ if `isRedeemed`, else `AppColors.accent` star icon
- Title: reward name (`AppTextStyles.bodyLarge`)
- Subtitle: XP cost badge — `Container` with `AppColors.surfaceAlt` background, text `${costXp} XP`
- Trailing: "Redeem" `TextButton`
  - Enabled when `!isRedeemed && totalXp >= costXp`
  - Disabled (greyed) when `isRedeemed` or `totalXp < costXp`
  - Tapping calls `redeemReward(item.id)`
- Swipe left → delete (no undo snackbar needed)

**Inline add bar (pinned at bottom):**
- Same `AppColors.surface` container pattern as GroceryScreen
- Two fields side by side: `TextField` ("Reward name…") + compact `TextField` ("XP cost", numeric keyboard, width 80)
- ✓ `IconButton` — saves item, clears fields, keeps focus
- Validation: name must not be empty, costXp must be > 0 (integer). The ✓ button is simply disabled when either field is invalid — no error message shown.

---

## 9. Performance

Same rules as Phase 1–3c:
- `const` constructors everywhere
- `GridView.builder` / `ListView.builder`
- All Isar writes in `writeTxn()`
- Provider `autoDispose`
- `watchLazy()` → `ref.invalidateSelf()` for reactive updates

---

## 10. Out of Scope (Phase 4)

- No tests (user preference)
- No XP deduction on redemption
- No per-achievement notification / celebration animation
- No achievement categories / filtering
- No custom user-created achievements
- No reward categories
