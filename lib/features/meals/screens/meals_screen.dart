import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/health_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/meal_entry.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../providers/meals_provider.dart';
import '../providers/nutrition_targets_provider.dart';
import '../widgets/add_meal_sheet.dart';
import '../widgets/edit_targets_sheet.dart';
import '../widgets/health_goal_card.dart';
import '../widgets/macro_summary_bar.dart';
import '../widgets/meal_entry_tile.dart';
import '../widgets/water_tracker_row.dart';
import '../widgets/weekly_meal_plan_card.dart';

class MealsScreen extends ConsumerStatefulWidget {
  const MealsScreen({super.key});

  @override
  ConsumerState<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends ConsumerState<MealsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _openAddMeal() => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => const AddMealSheet(),
      );

  void _openEditTargets() => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => const EditTargetsSheet(),
      );

  @override
  Widget build(BuildContext context) {
    final mealsAsync = ref.watch(mealsNotifierProvider);

    return AppScaffold(
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              onPressed: _openAddMeal,
              child: const Icon(Icons.add_rounded),
            )
          : null,
      body: Column(
        children: [
          // ── App bar ────────────────────────────────────────────
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, AppSpacing.md, AppSpacing.sm, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Meals & Nutrition',
                        style: AppTextStyles.titleLarge),
                  ),
                  IconButton(
                    icon: const Icon(Icons.tune_rounded, size: 20),
                    color: AppColors.textSecondary,
                    tooltip: 'Edit targets',
                    onPressed: _openEditTargets,
                  ),
                ],
              ),
            ),
          ),

          // ── Tab bar ────────────────────────────────────────────
          TabBar(
            controller: _tabController,
            indicatorColor: AppColors.accent,
            labelColor: AppColors.accent,
            unselectedLabelColor: AppColors.textMuted,
            labelStyle: AppTextStyles.labelSmall,
            tabs: const [
              Tab(text: 'Meals'),
              Tab(text: 'Health'),
            ],
          ),

          // ── Tab content ────────────────────────────────────────
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                mealsAsync.when(
                  loading: () => const _MealsLoading(),
                  error: (e, _) => Center(child: Text('Error: $e')),
                  data: (state) => _MealsTabContent(
                    state: state,
                    onEditTargets: _openEditTargets,
                  ),
                ),
                const _HealthTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Meals tab (was _MealsBody) ─────────────────────────────────────────────

class _MealsTabContent extends ConsumerWidget {
  final MealsState state;
  final VoidCallback onEditTargets;

  const _MealsTabContent({required this.state, required this.onEditTargets});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final targetsAsync = ref.watch(nutritionTargetsProvider);
    final targets = targetsAsync.value;

    return CustomScrollView(
      slivers: [
        if (state.hasMacros)
          SliverToBoxAdapter(
            child: MacroSummaryBar(
              proteinG: state.totalProteinG,
              carbsG: state.totalCarbsG,
              fatG: state.totalFatG,
              calories: state.totalCalories,
              proteinTarget: targets?.proteinG,
              caloriesTarget: targets?.caloriesTarget,
              onEditTargets: onEditTargets,
            ),
          ),
        SliverToBoxAdapter(
          child: WaterTrackerRow(
            glasses: state.waterGlasses,
            target: targets?.waterGlasses ?? 12,
            onChanged: (v) =>
                ref.read(mealsNotifierProvider.notifier).setWaterGlasses(v),
          ),
        ),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
                AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
            child: WeeklyMealPlanCard(),
          ),
        ),
        const SliverToBoxAdapter(
          child: Divider(height: 1, color: AppColors.surfaceAlt),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.md),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _MealSection(
                title: '🌅 Breakfast',
                meals: state.breakfast,
                onAddTap: () => _openSheet(context, 'breakfast'),
                onDelete: (id) =>
                    ref.read(mealsNotifierProvider.notifier).deleteMeal(id),
              ),
              _MealSection(
                title: '☀️ Lunch',
                meals: state.lunch,
                onAddTap: () => _openSheet(context, 'lunch'),
                onDelete: (id) =>
                    ref.read(mealsNotifierProvider.notifier).deleteMeal(id),
              ),
              _MealSection(
                title: '🌙 Dinner',
                meals: state.dinner,
                onAddTap: () => _openSheet(context, 'dinner'),
                onDelete: (id) =>
                    ref.read(mealsNotifierProvider.notifier).deleteMeal(id),
              ),
              _MealSection(
                title: '🍎 Snacks',
                meals: state.snacks,
                onAddTap: () => _openSheet(context, 'snack'),
                onDelete: (id) =>
                    ref.read(mealsNotifierProvider.notifier).deleteMeal(id),
              ),
              const SizedBox(height: AppSpacing.xxl + 72),
            ]),
          ),
        ),
      ],
    );
  }

  void _openSheet(BuildContext context, String mealType) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AddMealSheet(initialMealType: mealType),
    );
  }
}

// ── Health tab ─────────────────────────────────────────────────────────────

class _HealthTab extends StatelessWidget {
  const _HealthTab();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: HealthConstants.goals.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, i) =>
          HealthGoalCard(goal: HealthConstants.goals[i]),
    );
  }
}

// ── Meal section ───────────────────────────────────────────────────────────

class _MealSection extends StatelessWidget {
  final String title;
  final List<MealEntry> meals;
  final VoidCallback onAddTap;
  final void Function(int id) onDelete;

  const _MealSection({
    required this.title,
    required this.meals,
    required this.onAddTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(title, style: AppTextStyles.titleMedium),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.add_rounded, size: 20),
              color: AppColors.accent,
              onPressed: onAddTap,
            ),
          ],
        ),
        ...meals.map((m) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: MealEntryTile(
                meal: m,
                onDelete: () {
                  onDelete(m.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Meal deleted')),
                  );
                },
              ),
            )),
        const SizedBox(height: AppSpacing.sm),
      ],
    );
  }
}

// ── Loading ────────────────────────────────────────────────────────────────

class _MealsLoading extends StatelessWidget {
  const _MealsLoading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: List.generate(
          4,
          (i) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: const LoadingShimmer(height: 64),
          ),
        ),
      ),
    );
  }
}
