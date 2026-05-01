import 'package:flutter/material.dart';
import '../../../shared/widgets/coming_soon_card.dart';

class MealsScreen extends StatelessWidget {
  const MealsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonCard(moduleName: 'Meals & Nutrition', icon: Icons.restaurant_menu_rounded);
  }
}
