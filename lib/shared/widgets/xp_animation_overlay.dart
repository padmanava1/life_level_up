import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/xp_engine.dart';

// Holds the level number when a level-up occurs. Null means no active event.
final levelUpEventProvider = StateProvider<int?>((ref) => null);

class XpAnimationOverlay extends ConsumerWidget {
  const XpAnimationOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final level = ref.watch(levelUpEventProvider);
    if (level == null) return const SizedBox.shrink();

    return _LevelUpOverlay(
      level: level,
      onComplete: () => ref.read(levelUpEventProvider.notifier).state = null,
    );
  }
}

class _LevelUpOverlay extends StatefulWidget {
  final int level;
  final VoidCallback onComplete;

  const _LevelUpOverlay({required this.level, required this.onComplete});

  @override
  State<_LevelUpOverlay> createState() => _LevelUpOverlayState();
}

class _LevelUpOverlayState extends State<_LevelUpOverlay> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2500), widget.onComplete);
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Container(
          color: Colors.black54,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.emoji_events, color: AppColors.dashboard, size: 80)
                    .animate()
                    .scale(begin: const Offset(0, 0), end: const Offset(1, 1), duration: 400.ms, curve: Curves.elasticOut)
                    .then()
                    .shake(duration: 300.ms),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Level ${widget.level} Unlocked!',
                  style: AppTextStyles.displayLarge.copyWith(color: AppColors.dashboard),
                )
                    .animate(delay: 300.ms)
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.3, end: 0),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  XpEngine.levelName(widget.level),
                  style: AppTextStyles.titleLarge.copyWith(color: AppColors.textSecondary),
                )
                    .animate(delay: 500.ms)
                    .fadeIn(duration: 300.ms),
              ],
            ),
          ),
        )
            .animate()
            .fadeIn(duration: 300.ms)
            .then(delay: 1800.ms)
            .fadeOut(duration: 400.ms),
      ),
    );
  }
}
