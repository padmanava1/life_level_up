import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/grocery_item.dart';

class GroceryItemTile extends StatelessWidget {
  final GroceryItem item;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const GroceryItemTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onDelete,
  });

  static const _categoryEmoji = {
    'protein':    '🥩',
    'staples':    '🌾',
    'vegetables': '🥦',
    'fruits':     '🍎',
    'nuts':       '🥜',
  };

  static const _categoryColor = {
    'protein':    Color(0xFFFF9500),
    'staples':    Color(0xFFFFCC00),
    'vegetables': Color(0xFF34C759),
    'fruits':     Color(0xFFFF3B30),
    'nuts':       Color(0xFF8B6914),
  };

  @override
  Widget build(BuildContext context) {
    final emoji = _categoryEmoji[item.category] ?? '🛒';
    final color = _categoryColor[item.category] ?? AppColors.textMuted;
    final isDone = item.isDone;

    return Dismissible(
      key: Key('grocery_${item.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.md),
        color: AppColors.error,
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: InkWell(
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
          child: Row(
            children: [
              // Category icon
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(emoji, style: const TextStyle(fontSize: 16)),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: isDone
                            ? AppColors.textMuted
                            : AppColors.textPrimary,
                        decoration:
                            isDone ? TextDecoration.lineThrough : null,
                        decorationColor: AppColors.textMuted,
                      ),
                    ),
                    if (item.quantity != null && item.quantity!.isNotEmpty)
                      Text(
                        item.quantity!,
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.textMuted),
                      ),
                  ],
                ),
              ),
              Checkbox(
                value: isDone,
                onChanged: (_) => onToggle(),
                activeColor: AppColors.accent,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
