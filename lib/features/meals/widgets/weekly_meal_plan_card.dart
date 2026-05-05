import 'package:flutter/material.dart';
import '../../../core/constants/meal_plan_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_card.dart';

class WeeklyMealPlanCard extends StatefulWidget {
  const WeeklyMealPlanCard({super.key});

  @override
  State<WeeklyMealPlanCard> createState() => _WeeklyMealPlanCardState();
}

class _WeeklyMealPlanCardState extends State<WeeklyMealPlanCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final todayIndex = DateTime.now().weekday - 1; // 0=Mon … 6=Sun

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(AppSpacing.sm),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Row(
              children: [
                Text("This Week's Meal Plan",
                    style: AppTextStyles.titleMedium),
                const Spacer(),
                Icon(
                  _expanded
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
          if (_expanded) ...[
            const SizedBox(height: AppSpacing.sm),
            const Divider(height: 1, color: AppColors.surfaceAlt),
            const SizedBox(height: AppSpacing.sm),
            ...List.generate(
              MealPlanConstants.weekly.length,
              (i) => _DayPlanRow(
                plan: MealPlanConstants.weekly[i],
                isToday: i == todayIndex,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DayPlanRow extends StatelessWidget {
  final DayMealPlan plan;
  final bool isToday;
  const _DayPlanRow({required this.plan, required this.isToday});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: isToday
              ? AppColors.accent.withValues(alpha: 0.08)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.sm),
          border: isToday
              ? Border.all(color: AppColors.accent.withValues(alpha: 0.3))
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  plan.dayName.toUpperCase(),
                  style: AppTextStyles.labelSmall.copyWith(
                    color: isToday
                        ? AppColors.accent
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (isToday) ...[
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '← today',
                    style: AppTextStyles.labelSmall
                        .copyWith(color: AppColors.accent),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            _MealRow(emoji: '🌅', label: 'Breakfast', value: plan.breakfast),
            _MealRow(emoji: '🍵', label: 'Snack',     value: plan.midSnack),
            _MealRow(emoji: '☀️', label: 'Lunch',     value: plan.lunch),
            _MealRow(emoji: '🌆', label: 'Evening',   value: plan.eveningSnack),
            _MealRow(emoji: '🌙', label: 'Dinner',    value: plan.dinner),
          ],
        ),
      ),
    );
  }
}

class _MealRow extends StatelessWidget {
  final String emoji;
  final String label;
  final String value;
  const _MealRow(
      {required this.emoji, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$emoji ', style: const TextStyle(fontSize: 12)),
          Text('$label: ',
              style: AppTextStyles.labelSmall
                  .copyWith(color: AppColors.textSecondary)),
          Expanded(
            child: Text(value,
                style: AppTextStyles.labelSmall
                    .copyWith(color: AppColors.textPrimary)),
          ),
        ],
      ),
    );
  }
}
