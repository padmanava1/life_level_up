import 'package:flutter/material.dart';
import '../../../core/constants/health_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

class HealthGoalCard extends StatefulWidget {
  final HealthGoal goal;
  const HealthGoalCard({super.key, required this.goal});

  @override
  State<HealthGoalCard> createState() => _HealthGoalCardState();
}

class _HealthGoalCardState extends State<HealthGoalCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final goal = widget.goal;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.md),
        border: Border(
          left: BorderSide(color: goal.color, width: 3),
        ),
      ),
      child: InkWell(
        onTap: () => setState(() => _expanded = !_expanded),
        borderRadius: BorderRadius.circular(AppSpacing.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header row ──────────────────────────────────────
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: goal.color.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(goal.icon, color: goal.color, size: 22),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(goal.title, style: AppTextStyles.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          goal.tip,
                          style: AppTextStyles.bodyMedium
                              .copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                ],
              ),

              // ── Food / exercise chips ────────────────────────────
              const SizedBox(height: AppSpacing.sm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: goal.chips
                      .map((chip) => _Chip(chip: chip, color: goal.color))
                      .toList(),
                ),
              ),

              // ── Expanded detail ──────────────────────────────────
              if (_expanded) ...[
                const SizedBox(height: AppSpacing.sm),
                const Divider(color: AppColors.surfaceAlt, height: 1),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  goal.detail,
                  style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary, height: 1.6),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final HealthChip chip;
  final Color color;
  const _Chip({required this.chip, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: AppSpacing.xs),
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(chip.emoji, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 4),
          Text(
            chip.label,
            style: AppTextStyles.labelSmall.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
