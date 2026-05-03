# Phase 3b — Grocery List Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a persistent Grocery List screen — add/check/delete items, clear all checked items, accessible from More → Grocery List.

**Architecture:** Feature-first Flutter following Phase 1–3a patterns. One new Isar collection (GroceryItem, no dateKey — list persists across days). New `/more/grocery` sub-route under the More branch. MoreScreen "Grocery List" tile promoted from Coming Soon to live.

**Tech Stack:** Flutter + Riverpod (@riverpod codegen) + Isar 3.x (already installed).

---

## File Map

```
lib/
  shared/models/
    grocery_item.dart              CREATE — Isar @collection (name, isDone, createdAtMs)
    grocery_item.g.dart            GENERATED
  core/services/
    isar_service.dart              MODIFY — add GroceryItemSchema
  core/router/
    route_constants.dart           MODIFY — add grocery = '/more/grocery'
    app_router.dart                MODIFY — add 'grocery' sub-route under More branch
  features/
    grocery/
      providers/
        grocery_provider.dart      CREATE — GroceryState + GroceryNotifier (@riverpod)
        grocery_provider.g.dart    GENERATED
      widgets/
        grocery_item_tile.dart     CREATE — Dismissible checkbox tile
      screens/
        grocery_screen.dart        CREATE — GroceryScreen with inline add + clear checked
    more/
      screens/
        more_screen.dart           MODIFY — Grocery List tile: remove isComingSoon, add onTap
```

---

## Task 1: GroceryItem Isar Model

**Files:**
- Create: `lib/shared/models/grocery_item.dart`

- [ ] **Step 1: Create `lib/shared/models/grocery_item.dart`**

```dart
import 'package:isar/isar.dart';

part 'grocery_item.g.dart';

@collection
class GroceryItem {
  Id id = Isar.autoIncrement;

  late String name;
  late bool isDone;
  late int createdAtMs; // milliseconds since epoch — used for sort order
}
```

- [ ] **Step 2: Commit**

```bash
git add lib/shared/models/grocery_item.dart
git commit -m "feat: add GroceryItem Isar model"
```

---

## Task 2: Code Generation + IsarService Update

**Files:**
- Generated: `lib/shared/models/grocery_item.g.dart`
- Modify: `lib/core/services/isar_service.dart`

- [ ] **Step 1: Run build_runner**

```bash
cd /Users/apple/StudioProjects/life_level_up && dart run build_runner build --delete-conflicting-outputs
```

Expected: `lib/shared/models/grocery_item.g.dart` created.

- [ ] **Step 2: Update `lib/core/services/isar_service.dart`**

Full updated file — add `grocery_item.dart` import and `GroceryItemSchema` to `Isar.open()`:

```dart
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../../shared/models/user_profile.dart';
import '../../shared/models/habit_entry.dart';
import '../../shared/models/daily_score.dart';
import '../../shared/models/workout_log.dart';
import '../../shared/models/planner_task.dart';
import '../../shared/models/meal_entry.dart';
import '../../shared/models/grocery_item.dart';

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
      [
        UserProfileSchema,
        HabitEntrySchema,
        DailyScoreSchema,
        WorkoutLogSchema,
        PlannerTaskSchema,
        MealEntrySchema,
        GroceryItemSchema,
      ],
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

- [ ] **Step 3: Commit**

```bash
git add lib/shared/models/grocery_item.g.dart lib/core/services/isar_service.dart
git commit -m "feat: generate GroceryItem schema, add to IsarService"
```

---

## Task 3: GroceryState + GroceryNotifier

**Files:**
- Create: `lib/features/grocery/providers/grocery_provider.dart`
- Generated: `lib/features/grocery/providers/grocery_provider.g.dart`

- [ ] **Step 1: Create `lib/features/grocery/providers/grocery_provider.dart`**

Create the directory `lib/features/grocery/providers/` first, then the file:

```dart
import 'package:isar/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/services/isar_provider.dart';
import '../../../shared/models/grocery_item.dart';

part 'grocery_provider.g.dart';

