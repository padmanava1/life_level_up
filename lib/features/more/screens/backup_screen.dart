import 'package:flutter/material.dart';
import '../../../core/services/backup_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_scaffold.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  String? _lastExported;
  bool _exporting = false;
  bool _importing = false;

  @override
  void initState() {
    super.initState();
    BackupService.instance.lastExportedLabel().then((v) {
      if (mounted) setState(() => _lastExported = v);
    });
  }

  Future<void> _export() async {
    setState(() => _exporting = true);
    try {
      await BackupService.instance.export();
      final label = await BackupService.instance.lastExportedLabel();
      if (mounted) setState(() => _lastExported = label);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _import() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Replace all data?', style: AppTextStyles.titleMedium),
        content: Text(
          'This will permanently replace ALL current data '
          '(habits, meals, XP, streaks, grocery lists) '
          'with the contents of the backup file.\n\n'
          'This action cannot be undone.',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Restore', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _importing = true);
    try {
      final ok = await BackupService.instance.importFromPicker();
      if (!mounted) return;
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Data restored. Restart the app for changes to take full effect.'),
            duration: Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Restore failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SafeArea(
              bottom: false,
              child: Row(
                children: [
                  const BackButton(color: AppColors.textPrimary),
                  Text('Backup & Restore', style: AppTextStyles.titleLarge),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── Export ────────────────────────────────────────────
            _Section(
              icon: Icons.cloud_upload_outlined,
              iconColor: AppColors.habits,
              title: 'Export Backup',
              description:
                  'Save all your data — habits, meals, XP, streaks, '
                  'grocery lists and workout logs — to a file on your device.',
              steps: const [
                '1. Tap "Export Backup" below',
                '2. Choose where to save: Downloads, Google Drive, WhatsApp, etc.',
                '3. Keep the file safe — you can restore from it anytime',
              ],
              extra: _lastExported != null
                  ? Text(
                      'Last exported: $_lastExported',
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.habits),
                    )
                  : Text(
                      'Never exported',
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.textMuted),
                    ),
              button: FilledButton.icon(
                style:
                    FilledButton.styleFrom(backgroundColor: AppColors.habits),
                onPressed: _exporting ? null : _export,
                icon: _exporting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.upload_rounded),
                label: Text(_exporting ? 'Exporting…' : 'Export Backup'),
              ),
            ),

            const SizedBox(height: AppSpacing.md),
            const Divider(color: AppColors.surfaceAlt),
            const SizedBox(height: AppSpacing.md),

            // ── Import ────────────────────────────────────────────
            _Section(
              icon: Icons.cloud_download_outlined,
              iconColor: AppColors.warning,
              title: 'Restore From Backup',
              description:
                  'Replace all current data with a previously exported backup file.',
              warning:
                  'Warning: This permanently replaces ALL current data. '
                  'This action cannot be undone.',
              steps: const [
                '1. Tap "Choose Backup File" below',
                '2. Navigate to your saved .json backup file',
                '3. Confirm the restore prompt',
                '4. Restart the app after restoring',
              ],
              button: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.warning,
                  side: const BorderSide(color: AppColors.warning),
                ),
                onPressed: _importing ? null : _import,
                icon: _importing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: AppColors.warning))
                    : const Icon(Icons.folder_open_rounded),
                label:
                    Text(_importing ? 'Restoring…' : 'Choose Backup File'),
              ),
            ),

            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;
  final String? warning;
  final List<String> steps;
  final Widget? extra;
  final Widget button;

  const _Section({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
    this.warning,
    required this.steps,
    this.extra,
    required this.button,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.md),
        border: Border.all(color: AppColors.surfaceAlt),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(width: AppSpacing.sm),
            Text(title, style: AppTextStyles.titleMedium),
          ]),
          const SizedBox(height: AppSpacing.sm),
          Text(description, style: AppTextStyles.bodyMedium),
          if (warning != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.warning.withOpacity(0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.warning_amber_rounded,
                      color: AppColors.warning, size: 16),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(warning!,
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.warning)),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          ...steps.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(s,
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.textSecondary)),
              )),
          if (extra != null) ...[
            const SizedBox(height: AppSpacing.sm),
            extra!,
          ],
          const SizedBox(height: AppSpacing.md),
          SizedBox(width: double.infinity, child: button),
        ],
      ),
    );
  }
}
