# LifeLevelUp Phase 3b — Grocery List Design Spec
**Date:** 2026-05-03  
**Status:** Approved  
**Platform:** Flutter (Android-first, iOS-ready)  
**Owner:** Padmanava Karmakar

---

## 1. Purpose

Phase 3b adds a persistent Grocery List — a simple utility screen for managing a shopping list. Items persist across days (no dateKey). No XP or habit integration.

---

## 2. New Data Model (Isar Collection)

### GroceryItem

```dart
id: int (Isar auto)
name: String
isDone: bool
createdAtMs: int   // milliseconds since epoch — used for default sort order
```

No `@Index` needed — the full list is always loaded (typically < 100 items).

---

## 3. Architecture — Feature-first (matches Phase 1–3a)

```
lib/
  features/
    grocery/
      screens/
        grocery_screen.dart        # GroceryScreen (ConsumerStatefulWidget)
      providers/
        grocery_provider.dart      # GroceryState + GroceryNotifier (@riverpod)
        grocery_provider.g.dart    # generated
      widgets/
        grocery_item_tile.dart     # Dismissible tile with checkbox + strikethrough
  shared/
    models/
      grocery_item.dart            # Isar @collection
  core/
    router/
      route_constants.dart         # MODIFY — add grocery = '/more/grocery'
      app_router.dart              # MODIFY — add 'grocery' sub-route under More branch
  features/
    more/
      screens/
        more_screen.dart           # MODIFY — wire Grocery List tile (remove "Coming Soon")
```

---

## 4. Screen Design

### 4.1 GroceryScreen

**Header (SliverAppBar)**
- Back button + title "Grocery List"
- Subtitle: "X items, Y checked" (e.g. "5 items, 2 checked")
- "Clear checked" `TextButton` in `actions` — visible only when ≥ 1 item is `isDone`; tapping deletes all done items

**Body**
- `ListView.builder` of `GroceryItemTile`s
- Items sorted: undone first (by `createdAtMs` ascending), done items at the bottom
- Empty state (when list is empty): centred text "Your list is empty. Add items below."

**Inline add (pinned at bottom)**
- `TextField` with "Add item…" hint + ✓ `IconButton` suffix
- Press enter or tap ✓ → saves item, clears field, keeps focus
- Tap outside → dismisses keyboard, field stays visible

### 4.2 GroceryItemTile

- Leading: `Checkbox` — tap toggles `isDone`
- Title: item name — `TextDecoration.lineThrough` + `AppColors.textMuted` when done, normal when undone
- Swipe left → delete (no undo snackbar needed — list is not time-critical)

---

## 5. Navigation

New route added to `app_router.dart` as a sub-route under the More branch:

```
/more/grocery  →  GroceryScreen
```

`RouteConstants.grocery = '/more/grocery'`

`MoreScreen` — "Grocery List" tile changed from `isComingSoon: true` to a live tile with `onTap: () => context.push(RouteConstants.grocery)`.

---

## 6. IsarService Update

`IsarService._open()` must add `GroceryItemSchema`:

```dart
_isar = await Isar.open(
  [UserProfileSchema, HabitEntrySchema, DailyScoreSchema,
   WorkoutLogSchema, PlannerTaskSchema, MealEntrySchema,
   GroceryItemSchema],  // ← add
  directory: dir.path,
);
```

---

## 7. Performance

Same rules as Phase 1–3a:
- `const` constructors everywhere
- `ListView.builder` for item list
- All Isar writes in `writeTxn()`
- Provider `autoDispose`
- `watchLazy()` → `ref.invalidateSelf()` for reactive updates

---

## 8. Out of Scope (Phase 3b)

- No tests (user preference)
- No categories / aisle grouping
- No quantity / unit fields
- No sharing or sync
- No integration with Meals & Nutrition
