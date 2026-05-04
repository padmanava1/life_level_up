import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/reward_item.dart';

class RewardItemTile extends StatelessWidget {
  final RewardItem item;
  final int totalXp;
  final VoidCallback onRedeem;
  final VoidCallback onDelete;

  const RewardItemTile({
    super.key,
    required this.item,
    required this.totalXp,
    required this.onRedeem,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final canRedeem = !item.isRedeemed && totalXp >= item.costXp;

    return Dismissible(
      key: Key('reward_${item.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.md),
        color: AppColors.error,
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          children: [
            Icon(
              item.isRedeemed
                  ? Icons.check_circle_rounded
                  : Icons.star_rounded,
              color: item.isRedeemed ? Colors.green : AppColors.accent,
              size: 22,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: AppTextStyles.bodyLarge),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(AppSpacing.xs),
                    ),
                    child: Text(
                      '${item.costXp} XP',
                      style: AppTextStyles.labelSmall
                          .copyWith(color: AppColors.textMuted),
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: canRedeem ? onRedeem : null,
              child: Text(
                item.isRedeemed ? 'Redeemed' : 'Redeem',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: canRedeem ? AppColors.accent : AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
