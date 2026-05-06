# Notification Fix + Grocery Weekly/Monthly + Health Tab Design

**Date:** 2026-05-06  
**Scope:** Three independent improvements to the existing Flutter app

---

## 1. Notification Toggle State Fix

### Problem
Both `NotificationSettingsNotifier` and `RoutineNotifNotifier` call `ref.invalidateSelf()` after toggling a setting. This triggers a full async rebuild (provider goes through `AsyncLoading → AsyncData`), so the switch doesn't reflect the new state immediately — users see no change until they navigate away and back.

### Fix
Replace `ref.invalidateSelf()` with an optimistic `state = AsyncData(...)` update. The in-memory list is rebuilt immediately with the toggled value, then SharedPreferences is written and the notification is scheduled/cancelled in the background. No navigation or reload needed.

**Files changed:**
- `lib/features/more/providers/notification_settings_provider.dart` — `toggleHabit()` and `setTime()`
- `lib/features/more/providers/routine_notification_provider.dart` — `toggle()` and `setTime()`

**Pattern:**
```dart
// Before persisting, update state immediately
state = AsyncData(settings.map((s) {
  if (s.habitType != habitType) return s;
  return NotificationSetting(habitType: s.habitType, enabled: newEnabled, time: s.time);
}).toList());
// Then persist + schedule
await _prefs.setBool(...);
await NotificationService...
```

No UI changes required.

---

## 2. Grocery Screen — Weekly / Monthly Tabs

### Current State
Flat custom list with add/toggle/delete. No pre-populated items, no weekly/monthly separation.

### New Structure
The `GroceryScreen` gains a `TabBar` with two tabs: **Weekly** and **Monthly**.

### Data Model
Add a `listType` field (`'weekly'` or `'monthly'`) to the `GroceryItem` Isar model. Existing items without `listType` default to `'weekly'`.

Add a `seeded` flag in SharedPreferences (`grocery_seeded_weekly`, `grocery_seeded_monthly`) to ensure pre-populated items are only inserted on first launch per list type.

### Pre-populated Items

**Weekly list** (seeded once on first launch):

| Category | Item | Qty | Icon key |
|----------|------|-----|----------|
| Protein | Eggs | 30 | `egg` |
| Protein | Chicken | 1.5 kg | `chicken` |
| Protein | Fish | 1 kg | `fish` |
| Protein | Paneer | 500g | `paneer` |
| Protein | Curd | 2 kg | `curd` |
| Protein | Milk | 7 litres | `milk` |
| Staples | Rice | — | `rice` |
| Staples | Atta | — | `grain` |
| Staples | Oats | — | `oats` |
| Staples | Dal | — | `dal` |
| Vegetables | Onion | — | `veg` |
| Vegetables | Tomato | — | `veg` |
| Vegetables | Spinach | — | `veg` |
| Vegetables | Cucumber | — | `veg` |
| Vegetables | Carrot | — | `veg` |
| Fruits | Banana | — | `fruit` |
| Fruits | Apple | — | `fruit` |
| Fruits | Watermelon | — | `fruit` |
| Nuts/Seeds | Almonds | — | `nut` |
| Nuts/Seeds | Flaxseed | — | `seed` |

**Monthly list** (seeded once on first launch):

| Category | Item | Qty | Icon key |
|----------|------|-----|----------|
| Protein | Eggs | 120 | `egg` |
| Protein | Chicken | 7 kg | `chicken` |
| Protein | Fish | 4 kg | `fish` |
| Protein | Paneer | 2–4 kg | `paneer` |
| Protein | Milk | 28 L | `milk` |
| Protein | Curd | 8 kg | `curd` |
| Staples | Rice | 5 kg | `rice` |
| Staples | Atta | 5 kg | `grain` |
| Staples | Oats | 2 kg | `oats` |
| Staples | Dal | 4 kg | `dal` |
| Nuts/Seeds | Almonds | 500g | `nut` |
| Nuts/Seeds | Flaxseed | 500g | `seed` |
| Nuts/Seeds | Peanuts | 1 kg | `nut` |

### Item Tile UI
Each item tile shows:
- Category icon (left, color-coded by category: orange=protein, green=veg, red=fruit, amber=staples, brown=nuts)
- Item name (bold) + quantity (muted, same line)
- Checkbox (right)
- Checked items: strikethrough text, opacity 0.5, sorted to bottom
- Long-press to delete

### Screen Actions
- AppBar: Tab indicator, "Clear checked" text button (shown when any item is checked)
- Bottom bar: `TextField` + submit button to add custom item to active tab
- Items persist per tab independently (no auto-reset; user clears manually)

### Provider Changes
`GroceryNotifier.build()` accepts a `listType` parameter (via `family`) and loads only items for that list. Seeding logic runs once per list type on first build.

