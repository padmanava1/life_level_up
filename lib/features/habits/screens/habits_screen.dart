import 'package:flutter/material.dart';
import '../../../shared/widgets/coming_soon_card.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonCard(moduleName: 'Habits', icon: Icons.check_circle_outline_rounded);
  }
}