class GroceryState {
  final List<GroceryItem> items; // undone first (by createdAtMs), done at bottom

  const GroceryState({required this.items});

  int get totalCount   => items.length;
  int get checkedCount => items.where((i) => i.isDone).length;
  bool get hasChecked  => items.any((i) => i.isDone);
}

@riverpod
class GroceryNotifier extends _$GroceryNotifier {
  @override
  Future<GroceryState> build() async {
    final isar = await ref.watch(isarDbProvider.future);

    final sub = isar.groceryItems.watchLazy().listen((_) => ref.invalidateSelf());
    ref.onDispose(sub.cancel);

    final all = await isar.groceryItems.where().findAll();
    // undone first (ascending createdAtMs), done items at bottom
    all.sort((a, b) {
      if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
      return a.createdAtMs.compareTo(b.createdAtMs);
    });

    return GroceryState(items: all);
  }

  Future<void> addItem(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final isar = await ref.read(isarDbProvider.future);
    final item = GroceryItem()
      ..name = trimmed
      ..isDone = false
      ..createdAtMs = DateTime.now().millisecondsSinceEpoch;

    await isar.writeTxn(() async {
      await isar.groceryItems.put(item);
    });
  }

  Future<void> toggleItem(Id id) async {
    final isar = await ref.read(isarDbProvider.future);
    await isar.writeTxn(() async {
      final item = await isar.groceryItems.get(id);
      if (item == null) return;
      item.isDone = !item.isDone;
      await isar.groceryItems.put(item);
    });
  }

  Future<void> deleteItem(Id id) async {
    final isar = await ref.read(isarDbProvider.future);
    await isar.writeTxn(() async {
      await isar.groceryItems.delete(id);
    });
  }

  Future<void> clearChecked() async {
    final isar = await ref.read(isarDbProvider.future);
    final doneIds = (await isar.groceryItems.where().findAll())
        .where((i) => i.isDone)
        .map((i) => i.id)
        .toList();
    if (doneIds.isEmpty) return;
    await isar.writeTxn(() async {
      await isar.groceryItems.deleteAll(doneIds);
    });
  }
}
```

- [ ] **Step 2: Run build_runner**

```bash
cd /Users/apple/StudioProjects/life_level_up && dart run build_runner build --delete-conflicting-outputs
```

Expected: `lib/features/grocery/providers/grocery_provider.g.dart` created.

- [ ] **Step 3: Commit**

```bash
git add lib/features/grocery/providers/
git commit -m "feat: add GroceryState and GroceryNotifier"
```

---

## Task 4: GroceryItemTile

**Files:**
- Create: `lib/features/grocery/widgets/grocery_item_tile.dart`

- [ ] **Step 1: Create `lib/features/grocery/widgets/grocery_item_tile.dart`**

Create the directory `lib/features/grocery/widgets/` first, then the file:

```dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/grocery_item.dart';

