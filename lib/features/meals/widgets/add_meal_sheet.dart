import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../providers/meals_provider.dart';

class AddMealSheet extends ConsumerStatefulWidget {
  final String initialMealType;
  const AddMealSheet({super.key, this.initialMealType = 'breakfast'});

  @override
  ConsumerState<AddMealSheet> createState() => _AddMealSheetState();
}

class _AddMealSheetState extends ConsumerState<AddMealSheet> {
  final _nameController     = TextEditingController();
  final _proteinController  = TextEditingController();
  final _carbsController    = TextEditingController();
  final _fatController      = TextEditingController();
  final _caloriesController = TextEditingController();

  late String _mealType;
  bool _isHomemade = false;
  bool _isJunk     = false;
  bool _isLoading  = false;

  @override
  void initState() {
    super.initState();
    _mealType = widget.initialMealType;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _caloriesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(mealsNotifierProvider.notifier).addMeal(
            mealType: _mealType,
            name: name,
            proteinG:  int.tryParse(_proteinController.text)  ?? 0,
            carbsG:    int.tryParse(_carbsController.text)    ?? 0,
            fatG:      int.tryParse(_fatController.text)      ?? 0,
            calories:  int.tryParse(_caloriesController.text) ?? 0,
            isHomemade: _isHomemade,
            isJunk:     _isJunk,
          );
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.lg,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add Meal', style: AppTextStyles.titleLarge),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              children: ['breakfast', 'lunch', 'dinner', 'snack'].map((t) {
                return ChoiceChip(
                  label: Text(_capitalize(t)),
                  selected: _mealType == t,
                  onSelected: (_) => setState(() => _mealType = t),
                  selectedColor: AppColors.accent,
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Meal name',
                hintText: 'e.g. Chicken rice, Oats',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Macros (optional)',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _proteinController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Protein (g)'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: TextField(
                    controller: _carbsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Carbs (g)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _fatController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Fat (g)'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: TextField(
                    controller: _caloriesController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Calories'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            SwitchListTile(
              value: _isHomemade,
              onChanged: (v) => setState(() => _isHomemade = v),
              title: const Text('🏠 Homemade'),
              activeThumbColor: AppColors.accent,
              contentPadding: EdgeInsets.zero,
            ),
            SwitchListTile(
              value: _isJunk,
              onChanged: (v) => setState(() => _isJunk = v),
              title: const Text('🍔 Junk food'),
              activeThumbColor: AppColors.error,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(vertical: AppSpacing.md),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Add Meal'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
