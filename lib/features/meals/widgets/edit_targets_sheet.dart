import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../providers/nutrition_targets_provider.dart';

class EditTargetsSheet extends ConsumerStatefulWidget {
  const EditTargetsSheet({super.key});

  @override
  ConsumerState<EditTargetsSheet> createState() => _EditTargetsSheetState();
}

class _EditTargetsSheetState extends ConsumerState<EditTargetsSheet> {
  late TextEditingController _caloriesCtrl;
  late TextEditingController _proteinCtrl;
  late TextEditingController _waterCtrl;

  @override
  void initState() {
    super.initState();
    final t = ref.read(nutritionTargetsProvider).value;
    _caloriesCtrl = TextEditingController(text: '${t?.caloriesTarget ?? 1900}');
    _proteinCtrl  = TextEditingController(text: '${t?.proteinG       ?? 100}');
    _waterCtrl    = TextEditingController(text: '${t?.waterGlasses   ?? 12}');
  }

  @override
  void dispose() {
    _caloriesCtrl.dispose();
    _proteinCtrl.dispose();
    _waterCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.md,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textMuted,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Edit Daily Targets', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.md),
          _TargetField(label: 'Daily Calories (kcal)', controller: _caloriesCtrl),
          const SizedBox(height: AppSpacing.sm),
          _TargetField(label: 'Protein Target (g)', controller: _proteinCtrl),
          const SizedBox(height: AppSpacing.sm),
          _TargetField(
            label: 'Water Target (glasses · 1 glass = 250 ml)',
            controller: _waterCtrl,
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.sm),
                ),
              ),
              onPressed: _save,
              child: const Text('Save Targets'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final cal   = int.tryParse(_caloriesCtrl.text.trim());
    final pro   = int.tryParse(_proteinCtrl.text.trim());
    final water = int.tryParse(_waterCtrl.text.trim());
    await ref
        .read(nutritionTargetsProvider.notifier)
        .updateTargets(calories: cal, protein: pro, water: water);
    if (mounted) Navigator.of(context).pop();
  }
}

class _TargetField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  const _TargetField({required this.label, required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: AppTextStyles.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: AppTextStyles.bodyMedium,
        filled: true,
        fillColor: AppColors.surfaceAlt,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.sm),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      ),
    );
  }
}
