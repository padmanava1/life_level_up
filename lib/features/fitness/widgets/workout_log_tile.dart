import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/workout_log.dart';
import '../../../shared/widgets/app_card.dart';

class WorkoutLogTile extends StatelessWidget {
  final WorkoutLog log;
  final VoidCallback? onDelete; // null = read-only (past week)

  const WorkoutLogTile({super.key, required this.log, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final subtitle = log.isCardio
        ? '${log.durationMinutes} min'
        : '${log.sets} sets × ${log.reps} reps';

    final tile = AppCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.fitness.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppSpacing.sm),
            ),
            child: Icon(
              log.isCardio ? Icons.directions_run_rounded : Icons.fitness_center_rounded,
              color: AppColors.fitness,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(log.exerciseName, style: AppTextStyles.titleMedium),
                Text(
                  subtitle,
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (onDelete == null) return tile;

    return Dismissible(
      key: Key('workout_${log.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete!(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(AppSpacing.md),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: tile,
    );
  }
}
