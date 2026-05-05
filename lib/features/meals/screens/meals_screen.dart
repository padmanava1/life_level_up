import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import '../widgets/macro_summary_bar.dart';
import '../widgets/meal_entry_tile.dart';
import '../widgets/water_tracker_row.dart';
import '../widgets/weekly_meal_plan_card.dart';

class MealsScreen extends ConsumerWidget {
  const MealsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mealsAsync = ref.watch(mealsNotifierProvider);

    return AppScaffold(
      body: mealsAsync.when(
        loading: () => const _MealsLoading(),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (state) => _MealsBody(state: state),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: AppColors.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (_) => const AddMealSheet(),
        ),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

class _MealsBody extends ConsumerWidget {
  final MealsState state;
  const _MealsBody({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final targetsAsync = ref.watch(nutritionTargetsProvider);
    final targets = targetsAsync.value;

    void openEditTargets() => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: AppColors.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (_) => const EditTargetsSheet(),
        );

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          backgroundColor: AppColors.background,
          pinned: true,
          expandedHeight: 0,
          elevation: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Meals & Nutrition', style: AppTextStyles.titleLarge),
              Text(
                '${state.todayMeals.length} meal${state.todayMeals.length == 1 ? '' : 's'} today',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.tune_rounded, size: 20),
              color: AppColors.textSecondary,
              tooltip: 'Edit targets',
              onPressed: openEditTargets,
            ),
          ],
        ),
        if (state.hasMacros)
          SliverToBoxAdapter(
            child: MacroSummaryBar(
              proteinG: state.totalProteinG,
              carbsG: state.totalCarbsG,
              fatG: state.totalFatG,
              calories: state.totalCalories,
              proteinTarget: targets?.proteinG,
              caloriesTarget: targets?.caloriesTarget,
              onEditTargets: openEditTargets,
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
