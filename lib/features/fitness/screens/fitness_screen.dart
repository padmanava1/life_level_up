import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../providers/fitness_provider.dart';
import '../widgets/add_workout_sheet.dart';
import '../widgets/today_plan_card.dart';
import '../widgets/workout_log_tile.dart';

class FitnessScreen extends ConsumerWidget {
  const FitnessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fitnessAsync = ref.watch(fitnessNotifierProvider);

    return AppScaffold(
      body: fitnessAsync.when(
        loading: () => const _FitnessLoading(),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (state) => _FitnessBody(state: state),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.fitness,
        foregroundColor: Colors.white,
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: AppColors.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (_) => const AddWorkoutSheet(),
        ),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

class _FitnessBody extends ConsumerStatefulWidget {
  final FitnessState state;
  const _FitnessBody({required this.state});

  @override
  ConsumerState<_FitnessBody> createState() => _FitnessBodyState();
}

class _FitnessBodyState extends ConsumerState<_FitnessBody> {
  bool _showPastWeek = false;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final pastTotal = state.pastWeekLogs.values
        .fold(0, (sum, logs) => sum + logs.length);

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
              Text('Fitness', style: AppTextStyles.titleLarge),
              Text(
                '${state.todayCount} exercise${state.todayCount == 1 ? '' : 's'} today',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
          sliver: const SliverToBoxAdapter(child: TodayPlanCard()),
        ),
        if (state.todayLogs.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                'No exercises logged yet.\nTap + to add.',
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.md),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: WorkoutLogTile(
                    log: state.todayLogs[i],
                    onDelete: () async {
                      await ref
                          .read(fitnessNotifierProvider.notifier)
                          .deleteWorkout(state.todayLogs[i].id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Exercise deleted')),
                        );
                      }
                    },
                  ),
                ),
                childCount: state.todayLogs.length,
              ),
            ),
          ),
        if (state.pastWeekLogs.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: TextButton.icon(
                onPressed: () =>
                    setState(() => _showPastWeek = !_showPastWeek),
                icon: Icon(_showPastWeek
                    ? Icons.expand_less
                    : Icons.expand_more),
                label: Text(
                    'Past 7 Days ($pastTotal logged)'),
              ),
            ),
          ),
        if (_showPastWeek && state.pastWeekLogs.isNotEmpty)
          SliverPadding(
            padding:
                const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                for (final entry in state.pastWeekLogs.entries) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm),
                    child: Text(
                      entry.key,
                      style: AppTextStyles.labelSmall
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                  for (final log in entry.value)
                    Padding(
                      padding:
                          const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: WorkoutLogTile(log: log),
                    ),
                ],
              ]),
            ),
          ),
        const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.xxl + 72)),
      ],
    );
  }
}

class _FitnessLoading extends StatelessWidget {
  const _FitnessLoading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: List.generate(
          3,
          (i) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: const LoadingShimmer(height: 72),
          ),
        ),
      ),
    );
  }
}
