import 'package:flutter/material.dart';
import '../../../shared/widgets/coming_soon_card.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonCard(moduleName: 'More', icon: Icons.more_horiz_rounded);
  }
}
