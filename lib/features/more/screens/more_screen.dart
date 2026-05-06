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
                  icon: Icons.cloud_done_outlined,
                  label: 'Backup & Restore',
                  onTap: () => context.push(RouteConstants.backup),
                ),
                const SizedBox(height: AppSpacing.sm),
                _MoreTile(
                  icon: Icons.shopping_cart_outlined,
                  label: 'Grocery List',
                  onTap: () => context.push(RouteConstants.grocery),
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

  const _MoreTile({
    required this.icon,
    required this.label,
    this.onTap,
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
              Icon(icon, color: AppColors.planner, size: 22),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.bodyLarge
                      .copyWith(color: AppColors.textPrimary),
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textMuted, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
