# Phase 4 Rewards — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a Rewards screen with an Achievements tab (13 computed badges) and a Rewards tab (user-created redeemable rewards with XP cost) — accessible from More → Rewards.

**Architecture:** Feature-first under `lib/features/rewards/`, matching Phase 1–3c patterns. `RewardItem` is a new Isar collection. `Achievement` is a plain Dart class computed at load time from existing collections. Provider uses `watchLazy()` on `rewardItems` for reactivity.

**Tech Stack:** Flutter, Riverpod codegen (`@riverpod`), Isar 3.x, GoRouter, `AppColors`/`AppSpacing`/`AppTextStyles` token system.

---

## File Map

| Action | Path | Responsibility |
|--------|------|---------------|
| Create | `lib/shared/models/reward_item.dart` | Isar `@collection` — name, costXp, isRedeemed, createdAtMs |
| Modify | `lib/core/services/isar_service.dart` | Add `RewardItemSchema` to `Isar.open()` call |
| Modify | `lib/core/router/route_constants.dart` | Add `rewards = '/more/rewards'` constant |
| Modify | `lib/core/router/app_router.dart` | Add `rewards` sub-route under More branch; import RewardsScreen |
| Modify | `lib/features/more/screens/more_screen.dart` | Promote Rewards tile from `isComingSoon: true` to live |
| Create | `lib/features/rewards/providers/rewards_provider.dart` | `Achievement` class, `RewardsState`, `RewardsNotifier` with add/delete/redeem |
| Create | `lib/features/rewards/widgets/achievement_tile.dart` | Grid cell — emoji + name + description + locked overlay |
| Create | `lib/features/rewards/widgets/reward_item_tile.dart` | `Dismissible` row — icon, name, XP badge, Redeem button |
| Create | `lib/features/rewards/screens/rewards_screen.dart` | `ConsumerStatefulWidget`, 2-tab layout, inline add bar |

---

## Task 1: RewardItem model + infrastructure wiring + build_runner

**Files:**
- Create: `lib/shared/models/reward_item.dart`
- Modify: `lib/core/services/isar_service.dart`
- Modify: `lib/core/router/route_constants.dart`
- Modify: `lib/core/router/app_router.dart`
- Modify: `lib/features/more/screens/more_screen.dart`

- [ ] **Step 1: Create the RewardItem Isar model**

Create `lib/shared/models/reward_item.dart`:

```dart
import 'package:isar/isar.dart';

part 'reward_item.g.dart';

@collection
class RewardItem {
  Id id = Isar.autoIncrement;

  late String name;
  late int costXp;
  late bool isRedeemed;
  late int createdAtMs;
}
```

- [ ] **Step 2: Add RewardItemSchema to IsarService**

In `lib/core/services/isar_service.dart`, add the import and schema:

```dart
import '../../shared/models/reward_item.dart';
```

Change the `_open()` method body to:

```dart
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
        RewardItemSchema,
      ],
      directory: dir.path,
    );
  }
```

- [ ] **Step 3: Add rewards route constant**

In `lib/core/router/route_constants.dart`, add after `stats`:

```dart
  static const String rewards = '/more/rewards';
```

Full file after edit:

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
  static const String rewards       = '/more/rewards';
}
```

- [ ] **Step 4: Add rewards sub-route to AppRouter**

In `lib/core/router/app_router.dart`, add the import and the new route.

Add import after the `stats_screen.dart` import:

```dart
import '../../features/rewards/screens/rewards_screen.dart';
```

Add `GoRoute` inside the More branch `routes` list, after the `stats` route:

```dart
              GoRoute(
                path: 'rewards',
                builder: (_, __) => const RewardsScreen(),
              ),
```

Full More branch after edit:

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
              GoRoute(
                path: 'stats',
                builder: (_, __) => const StatsScreen(),
              ),
              GoRoute(
                path: 'rewards',
                builder: (_, __) => const RewardsScreen(),
              ),
            ],
          ),
        ]),
```

- [ ] **Step 5: Promote Rewards tile in MoreScreen**

In `lib/features/more/screens/more_screen.dart`, change the Rewards `_MoreTile` from `isComingSoon: true` to a live tile.

Replace:

```dart
                _MoreTile(
                  icon: Icons.emoji_events_outlined,
                  label: 'Rewards',
                  isComingSoon: true,
                ),
```

