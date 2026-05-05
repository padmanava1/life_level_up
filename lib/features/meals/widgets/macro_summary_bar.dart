import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

class MacroSummaryBar extends StatelessWidget {
  final int proteinG;
  final int carbsG;
  final int fatG;
  final int calories;
  final int? proteinTarget;
  final int? caloriesTarget;
  final VoidCallback? onEditTargets;

  const MacroSummaryBar({
    super.key,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.calories,
    this.proteinTarget,
    this.caloriesTarget,
    this.onEditTargets,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Row(
        children: [
          _MacroChip(
            label: proteinTarget != null
                ? '🥩 $proteinG/$proteinTarget g'
                : '🥩 ${proteinG}g',
            sublabel: 'protein',
          ),
          const SizedBox(width: AppSpacing.sm),
          _MacroChip(label: '🍞 ${carbsG}g', sublabel: 'carbs'),
          const SizedBox(width: AppSpacing.sm),
          _MacroChip(label: '🧈 ${fatG}g', sublabel: 'fat'),
          const SizedBox(width: AppSpacing.sm),
          _MacroChip(
            label: caloriesTarget != null
                ? '🔥 $calories/$caloriesTarget'
                : '🔥 $calories',
            sublabel: 'kcal',
          ),
          if (onEditTargets != null) ...[
            const SizedBox(width: AppSpacing.xs),
            GestureDetector(
              onTap: onEditTargets,
              child: const Icon(
                Icons.tune_rounded,
                size: 18,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MacroChip extends StatelessWidget {
  final String label;
  final String sublabel;
  const _MacroChip({required this.label, required this.sublabel});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.xs, horizontal: AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(AppSpacing.sm),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(label,
                style: AppTextStyles.labelSmall
                    .copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center),
            Text(sublabel,
                style: AppTextStyles.labelSmall
                    .copyWith(color: AppColors.textMuted),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