class GroceryItemTile extends StatelessWidget {
  final GroceryItem item;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const GroceryItemTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key('grocery_${item.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.md),
        color: AppColors.error,
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: InkWell(
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
          child: Row(
            children: [
              Checkbox(
                value: item.isDone,
                onChanged: (_) => onToggle(),
                activeColor: AppColors.accent,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4)),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  item.name,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color:
                        item.isDone ? AppColors.textMuted : AppColors.textPrimary,
                    decoration: item.isDone
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                    decorationColor: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add lib/features/grocery/widgets/grocery_item_tile.dart
git commit -m "feat: add GroceryItemTile widget"
```

---

## Task 5: GroceryScreen

**Files:**
- Create: `lib/features/grocery/screens/grocery_screen.dart`

- [ ] **Step 1: Create `lib/features/grocery/screens/grocery_screen.dart`**

Create the directory `lib/features/grocery/screens/` first, then the file:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../providers/grocery_provider.dart';
import '../widgets/grocery_item_tile.dart';

class GroceryScreen extends ConsumerStatefulWidget {
  const GroceryScreen({super.key});

  @override
  ConsumerState<GroceryScreen> createState() => _GroceryScreenState();
}

class _GroceryScreenState extends ConsumerState<GroceryScreen> {
  final _addController = TextEditingController();
  final _addFocusNode = FocusNode();

  @override
  void dispose() {
    _addController.dispose();
    _addFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submitAdd() async {
    final text = _addController.text.trim();
    if (text.isEmpty) return;
    _addController.clear();
    await ref.read(groceryNotifierProvider.notifier).addItem(text);
  }

  @override
  Widget build(BuildContext context) {
    final groceryAsync = ref.watch(groceryNotifierProvider);

    return AppScaffold(
      body: Column(
        children: [
          Expanded(
            child: groceryAsync.when(
              loading: () => const _GroceryLoading(),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (state) => CustomScrollView(
                slivers: [
                  SliverAppBar(
                    backgroundColor: AppColors.background,
                    pinned: true,
                    expandedHeight: 0,
                    elevation: 0,
                    leading: const BackButton(color: AppColors.textPrimary),
                    title: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Grocery List', style: AppTextStyles.titleLarge),
                        Text(
                          '${state.totalCount} item${state.totalCount == 1 ? '' : 's'}'
                          '${state.checkedCount > 0 ? ', ${state.checkedCount} checked' : ''}',
                          style: AppTextStyles.bodyMedium
                              .copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    actions: [
                      if (state.hasChecked)
                        TextButton(
                          onPressed: () => ref
                              .read(groceryNotifierProvider.notifier)
                              .clearChecked(),
                          child: Text(
                            'Clear checked',
                            style: AppTextStyles.bodyMedium
                                .copyWith(color: AppColors.accent),
                          ),
                        ),
                    ],
                  ),
                  if (state.items.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          'Your list is empty.\nAdd items below.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => GroceryItemTile(
                          item: state.items[i],
                          onToggle: () => ref
                              .read(groceryNotifierProvider.notifier)
                              .toggleItem(state.items[i].id),
                          onDelete: () => ref
                              .read(groceryNotifierProvider.notifier)
                              .deleteItem(state.items[i].id),
                        ),
                        childCount: state.items.length,
                      ),
                    ),
                ],
              ),
            ),
          ),
          // Pinned inline add bar
          Container(
            color: AppColors.surface,
            padding: EdgeInsets.only(
              left: AppSpacing.md,
              right: AppSpacing.sm,
              top: AppSpacing.sm,
              bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _addController,
                    focusNode: _addFocusNode,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Add item…',
                      border: InputBorder.none,
                    ),
                    onSubmitted: (_) => _submitAdd(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.check_rounded),
                  color: AppColors.accent,
                  onPressed: _submitAdd,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GroceryLoading extends StatelessWidget {
  const _GroceryLoading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: List.generate(
          5,
          (i) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: const LoadingShimmer(height: 48),
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add lib/features/grocery/screens/grocery_screen.dart
git commit -m "feat: implement GroceryScreen with inline add and clear checked"
```

---

## Task 6: RouteConstants + Router + MoreScreen

**Files:**
- Modify: `lib/core/router/route_constants.dart`
- Modify: `lib/core/router/app_router.dart`
- Modify: `lib/features/more/screens/more_screen.dart`

- [ ] **Step 1: Update `lib/core/router/route_constants.dart`**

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
}
```

- [ ] **Step 2: Update `lib/core/router/app_router.dart`**

Add `GroceryScreen` import and a new sub-route under the More branch. The More branch should become:

```dart
StatefulShellBranch(routes: [
  GoRoute(
    path: RouteConstants.more,
    builder: (_, __) => const MoreScreen(),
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
    ],
  ),
]),
```

Add this import at the top:
```dart
import '../../features/grocery/screens/grocery_screen.dart';
```

- [ ] **Step 3: Update `lib/features/more/screens/more_screen.dart`**

Change the Grocery List tile from Coming Soon to a live navigable tile. Find the existing tile:
```dart
_MoreTile(
  icon: Icons.shopping_cart_outlined,
  label: 'Grocery List',
  isComingSoon: true,
),
```

Replace it with:
```dart
_MoreTile(
  icon: Icons.shopping_cart_outlined,
  label: 'Grocery List',
  onTap: () => context.push(RouteConstants.grocery),
),
```

Also move it up — place it after Notification Settings and before the "COMING SOON" section header. The full updated delegate children list (from `SliverChildListDelegate`) should be:

```dart
_MoreTile(
  icon: Icons.calendar_today_rounded,
  label: 'Daily Planner',
  onTap: () => context.push(RouteConstants.planner),
),
const SizedBox(height: AppSpacing.sm),
_MoreTile(
  icon: Icons.notifications_outlined,
  label: 'Notification Settings',
  onTap: () => context.push(RouteConstants.notifications),
),
const SizedBox(height: AppSpacing.sm),
_MoreTile(
  icon: Icons.shopping_cart_outlined,
  label: 'Grocery List',
  onTap: () => context.push(RouteConstants.grocery),
),
const SizedBox(height: AppSpacing.lg),
Padding(
  padding:
      const EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.sm),
  child: Text(
    'COMING SOON',
    style: AppTextStyles.labelSmall
        .copyWith(color: AppColors.textMuted),
  ),
),
_MoreTile(
  icon: Icons.restaurant_menu_rounded,
  label: 'Meals & Nutrition',
  isComingSoon: true,
),
const SizedBox(height: AppSpacing.sm),
_MoreTile(
  icon: Icons.bar_chart_rounded,
  label: 'Stats & Analytics',
  isComingSoon: true,
),
const SizedBox(height: AppSpacing.sm),
_MoreTile(
  icon: Icons.emoji_events_outlined,
  label: 'Rewards',
  isComingSoon: true,
),
const SizedBox(height: AppSpacing.xxl),
```

- [ ] **Step 4: Build to verify compilation**

```bash
cd /Users/apple/StudioProjects/life_level_up && flutter build apk --debug 2>&1 | tail -5
```

Expected: `✓ Built build/app/outputs/flutter-apk/app-debug.apk`

Fix any compilation errors before committing.

- [ ] **Step 5: Commit**

```bash
git add lib/core/router/route_constants.dart lib/core/router/app_router.dart lib/features/more/screens/more_screen.dart
git commit -m "feat: Phase 3b complete — Grocery List wired to More screen and router"
```

---

## Self-Review

**Spec coverage:**
- GroceryItem model (name, isDone, createdAtMs — no dateKey) — Task 1 ✓
- build_runner + GroceryItemSchema in IsarService — Task 2 ✓
- GroceryNotifier: addItem, toggleItem, deleteItem, clearChecked — Task 3 ✓
- Sort: undone first by createdAtMs, done at bottom — Task 3 `build()` ✓
- GroceryState: totalCount, checkedCount, hasChecked — Task 3 ✓
- GroceryItemTile: checkbox, strikethrough when done, swipe-to-delete — Task 4 ✓
- GroceryScreen: header with subtitle + "Clear checked" action — Task 5 ✓
- GroceryScreen: empty state text — Task 5 ✓
- GroceryScreen: inline add bar pinned at bottom — Task 5 ✓
- RouteConstants.grocery — Task 6 ✓
- Router sub-route `/more/grocery` — Task 6 ✓
- MoreScreen Grocery List tile live (not Coming Soon), moved above COMING SOON header — Task 6 ✓

**Type consistency:**
- `GroceryNotifier.addItem(String name)` matches `_GroceryScreenState._submitAdd()` ✓
- `GroceryNotifier.toggleItem(Id id)` matches `GroceryItemTile.onToggle` call ✓
- `GroceryNotifier.deleteItem(Id id)` matches `GroceryItemTile.onDelete` call ✓
- `GroceryNotifier.clearChecked()` matches header `TextButton.onPressed` call ✓
- `GroceryState.hasChecked` controls "Clear checked" visibility ✓
- `groceryNotifierProvider` used consistently across screen and tiles ✓
