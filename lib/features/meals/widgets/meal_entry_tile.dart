import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/meal_entry.dart';
import '../../../shared/widgets/app_card.dart';

class MealEntryTile extends StatelessWidget {
  final MealEntry meal;
  final VoidCallback onDelete;

  const MealEntryTile({super.key, required this.meal, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final hasMacros =
        meal.proteinG > 0 || meal.carbsG > 0 || meal.fatG > 0 || meal.calories > 0;

    final tile = AppCard(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(meal.name, style: AppTextStyles.titleMedium),
          if (hasMacros) ...[
            const SizedBox(height: 2),
            Text(
              _macroLine(),
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
            ),
          ],
          if (meal.isHomemade || meal.isJunk) ...[
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                if (meal.isHomemade) _Tag(label: '🏠 Homemade'),
                if (meal.isHomemade && meal.isJunk)
                  const SizedBox(width: AppSpacing.xs),
                if (meal.isJunk) _Tag(label: '🍔 Junk food'),
              ],
            ),
          ],
        ],
      ),
    );

    return Dismissible(
      key: Key('meal_${meal.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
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

  String _macroLine() {
    final parts = <String>[];
    if (meal.proteinG > 0) parts.add('${meal.proteinG}g protein');
    if (meal.carbsG > 0) parts.add('${meal.carbsG}g carbs');
    if (meal.calories > 0) parts.add('${meal.calories} kcal');
    return parts.join(' · ');
  }
}

class _Tag extends StatelessWidget {
  final String label;
  const _Tag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppSpacing.xs),
      ),
      child: Text(label, style: AppTextStyles.labelSmall),
    );
  }
}
