import 'package:flutter/material.dart';
import '../../../shared/widgets/coming_soon_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonCard(moduleName: 'Dashboard', icon: Icons.dashboard_rounded);
  }
}
