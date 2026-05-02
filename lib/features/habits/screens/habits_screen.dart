import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/habit_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../providers/habits_provider.dart';
import '../widgets/date_strip.dart';
import '../widgets/day_completion_ring.dart';
import '../widgets/habit_tile.dart';

const double _shimmerTileHeight = 72.0;

class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitsNotifierProvider);

    return AppScaffold(
      body: habitsAsync.when(
        loading: () => const _HabitsLoading(),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (state) => Column(
          children: [
            _HabitsHeader(
              completionPercent: state.completionPercent,
              completedCount: state.completedCount,
              totalCount: state.entries.length,
              isToday: state.isToday,
              selectedDateKey: state.selectedDateKey,
            ),
            DateStrip(
              selectedDateKey: state.selectedDateKey,
              onDateSelected: (key) =>
                  ref.read(habitsNotifierProvider.notifier).selectDate(key),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                itemCount: state.entries.length,
                separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, i) {
                  final entry = state.entries[i];
                  final def = HabitConstants.byType(entry.habitType);
                  if (def == null) return const SizedBox.shrink();
                  return HabitTile(
                    entry: entry,
                    definition: def,
                    onToggle: state.isToday
                        ? () => ref
                            .read(habitsNotifierProvider.notifier)
                            .toggleHabit(entry.habitType)
                        : null,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitsHeader extends StatelessWidget {
  final double completionPercent;
  final int completedCount;
  final int totalCount;
  final bool isToday;
  final String selectedDateKey;

  const _HabitsHeader({
    required this.completionPercent,
    required this.completedCount,
    required this.totalCount,
    required this.isToday,
    required this.selectedDateKey,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
        child: Row(
          children: [
            DayCompletionRing(percent: completionPercent),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isToday ? "Today's Habits" : selectedDateKey,
                    style: AppTextStyles.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '$completedCount of $totalCount completed',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitsLoading extends StatelessWidget {
  const _HabitsLoading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: List.generate(
          HabitConstants.habits.length,
          (i) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: const LoadingShimmer(height: _shimmerTileHeight),
          ),
        ),
      ),
    );
  }
}
