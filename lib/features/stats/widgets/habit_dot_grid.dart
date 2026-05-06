import 'package:flutter/material.dart';
import '../../../core/constants/habit_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class HabitDotGrid extends StatelessWidget {
  final List<({String dateKey, String habitType, bool isDone})> habitHistory;
  final List<String> dateKeys;
  final bool isThirtyDay;

  const HabitDotGrid({
    super.key,
    required this.habitHistory,
    required this.dateKeys,
    required this.isThirtyDay,
  });

  @override
  Widget build(BuildContext context) {
    final lookup = <String, bool>{};
    for (final e in habitHistory) {
      lookup['${e.habitType}_${e.dateKey}'] = e.isDone;
    }

    const labelWidth = 90.0;
    const gap = 6.0;
    const dotSpacingThirty = 2.0;
    const dotSpacingSeven = 4.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final dotSpacing = isThirtyDay ? dotSpacingThirty : dotSpacingSeven;
        final n = dateKeys.length;
        final available = constraints.maxWidth - labelWidth - gap;
        final dotSize =
            ((available - (n - 1) * dotSpacing) / n).clamp(6.0, 28.0);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Column headers — 7-day only
            if (!isThirtyDay) ...[
              Row(
                children: [
                  const SizedBox(width: labelWidth + gap),
                  ...dateKeys.asMap().entries.map((entry) {
                    final date = DateTime.parse(entry.value);
                    const abbr = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                    return Padding(
                      padding: EdgeInsets.only(
                        right: entry.key < dateKeys.length - 1
                            ? dotSpacing
                            : 0,
                      ),
                      child: SizedBox(
                        width: dotSize,
                        child: Center(
                          child: Text(
                            abbr[date.weekday - 1],
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.textMuted,
                              fontSize: 9,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 6),
            ],
            // One row per habit
            ...HabitConstants.habits.map((habit) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: labelWidth,
                      child: Text(
                        habit.label,
                        style: AppTextStyles.labelSmall
                            .copyWith(color: AppColors.textSecondary),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    SizedBox(width: gap),
                    ...dateKeys.asMap().entries.map((entry) {
                      final isDone =
                          lookup['${habit.type}_${entry.value}'] ?? false;
                      return Padding(
                        padding: EdgeInsets.only(
                          right: entry.key < dateKeys.length - 1
                              ? dotSpacing
                              : 0,
                        ),
                        child: Container(
                          width: dotSize,
                          height: dotSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isDone
                                ? AppColors.planner
                                : const Color(0x00000000),
                            border: isDone
                                ? null
                                : Border.all(
                                    color: AppColors.surfaceAlt,
                                    width: 1.5,
                                  ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              );
            }),
          ],
        );
      },
    );
  }
}
