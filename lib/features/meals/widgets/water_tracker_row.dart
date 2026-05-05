import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

class WaterTrackerRow extends StatelessWidget {
  final int glasses;
  final int target;
  final ValueChanged<int> onChanged;

  const WaterTrackerRow({
    super.key,
    required this.glasses,
    this.target = 12,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final litres       = (glasses * 0.25).toStringAsFixed(1);
    final targetLitres = (target  * 0.25).toStringAsFixed(1);

    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Row(
        children: [
          const Text('💧', style: TextStyle(fontSize: 20)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              '$glasses / $target glasses  (${litres}L / ${targetLitres}L)',
              style: AppTextStyles.bodyLarge,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.remove_rounded),
            color: glasses > 0 ? AppColors.accent : AppColors.textMuted,
            onPressed: glasses > 0 ? () => onChanged(glasses - 1) : null,
          ),
          IconButton(
            icon: const Icon(Icons.add_rounded),
            color: glasses < target ? AppColors.accent : AppColors.textMuted,
            onPressed:
                glasses < target ? () => onChanged(glasses + 1) : null,
          ),
        ],
      ),
    );
  }
}
