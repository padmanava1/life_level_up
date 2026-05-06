import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/xp_engine.dart';
import '../../../shared/widgets/app_card.dart';

class XpBar extends StatelessWidget {
  final int totalXp;
  final int currentLevel;

  const XpBar({super.key, required this.totalXp, required this.currentLevel});

  @override
  Widget build(BuildContext context) {
    final nextXp = XpEngine.xpNeededForNextLevel(currentLevel);
    final prevXp = XpEngine.xpNeededForLevel(currentLevel);
    final progress = nextXp == null
        ? 1.0
        : ((totalXp - prevXp) / (nextXp - prevXp)).clamp(0.0, 1.0);

    return RepaintBoundary(
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _LevelBadge(level: currentLevel),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$totalXp XP',
                        style: AppTextStyles.titleMedium,
                      ),
                      Text(
                        XpEngine.levelName(currentLevel),
                        style: AppTextStyles.bodyMedium,
                      ),
                    ],
                  ),
                ),
                if (nextXp != null)
                  Text(
                    '$nextXp XP',
                    style: AppTextStyles.labelSmall,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeInOutCubic,
              builder: (context, val, _) => ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.xs),
                child: LinearProgressIndicator(
                  value: val,
                  minHeight: 6,
                  backgroundColor: AppColors.surfaceAlt,
                  valueColor: const AlwaysStoppedAnimation(AppColors.dashboard),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelBadge extends StatelessWidget {
  final int level;

  const _LevelBadge({required this.level});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.dashboard,
        borderRadius: BorderRadius.circular(AppSpacing.sm),
      ),
      child: Text(
        'L$level',
        style: AppTextStyles.labelSmall.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
