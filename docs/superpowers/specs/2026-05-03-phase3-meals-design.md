# LifeLevelUp Phase 3a — Meals & Nutrition Design Spec
**Date:** 2026-05-03  
**Status:** Approved  
**Platform:** Flutter (Android-first, iOS-ready)  
**Owner:** Padmanava Karmakar

---

## 1. Purpose

Phase 3a adds a Meals & Nutrition module that lets users log daily meals with optional macros, track water intake, and automatically check four existing habits:

- **Protein goal** — auto-checked when daily protein ≥ 120g
- **Water 3L** — auto-checked when daily water ≥ 3000ml (12 × 250ml glasses)
- **No junk food** — auto-unchecked when any junk-food meal is logged
- **Cooking done** — auto-checked when any homemade meal is logged

---

## 2. New Data Model (Isar Collection)

### MealEntry

```dart
id: int (Isar auto)
dateKey: String          // @Index — 'YYYY-MM-DD'
mealType: String         // 'breakfast' | 'lunch' | 'dinner' | 'snack'
name: String
proteinG: int            // 0 if not tracked
carbsG: int              // 0 if not tracked
fatG: int                // 0 if not tracked
calories: int            // 0 if not tracked
isHomemade: bool
isJunk: bool
createdAtMs: int         // milliseconds since epoch
```

### Water tracking

Stored in SharedPreferences — no new Isar collection.

- Key pattern: `water_glasses_{dateKey}` → `int` (count of 250ml glasses, default 0)

---

## 3. Architecture — Feature-first (matches Phase 1 & 2)

```
lib/
  features/
    meals/
      screens/
        meals_screen.dart              # MealsScreen (ConsumerWidget) — replaces stub
      providers/
        meals_provider.dart            # MealsState + MealsNotifier (@riverpod)
        meals_provider.g.dart          # generated
      widgets/
        meal_entry_tile.dart           # Single meal row + swipe-to-delete
        add_meal_sheet.dart            # Bottom sheet form
        macro_summary_bar.dart         # Protein/Carbs/Fat/Calories row
        water_tracker_row.dart         # Glass count row with + / − buttons
  shared/
    models/
      meal_entry.dart                  # Isar @collection
  core/
    services/
      isar_service.dart                # MODIFY — add MealEntrySchema
```

---

## 4. Screen Design

### 4.1 MealsScreen

**Header**
- Title: "Meals & Nutrition"
- Subtitle: "X meals today"

**MacroSummaryBar**
- Four chips in a row: `🥩 Xg protein` / `🍞 Xg carbs` / `🧈 Xg fat` / `🔥 X kcal`
- Only shown when at least one meal with macros has been logged today; hidden otherwise

**WaterTrackerRow**
- Shows: `💧 X / 12 glasses (X.Xℓ)`
- `−` button (disabled at 0) and `+` button (disabled at 12)
- Increments/decrements `water_glasses_{dateKey}` in SharedPreferences immediately
- At 12 glasses: auto-checks `water` habit if not already done

**Body**
- Four `MealSection`s: Breakfast / Lunch / Dinner / Snacks
- Each section: label + `+` icon button in header, list of `MealEntryTile`s below
- Empty state per section: no placeholder text (section header remains, list is empty)

**FAB** — electric blue, bottom-right
- Opens `AddMealSheet`

### 4.2 AddMealSheet

- **Meal type** selector: four `ChoiceChip`s — Breakfast / Lunch / Dinner / Snack
- **Meal name** text field (required, autofocus)
- **Macros row** (optional): Protein (g) / Carbs (g) / Fat (g) / Calories — four number fields in a 2×2 grid
- **Homemade?** `Switch` toggle
- **Junk food?** `Switch` toggle
- **"Add Meal"** button → saves, triggers habit auto-checks, closes sheet

### 4.3 MealEntryTile

- Meal name (bold)
- Macro summary if any macros > 0: "Xg protein · Xg carbs · X kcal"
- Tags: 🏠 Homemade / 🍔 Junk food (shown as small chips when applicable)
- Swipe left → delete (with undo snackbar)

---

## 5. Auto-Habit Logic

All four checks are performed inside `MealsNotifier` after every add/delete operation. Each calls `HabitsNotifier.toggleHabit()` only when the current state of the habit needs to change (i.e. not already done / not already undone).

| Condition | Action |
|---|---|
| Any `isHomemade == true` meal exists today | `toggleHabit('cooking')` if not already done |
| Any `isJunk == true` meal exists today | `toggleHabit('no_junk')` if currently done (undo it) |
| No `isJunk` meals exist today | `toggleHabit('no_junk')` if not already done (re-check) |
| Sum of `proteinG` for today ≥ 120 | `toggleHabit('protein')` if not already done |
| Sum of `proteinG` for today < 120 | `toggleHabit('protein')` if currently done (undo it) |
| `water_glasses_{dateKey}` reaches 12 | `toggleHabit('water')` if not already done |

> Note: Water auto-check fires from `WaterTrackerRow` → `MealsNotifier.setWaterGlasses()`, not from meal adds.

---

## 6. IsarService Update

`IsarService._open()` must add `MealEntrySchema`:

```dart
_isar = await Isar.open(
  [UserProfileSchema, HabitEntrySchema, DailyScoreSchema,
   WorkoutLogSchema, PlannerTaskSchema, MealEntrySchema],  // ← add MealEntrySchema
  directory: dir.path,
);
```

---

## 7. Navigation

No new routes needed. `MealsScreen` is already wired as the 4th tab in `app_router.dart` (`/meals`). This phase replaces the stub screen only.

---

## 8. Performance

Same rules as Phase 1 & 2:
- `const` constructors everywhere
- `ListView.builder` for meal lists
- All Isar writes in `writeTxn()`
- Provider `autoDispose`
- `watchLazy()` → `ref.invalidateSelf()` for reactive updates

---

## 9. Out of Scope (Phase 3a)

- No tests (user preference)
- Protein target is hardcoded at 120g (not configurable in this phase)
- No food database / barcode scanning
- No meal templates or favorites
- No calorie targets / macro goals display (only totals shown)
- Grocery List — separate Phase 3b spec
