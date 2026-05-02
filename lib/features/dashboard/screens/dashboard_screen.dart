import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/habit_summary_card.dart';
import '../widgets/quote_card.dart';
import '../widgets/score_ring.dart';
import '../widgets/streak_card.dart';
import '../widgets/xp_bar.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashAsync = ref.watch(dashboardNotifierProvider);

    return AppScaffold(
      body: dashAsync.when(
        loading: () => const _DashboardLoading(),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (state) => CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: AppColors.background,
              pinned: true,
              expandedHeight: 0,
              title: _GreetingTitle(name: state.profile?.name ?? 'there'),
              elevation: 0,
            ),
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.md),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Center(
                    child: ScoreRing(percent: state.scorePercent / 100),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  XpBar(totalXp: state.totalXp, currentLevel: state.currentLevel),
                  const SizedBox(height: AppSpacing.sm),
                  StreakCard(
                    currentStreak: state.currentStreak,
                    longestStreak: state.longestStreak,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  HabitSummaryCard(habits: state.todayHabits),
                  const SizedBox(height: AppSpacing.sm),
                  QuoteCard(quote: state.quote),
                  const SizedBox(height: AppSpacing.xxl),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GreetingTitle extends StatelessWidget {
  final String name;

  const _GreetingTitle({required this.name});

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';

    return Text(
      '$greeting, $name',
      style: AppTextStyles.titleLarge.copyWith(color: AppColors.textPrimary),
    );
  }
}

class _DashboardLoading extends StatelessWidget {
  const _DashboardLoading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          const LoadingShimmer(height: 160, width: 160, borderRadius: 80),
          const SizedBox(height: AppSpacing.md),
          const LoadingShimmer(height: 80),
          const SizedBox(height: AppSpacing.sm),
          const LoadingShimmer(height: 72),
          const SizedBox(height: AppSpacing.sm),
          const LoadingShimmer(height: 220),
        ],
      ),
    );
  }
}
