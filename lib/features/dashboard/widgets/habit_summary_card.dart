import 'package:flutter/material.dart';
import '../../../core/constants/habit_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/habit_entry.dart';
import '../../../shared/widgets/app_card.dart';

class HabitSummaryCard extends StatelessWidget {
  final List<HabitEntry> habits;

  const HabitSummaryCard({super.key, required this.habits});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Today's Habits", style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          ...HabitConstants.habits.map((def) {
            final entry = habits.where((e) => e.habitType == def.type).firstOrNull;
            final isDone = entry?.isDone ?? false;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                children: [
                  Icon(
                    def.icon,
                    size: 16,
                    color: isDone ? AppColors.dashboard : AppColors.textMuted,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      def.label,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: isDone ? AppColors.textPrimary : AppColors.textSecondary,
                      ),
                    ),
                  ),
                  if (isDone)
                    const Icon(Icons.check_circle, size: 14, color: AppColors.success),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
