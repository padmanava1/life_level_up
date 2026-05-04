import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/route_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_scaffold.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.background,
            pinned: true,
            expandedHeight: 0,
            elevation: 0,
            title: Text('More', style: AppTextStyles.titleLarge),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.md),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _MoreTile(
                  icon: Icons.calendar_today_rounded,
                  label: 'Daily Planner',
                  onTap: () => context.push(RouteConstants.planner),
                ),
                const SizedBox(height: AppSpacing.sm),
                _MoreTile(
                  icon: Icons.notifications_outlined,
                  label: 'Notification Settings',
                  onTap: () => context.push(RouteConstants.notifications),
                ),
                const SizedBox(height: AppSpacing.sm),
                _MoreTile(
                  icon: Icons.shopping_cart_outlined,
                  label: 'Grocery List',
                  onTap: () => context.push(RouteConstants.grocery),
                ),
                const SizedBox(height: AppSpacing.lg),
                Padding(
                  padding:
                      const EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.sm),
                  child: Text(
                    'COMING SOON',
                    style: AppTextStyles.labelSmall
                        .copyWith(color: AppColors.textMuted),
                  ),
                ),
                _MoreTile(
                  icon: Icons.restaurant_menu_rounded,
                  label: 'Meals & Nutrition',
                  isComingSoon: true,
                ),
                const SizedBox(height: AppSpacing.sm),
                _MoreTile(
                  icon: Icons.bar_chart_rounded,
                  label: 'Stats & Analytics',
                  onTap: () => context.push(RouteConstants.stats),
                ),
                const SizedBox(height: AppSpacing.sm),
                _MoreTile(
                  icon: Icons.emoji_events_outlined,
                  label: 'Rewards',
                  onTap: () => context.push(RouteConstants.rewards),
                ),
                const SizedBox(height: AppSpacing.xxl),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isComingSoon;

  const _MoreTile({
    required this.icon,
    required this.label,
    this.onTap,
    this.isComingSoon = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Icon(icon,
                  color: isComingSoon
                      ? AppColors.textMuted
                      : AppColors.accent,
                  size: 22),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: isComingSoon
                        ? AppColors.textMuted
                        : AppColors.textPrimary,
                  ),
                ),
              ),
              if (!isComingSoon)
                const Icon(Icons.chevron_right_rounded,
                    color: AppColors.textMuted, size: 20),
              if (isComingSoon)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius:
                        BorderRadius.circular(AppSpacing.xs),
                  ),
                  child: Text('Soon',
                      style: AppTextStyles.labelSmall
                          .copyWith(color: AppColors.textMuted)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