With:

```dart
                _MoreTile(
                  icon: Icons.emoji_events_outlined,
                  label: 'Rewards',
                  onTap: () => context.push(RouteConstants.rewards),
                ),
```

- [ ] **Step 6: Run build_runner to generate reward_item.g.dart**

```bash
cd /Users/apple/StudioProjects/life_level_up && dart run build_runner build --delete-conflicting-outputs
```

Expected: exits 0, `lib/shared/models/reward_item.g.dart` created, no errors (only the known Riverpod deprecation info in `.g.dart` files is acceptable).

- [ ] **Step 7: Commit**

```bash
cd /Users/apple/StudioProjects/life_level_up && git add lib/shared/models/reward_item.dart lib/shared/models/reward_item.g.dart lib/core/services/isar_service.dart lib/core/router/route_constants.dart lib/core/router/app_router.dart lib/features/more/screens/more_screen.dart && git commit -m "feat(rewards): add RewardItem model, route wiring, and MoreScreen tile

Co-Authored-By: Claude Sonnet 4.6 <noreply@anthropic.com>"
```

---

## Task 2: RewardsNotifier provider

**Files:**
- Create: `lib/features/rewards/providers/rewards_provider.dart`

- [ ] **Step 1: Create the directory**

```bash
mkdir -p /Users/apple/StudioProjects/life_level_up/lib/features/rewards/providers
```

- [ ] **Step 2: Create rewards_provider.dart**

Create `lib/features/rewards/providers/rewards_provider.dart`:

