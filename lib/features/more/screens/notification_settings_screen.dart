import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/habit_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/loading_shimmer.dart';
import '../providers/notification_settings_provider.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync =
        ref.watch(notificationSettingsNotifierProvider);

    return AppScaffold(
      body: Column(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xs, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
              child: Row(
                children: [
                  const BackButton(color: AppColors.textPrimary),
                  Text('Notifications', style: AppTextStyles.titleLarge),
                ],
              ),
            ),
          ),
          Expanded(
            child: settingsAsync.when(
              loading: () => Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: List.generate(
                    10,
                    (i) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: const LoadingShimmer(height: 56),
                    ),
                  ),
                ),
              ),
              error: (e, _) =>
                  Center(child: Text('Error: $e')),
              data: (settings) => ListView.separated(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                itemCount: settings.length,
                separatorBuilder: (_, __) => const Divider(
                    height: 1, color: AppColors.surfaceAlt),
                itemBuilder: (context, i) {
                  final s = settings[i];
                  final def = HabitConstants.byType(s.habitType)!;
                  final timeLabel =
                      '${s.time.hour.toString().padLeft(2, '0')}:${s.time.minute.toString().padLeft(2, '0')}';

                  return ListTile(
                    leading:
                        Icon(def.icon, color: AppColors.accent, size: 22),
                    title: Text(def.label,
                        style: AppTextStyles.bodyLarge),
                    subtitle: s.enabled
                        ? Text(timeLabel,
                            style: AppTextStyles.bodyMedium
                                .copyWith(color: AppColors.accent))
                        : null,
                    trailing: Switch(
                      value: s.enabled,
                      activeColor: AppColors.accent,
                      onChanged: (_) => ref
                          .read(notificationSettingsNotifierProvider
                              .notifier)
                          .toggleHabit(s.habitType),
                    ),
                    onTap: s.enabled
                        ? () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: s.time,
                            );
                            if (picked != null && context.mounted) {
                              await ref
                                  .read(notificationSettingsNotifierProvider
                                      .notifier)
                                  .setTime(s.habitType, picked);
                            }
                          }
                        : null,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
