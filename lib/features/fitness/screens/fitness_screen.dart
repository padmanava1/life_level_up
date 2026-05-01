import 'package:flutter/material.dart';
import '../../../shared/widgets/coming_soon_card.dart';

class FitnessScreen extends StatelessWidget {
  const FitnessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonCard(moduleName: 'Fitness', icon: Icons.fitness_center_rounded);
  }
}
