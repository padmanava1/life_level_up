import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../providers/stats_provider.dart';
import '../widgets/habit_dot_grid.dart';
import '../widgets/protein_bar_chart.dart';
import '../widgets/stat_card.dart';
import '../widgets/workout_bar_chart.dart';
import '../widgets/xp_bar_chart.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _thirtyDay = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync =
        ref.watch(statsNotifierProvider(isThirtyDay: _thirtyDay));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(color: AppColors.textPrimary),
        title: Text('Stats & Analytics', style: AppTextStyles.titleLarge),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.planner,
          labelColor: AppColors.planner,
          unselectedLabelColor: AppColors.textMuted,
          labelStyle: AppTextStyles.labelSmall,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Habits'),
            Tab(text: 'Fitness'),
            Tab(text: 'Nutrition'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Range toggle
          Container(
            color: AppColors.background,
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.sm,
              horizontal: AppSpacing.md,
            ),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('7 Days')),
                ButtonSegment(value: true, label: Text('30 Days')),
              ],
              selected: {_thirtyDay},
              onSelectionChanged: (Set<bool> s) =>
                  setState(() => _thirtyDay = s.first),
            ),
          ),
          Expanded(
            child: statsAsync.when(
              loading: () => const _StatsLoading(),
              error: (e, _) => Center(
                child: Text(
                  'Error loading stats',
                  style: AppTextStyles.bodyMedium,
                ),
              ),
              data: (state) => TabBarView(
                controller: _tabController,
                children: [
                  _OverviewTab(state: state, isThirtyDay: _thirtyDay),
                  _HabitsTab(state: state, isThirtyDay: _thirtyDay),
                  _FitnessTab(state: state, isThirtyDay: _thirtyDay),
                  _NutritionTab(state: state, isThirtyDay: _thirtyDay),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Overview ─────────────────────────────────────────────────────────────────

class _OverviewTab extends StatelessWidget {
  final StatsState state;
  final bool isThirtyDay;

  const _OverviewTab({required this.state, required this.isThirtyDay});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Current Streak',
                  value: '${state.currentStreak}d',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: StatCard(
                  label: 'Longest Streak',
                  value: '${state.longestStreak}d',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: StatCard(
                  label: 'Level',
                  value: '${state.currentLevel}',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text('XP Earned', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          XpBarChart(data: state.xpPerDay, isThirtyDay: isThirtyDay),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

// ── Habits ────────────────────────────────────────────────────────────────────

class _HabitsTab extends StatelessWidget {
  final StatsState state;
  final bool isThirtyDay;

  const _HabitsTab({required this.state, required this.isThirtyDay});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatCard(
            label: 'Avg Completion',
            value: '${state.overallCompletionPercent.round()}%',
            subtext: isThirtyDay ? 'this month' : 'this week',
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Daily Habits', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          HabitDotGrid(
            habitHistory: state.habitHistory,
            dateKeys: state.dateKeys,
            isThirtyDay: isThirtyDay,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

// ── Fitness ───────────────────────────────────────────────────────────────────

class _FitnessTab extends StatelessWidget {
  final StatsState state;
  final bool isThirtyDay;

  const _FitnessTab({required this.state, required this.isThirtyDay});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatCard(
            label: 'Workouts',
            value: '${state.totalWorkouts}',
            subtext: isThirtyDay ? 'this month' : 'this week',
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Workouts Per Day', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          WorkoutBarChart(
            data: state.workoutsPerDay,
            isThirtyDay: isThirtyDay,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

// ── Nutrition ─────────────────────────────────────────────────────────────────

class _NutritionTab extends StatelessWidget {
  final StatsState state;
  final bool isThirtyDay;

  const _NutritionTab({required this.state, required this.isThirtyDay});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Avg Protein',
                  value: '${state.avgDailyProteinG.round()}g',
                  subtext: 'per day',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: StatCard(
                  label: 'Homemade',
                  value: '${state.totalHomemade}',
                  subtext: 'meals',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Protein Per Day', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          ProteinBarChart(
            data: state.proteinPerDay,
            isThirtyDay: isThirtyDay,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

// ── Loading ───────────────────────────────────────────────────────────────────

class _StatsLoading extends StatelessWidget {
  const _StatsLoading();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: List.generate(
          4,
          (i) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: LoadingShimmer(height: i == 0 ? 80 : 180),
          ),
        ),
      ),
    );
  }
}