Adding `listType` to `GroceryItem` requires re-running `flutter pub run build_runner build` to regenerate `grocery_item.g.dart`.

---

## 3. Meals Screen — New "Health" Tab

### Current State
Meals screen is a `ConsumerWidget` with a single `CustomScrollView` — no tabs. It contains macro summary, water tracker, weekly meal plan card, and meal sections (Breakfast/Lunch/Dinner/Snacks). The FAB (add meal) lives on `MealsScreen`.

### Conversion
`MealsScreen` converts to `ConsumerStatefulWidget` with `SingleTickerProviderStateMixin`. A `TabController(length: 2)` is created. The `SliverAppBar` gains a `bottom: TabBar(...)`.

**Tab 1 — Meals:** All existing content unchanged (`_MealsBody`).  
**Tab 2 — Health:** New scrollable list of goal cards (`_HealthTab`).

The FAB is shown only when `_tabController.index == 0` (Meals tab). Use `_tabController.addListener(setState)` to toggle FAB visibility.

### Content
Scrollable list of **5 goal cards**, each expandable.

#### Card Structure (collapsed)
```
[ Large icon ]  Goal Title
                1-line tip
[ Food chip ] [ Food chip ] [ Food chip ] ...
```

#### Card Structure (expanded)
Adds a full detail section below the chips with the complete advice from the doc.

#### Goal Cards

**1. Bone Density** — icon: `🦴` (`Icons.accessibility_new_rounded`, bone-white)
- Tip: "Strength train + daily dairy + sunlight"
- Foods: Milk · Curd · Eggs · Almonds · Sesame seeds
- Detail: Milk/curd daily, 2 eggs, nuts, seeds, sunlight 15 min, strength training 3×/week

**2. Hair Health** — icon: `Icons.spa_rounded` (teal)
- Tip: "Protein + iron + stress control"
- Foods: Eggs · Nuts · Seeds · Flaxseed · Curd · Paneer
- Detail: Hair is protein. Hit 95–105g protein/day. Flaxseed + sesame seeds daily. Manage stress. Get labs if shedding is heavy.

**3. Sleep Quality** — icon: `Icons.bedtime_rounded` (indigo)
- Tip: "No phone 20 min before bed, eat light"
- Foods: Milk · Banana · Curd · Chamomile tea
- Detail: Consistent sleep time. Light dinner. No heavy carbs after 9 PM. 7–8 hrs target.

**4. Fat Loss** — icon: `Icons.local_fire_department_rounded` (orange)
- Tip: "Small calorie deficit + protein first at every meal"
- Foods: Chicken · Fish · Dal · Oats · Salad · Eggs
- Detail: Target 1800–2000 kcal. Protein 95–105g/day. Walk 8–10k steps. Light dinner.

**5. Posture** — icon: `Icons.self_improvement_rounded` (purple)
- Tip: "Stand every 45 min, core 3×/week"
- Exercises: Glute Bridge · Dead Bug · Plank · Hip Flexor Stretch · Cobra Stretch
- Detail: Desk setup: screen at eye level, feet flat, hips back. 2-min stretch every 45 min at desk.

Note: Posture card shows exercise chips instead of food chips (same chip style, different icon set).

#### Food / Exercise Chips
Each chip: small icon (category-coloured circle with emoji/icon) + label. Horizontal scroll row if chips overflow.

#### Card Styling
- Background: `AppColors.surface` with subtle left border in goal's accent colour
- Expand/collapse with animated `AnimatedCrossFade` or `ExpansionTile`
- Cards separated by `SizedBox(height: AppSpacing.sm)`

### Files Changed
- `lib/features/meals/screens/meals_screen.dart` — add Health tab + `TabController` length bump
- `lib/features/meals/widgets/health_goal_card.dart` — new widget
- `lib/core/constants/health_constants.dart` — new constants file with all goal data

---

## Summary of Files

| File | Change |
|------|--------|
| `more/providers/notification_settings_provider.dart` | Optimistic state update in `toggleHabit` / `setTime` |
| `more/providers/routine_notification_provider.dart` | Optimistic state update in `toggle` / `setTime` |
| `shared/models/grocery_item.dart` | Add `listType` field, re-run build_runner |
| `grocery/providers/grocery_provider.dart` | Add family param, seeding logic |
| `grocery/screens/grocery_screen.dart` | Add TabBar (Weekly/Monthly), category icons |
| `grocery/widgets/grocery_item_tile.dart` | Add category icon + quantity display |
| `meals/screens/meals_screen.dart` | Add Health tab, bump TabController |
| `meals/widgets/health_goal_card.dart` | New expandable goal card widget |
| `core/constants/health_constants.dart` | New — goal definitions, food chips, exercise chips |