```dart
import 'package:isar/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/services/isar_provider.dart';
import '../../../shared/models/reward_item.dart';
import '../../../shared/models/habit_entry.dart';
import '../../../shared/models/workout_log.dart';
import '../../../shared/models/meal_entry.dart';

part 'rewards_provider.g.dart';

class Achievement {
  final String id;
  final String emoji;
  final String name;
  final String description;
  final bool isUnlocked;

  const Achievement({
    required this.id,
    required this.emoji,
    required this.name,
    required this.description,
    required this.isUnlocked,
  });
}

class RewardsState {
  final List<RewardItem> rewards;
  final List<Achievement> achievements;
  final int totalXp;

  const RewardsState({
    required this.rewards,
    required this.achievements,
    required this.totalXp,
  });
}

@riverpod
class RewardsNotifier extends _$RewardsNotifier {
  @override
  Future<RewardsState> build() async {
    final isar = await ref.watch(isarDbProvider.future);

    final sub = isar.rewardItems.watchLazy().listen((_) => ref.invalidateSelf());
    ref.onDispose(sub.cancel);

    final rewards = await isar.rewardItems.where().findAll()
      ..sort((a, b) => a.createdAtMs.compareTo(b.createdAtMs));

    final profile = await isar.userProfiles.where().findFirst();
    final totalXp = profile?.totalXp ?? 0;
    final currentLevel = profile?.currentLevel ?? 1;
    final longestStreak = profile?.longestStreak ?? 0;

    final doneEntries = await isar.habitEntrys
        .filter()
        .isDoneEqualTo(true)
        .findAll();
    final hasAnyDoneHabit = doneEntries.isNotEmpty;

    // Iron Will: any dateKey where ≥10 habits are done
    final countByDate = <String, int>{};
    for (final e in doneEntries) {
      countByDate[e.dateKey] = (countByDate[e.dateKey] ?? 0) + 1;
    }
    final ironWill = countByDate.values.any((c) => c >= 10);

    final hasWorkout = await isar.workoutLogs.where().findFirst() != null;
    final hasMeal = await isar.mealEntrys.where().findFirst() != null;

    final achievements = _buildAchievements(
      hasAnyDoneHabit: hasAnyDoneHabit,
      totalXp: totalXp,
      currentLevel: currentLevel,
      longestStreak: longestStreak,
      ironWill: ironWill,
      hasWorkout: hasWorkout,
      hasMeal: hasMeal,
    );

    return RewardsState(rewards: rewards, achievements: achievements, totalXp: totalXp);
  }

  List<Achievement> _buildAchievements({
    required bool hasAnyDoneHabit,
    required int totalXp,
    required int currentLevel,
    required int longestStreak,
    required bool ironWill,
    required bool hasWorkout,
    required bool hasMeal,
  }) {
    return [
      Achievement(
        id: 'first_steps',
        emoji: '🌟',
        name: 'First Steps',
        description: 'Complete your first habit',
        isUnlocked: hasAnyDoneHabit,
      ),
      Achievement(
        id: 'century_club',
        emoji: '💯',
        name: 'Century Club',
        description: 'Reach 100 XP',
        isUnlocked: totalXp >= 100,
      ),
      Achievement(
        id: 'high_achiever',
        emoji: '🏆',
        name: 'High Achiever',
        description: 'Reach 500 XP',
        isUnlocked: totalXp >= 500,
      ),
      Achievement(
        id: 'rising_star',
        emoji: '⭐',
        name: 'Rising Star',
        description: 'Reach Level 2',
        isUnlocked: currentLevel >= 2,
      ),
      Achievement(
        id: 'focused',
        emoji: '🎯',
        name: 'Focused',
        description: 'Reach Level 3',
        isUnlocked: currentLevel >= 3,
      ),
      Achievement(
        id: 'champion',
        emoji: '🥇',
        name: 'Champion',
        description: 'Reach Level 4',
        isUnlocked: currentLevel >= 4,
      ),
      Achievement(
        id: 'elite',
        emoji: '👑',
        name: 'Elite',
        description: 'Reach Level 5',
        isUnlocked: currentLevel >= 5,
      ),
      Achievement(
        id: 'on_a_roll',
        emoji: '🔥',
        name: 'On a Roll',
        description: 'Maintain a 3-day streak',
        isUnlocked: longestStreak >= 3,
      ),
      Achievement(
        id: 'streak_week',
        emoji: '📅',
        name: 'Streak Week',
        description: 'Maintain a 7-day streak',
        isUnlocked: longestStreak >= 7,
      ),
      Achievement(
        id: 'monthly_warrior',
        emoji: '⚡',
        name: 'Monthly Warrior',
        description: 'Maintain a 30-day streak',
        isUnlocked: longestStreak >= 30,
      ),
      Achievement(
        id: 'iron_will',
        emoji: '💪',
        name: 'Iron Will',
        description: 'Complete all 10 habits in one day',
        isUnlocked: ironWill,
      ),
      Achievement(
        id: 'gym_rat',
        emoji: '🏋️',
        name: 'Gym Rat',
        description: 'Log your first workout',
        isUnlocked: hasWorkout,
      ),
      Achievement(
        id: 'meal_prep_pro',
        emoji: '🍳',
        name: 'Meal Prep Pro',
        description: 'Log your first meal',
        isUnlocked: hasMeal,
      ),
    ];
  }

  Future<void> addReward(String name, int costXp) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || costXp <= 0) return;
    final isar = await ref.read(isarDbProvider.future);
    final item = RewardItem()
      ..name = trimmed
      ..costXp = costXp
      ..isRedeemed = false
      ..createdAtMs = DateTime.now().millisecondsSinceEpoch;
    await isar.writeTxn(() => isar.rewardItems.put(item));
  }

  Future<void> deleteReward(Id id) async {
    final isar = await ref.read(isarDbProvider.future);
    await isar.writeTxn(() => isar.rewardItems.delete(id));
  }

  Future<void> redeemReward(Id id) async {
    final isar = await ref.read(isarDbProvider.future);
    await isar.writeTxn(() async {
      final item = await isar.rewardItems.get(id);
      if (item == null || item.isRedeemed) return;
      item.isRedeemed = true;
      await isar.rewardItems.put(item);
    });
  }
}
```

- [ ] **Step 3: Run build_runner**

```bash
cd /Users/apple/StudioProjects/life_level_up && dart run build_runner build --delete-conflicting-outputs
```

Expected: exits 0, `lib/features/rewards/providers/rewards_provider.g.dart` created.

- [ ] **Step 4: Commit**

```bash
cd /Users/apple/StudioProjects/life_level_up && git add lib/features/rewards/providers/ && git commit -m "feat(rewards): add RewardsNotifier provider with achievements and reward CRUD

Co-Authored-By: Claude Sonnet 4.6 <noreply@anthropic.com>"
```

---

## Task 3: AchievementTile widget

**Files:**
- Create: `lib/features/rewards/widgets/achievement_tile.dart`

- [ ] **Step 1: Create the widgets directory**

