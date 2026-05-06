import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/habit_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/models/habit_entry.dart';
import '../../../shared/widgets/app_card.dart';

class HabitTile extends StatefulWidget {
  final HabitEntry entry;
  final HabitDefinition definition;
  final VoidCallback? onToggle; // null = read-only

  const HabitTile({
    super.key,
    required this.entry,
    required this.definition,
    this.onToggle,
  });

  @override
  State<HabitTile> createState() => _HabitTileState();
}

class _HabitTileState extends State<HabitTile> {
  bool _showXpBadge = false;

  void _handleToggle() {
    if (widget.onToggle == null) return;
    HapticFeedback.lightImpact();
    if (!widget.entry.isDone) {
      setState(() => _showXpBadge = true);
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) setState(() => _showXpBadge = false);
      });
    }
    widget.onToggle!();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: _handleToggle,
          child: AppCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                _HabitIcon(
                  icon: widget.definition.icon,
                  isDone: widget.entry.isDone,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.definition.label,
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: widget.entry.isDone
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        '+${widget.definition.xp} XP',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.habits,
                        ),
                      ),
                    ],
                  ),
                ),
                _HabitCheckbox(isDone: widget.entry.isDone),
              ],
            ),
          ),
        ),
        if (_showXpBadge)
          Positioned(
            right: 48,
            top: -8,
            child: Text(
              '+${widget.definition.xp} XP',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.habits,
                fontWeight: FontWeight.w700,
              ),
            )
                .animate()
                .fadeIn(duration: 150.ms)
                .slideY(begin: 0, end: -1.5, duration: 800.ms, curve: Curves.easeOut)
                .fadeOut(delay: 500.ms, duration: 300.ms),
          ),
      ],
    );
  }
}

class _HabitIcon extends StatelessWidget {
  final IconData icon;
  final bool isDone;

  const _HabitIcon({required this.icon, required this.isDone});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isDone
            ? AppColors.habits.withValues(alpha: 0.15)
            : AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        color: isDone ? AppColors.habits : AppColors.textMuted,
        size: 20,
      ),
    );
  }
}

class _HabitCheckbox extends StatelessWidget {
  final bool isDone;

  const _HabitCheckbox({required this.isDone});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: isDone ? AppColors.habits : Colors.transparent,
        border: Border.all(
          color: isDone ? AppColors.habits : AppColors.textMuted,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: isDone
          ? const Icon(Icons.check, color: Colors.white, size: 18)
          : null,
    );
  }
}
