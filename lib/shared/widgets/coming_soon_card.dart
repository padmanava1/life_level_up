import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_scaffold.dart';

class ComingSoonCard extends StatelessWidget {
  final String moduleName;
  final IconData icon;

  const ComingSoonCard({super.key, required this.moduleName, required this.icon});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.accent, size: 56),
            const SizedBox(height: AppSpacing.md),
            Text(moduleName, style: AppTextStyles.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Coming in Phase 2',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