```bash
mkdir -p /Users/apple/StudioProjects/life_level_up/lib/features/rewards/widgets
```

- [ ] **Step 2: Create achievement_tile.dart**

Create `lib/features/rewards/widgets/achievement_tile.dart`:

```dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../providers/rewards_provider.dart';

class AchievementTile extends StatelessWidget {
  final Achievement achievement;

  const AchievementTile({super.key, required this.achievement});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: achievement.isUnlocked
                ? AppColors.surface
                : AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(AppSpacing.md),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(achievement.emoji, style: const TextStyle(fontSize: 32)),
              const SizedBox(height: AppSpacing.xs),
              Text(
                achievement.name,
                style: AppTextStyles.labelSmall
                    .copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                achievement.description,
                style: AppTextStyles.labelSmall
                    .copyWith(color: AppColors.textMuted),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (!achievement.isUnlocked)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(AppSpacing.md),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.lock_rounded,
                color: Colors.white70,
                size: 28,
              ),
            ),
          ),
      ],
    );
  }
}
```

- [ ] **Step 3: Commit**

```bash
cd /Users/apple/StudioProjects/life_level_up && git add lib/features/rewards/widgets/achievement_tile.dart && git commit -m "feat(rewards): add AchievementTile widget with locked overlay

Co-Authored-By: Claude Sonnet 4.6 <noreply@anthropic.com>"
```

---

## Task 4: RewardItemTile widget

**Files:**
- Create: `lib/features/rewards/widgets/reward_item_tile.dart`

- [ ] **Step 1: Create reward_item_tile.dart**

Create `lib/features/rewards/widgets/reward_item_tile.dart`:

```dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/reward_item.dart';

class RewardItemTile extends StatelessWidget {
  final RewardItem item;
  final int totalXp;
  final VoidCallback onRedeem;
  final VoidCallback onDelete;

  const RewardItemTile({
    super.key,
    required this.item,
    required this.totalXp,
    required this.onRedeem,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final canRedeem = !item.isRedeemed && totalXp >= item.costXp;

    return Dismissible(
      key: Key('reward_${item.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.md),
        color: AppColors.error,
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          children: [
            Icon(
              item.isRedeemed
                  ? Icons.check_circle_rounded
                  : Icons.star_rounded,
              color: item.isRedeemed ? Colors.green : AppColors.accent,
              size: 22,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: AppTextStyles.bodyLarge),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(AppSpacing.xs),
                    ),
                    child: Text(
                      '${item.costXp} XP',
                      style: AppTextStyles.labelSmall
                          .copyWith(color: AppColors.textMuted),
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: canRedeem ? onRedeem : null,
              child: Text(
                item.isRedeemed ? 'Redeemed' : 'Redeem',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: canRedeem ? AppColors.accent : AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Commit**

```bash
cd /Users/apple/StudioProjects/life_level_up && git add lib/features/rewards/widgets/reward_item_tile.dart && git commit -m "feat(rewards): add RewardItemTile with swipe-delete and Redeem button

Co-Authored-By: Claude Sonnet 4.6 <noreply@anthropic.com>"
```

---

## Task 5: RewardsScreen + analysis + build

**Files:**
- Create: `lib/features/rewards/screens/rewards_screen.dart`

- [ ] **Step 1: Create the screens directory**

```bash
mkdir -p /Users/apple/StudioProjects/life_level_up/lib/features/rewards/screens
```

- [ ] **Step 2: Create rewards_screen.dart**

Create `lib/features/rewards/screens/rewards_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../providers/rewards_provider.dart';
import '../widgets/achievement_tile.dart';
import '../widgets/reward_item_tile.dart';

class RewardsScreen extends ConsumerStatefulWidget {
  const RewardsScreen({super.key});

