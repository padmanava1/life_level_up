import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/meal_plan_constants.dart';

class NutritionTargets {
  final int caloriesTarget;
  final int proteinG;
  final int waterGlasses;

  const NutritionTargets({
    this.caloriesTarget = MealPlanConstants.defaultCaloriesTarget,
    this.proteinG       = MealPlanConstants.defaultProteinG,
    this.waterGlasses   = MealPlanConstants.defaultWaterGlasses,
  });
}

class NutritionTargetsNotifier extends AsyncNotifier<NutritionTargets> {
  late SharedPreferences _prefs;

  @override
  Future<NutritionTargets> build() async {
    _prefs = await SharedPreferences.getInstance();
    return NutritionTargets(
      caloriesTarget: _prefs.getInt('target_calories') ??
          MealPlanConstants.defaultCaloriesTarget,
      proteinG:       _prefs.getInt('target_protein') ??
          MealPlanConstants.defaultProteinG,
      waterGlasses:   _prefs.getInt('target_water') ??
          MealPlanConstants.defaultWaterGlasses,
    );
  }

  Future<void> updateTargets(
      {int? calories, int? protein, int? water}) async {
    if (calories != null) await _prefs.setInt('target_calories', calories);
    if (protein  != null) await _prefs.setInt('target_protein',  protein);
    if (water    != null) await _prefs.setInt('target_water',    water);
    ref.invalidateSelf();
  }
}

final nutritionTargetsProvider =
    AsyncNotifierProvider<NutritionTargetsNotifier, NutritionTargets>(
  NutritionTargetsNotifier.new,
);