  @override
  ConsumerState<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends ConsumerState<RewardsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _nameController = TextEditingController();
  final _costController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _costController.dispose();
    super.dispose();
  }

  Future<void> _submitReward() async {
    final name = _nameController.text.trim();
    final cost = int.tryParse(_costController.text.trim()) ?? 0;
    if (name.isEmpty || cost <= 0) return;
    _nameController.clear();
    _costController.clear();
    await ref.read(rewardsNotifierProvider.notifier).addReward(name, cost);
  }

  bool get _canSubmit {
    final name = _nameController.text.trim();
    final cost = int.tryParse(_costController.text.trim()) ?? 0;
    return name.isNotEmpty && cost > 0;
  }

  @override
  Widget build(BuildContext context) {
    final rewardsAsync = ref.watch(rewardsNotifierProvider);
    final onRewardsTab = !_tabController.indexIsChanging &&
        _tabController.index == 1;

    return AppScaffold(
      body: Column(
        children: [
          Expanded(
            child: rewardsAsync.when(
              loading: () => const _RewardsLoading(),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (state) => NestedScrollView(
                headerSliverBuilder: (context, _) => [
                  SliverAppBar(
                    backgroundColor: AppColors.background,
                    pinned: true,
                    expandedHeight: 0,
                    elevation: 0,
                    leading: const BackButton(color: AppColors.textPrimary),
                    title: Text('Rewards', style: AppTextStyles.titleLarge),
                    bottom: TabBar(
                      controller: _tabController,
                      labelColor: AppColors.accent,
                      unselectedLabelColor: AppColors.textMuted,
                      indicatorColor: AppColors.accent,
                      tabs: const [
                        Tab(text: 'Achievements'),
                        Tab(text: 'Rewards'),
                      ],
                    ),
                  ),
                ],
                body: TabBarView(
                  controller: _tabController,
                  children: [
                    // Achievements tab
                    GridView.builder(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: AppSpacing.sm,
                        mainAxisSpacing: AppSpacing.sm,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: state.achievements.length,
                      itemBuilder: (context, i) =>
                          AchievementTile(achievement: state.achievements[i]),
                    ),
                    // Rewards tab
                    state.rewards.isEmpty
                        ? const Center(
                            child: Text(
                              'No rewards yet. Add one below.',
                              textAlign: TextAlign.center,
                            ),
                          )
                        : ListView.builder(
                            itemCount: state.rewards.length,
                            itemBuilder: (context, i) {
                              final item = state.rewards[i];
                              return RewardItemTile(
                                item: item,
                                totalXp: state.totalXp,
                                onRedeem: () => ref
                                    .read(rewardsNotifierProvider.notifier)
                                    .redeemReward(item.id),
                                onDelete: () => ref
                                    .read(rewardsNotifierProvider.notifier)
                                    .deleteReward(item.id),
                              );
                            },
                          ),
                  ],
                ),
              ),
            ),
          ),
          // Inline add bar — only on Rewards tab
          if (onRewardsTab)
            StatefulBuilder(
              builder: (context, setLocal) => Container(
                color: AppColors.surface,
                padding: EdgeInsets.only(
                  left: AppSpacing.md,
                  right: AppSpacing.sm,
                  top: AppSpacing.sm,
                  bottom:
                      MediaQuery.of(context).viewInsets.bottom + AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'Reward name…',
                          border: InputBorder.none,
                        ),
                        onChanged: (_) => setLocal(() {}),
                        onSubmitted: (_) => _submitReward(),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    SizedBox(
                      width: 80,
                      child: TextField(
                        controller: _costController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          hintText: 'XP cost',
                          border: InputBorder.none,
                        ),
                        onChanged: (_) => setLocal(() {}),
                        onSubmitted: (_) => _submitReward(),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.check_rounded),
                      color: _canSubmit
                          ? AppColors.accent
                          : AppColors.textMuted,
                      onPressed: _canSubmit ? _submitReward : null,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RewardsLoading extends StatelessWidget {
  const _RewardsLoading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: List.generate(
          5,
          (i) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: const LoadingShimmer(height: 56),
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 3: Run dart analyze**

```bash
cd /Users/apple/StudioProjects/life_level_up && dart analyze lib/
```

Expected: "No issues found!" or only the known info-level deprecation warning in Riverpod `.g.dart` files. Fix any errors before proceeding.

- [ ] **Step 4: Build release APK**

```bash
cd /Users/apple/StudioProjects/life_level_up && flutter build apk --release
```

Expected: "✓ Built build/app/outputs/flutter-apk/app-release.apk". Fix any build errors before proceeding.

- [ ] **Step 5: Commit**

```bash
cd /Users/apple/StudioProjects/life_level_up && git add lib/features/rewards/screens/rewards_screen.dart && git commit -m "feat(rewards): add RewardsScreen with Achievements and Rewards tabs

Co-Authored-By: Claude Sonnet 4.6 <noreply@anthropic.com>"
```
