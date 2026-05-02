import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/services/isar_service.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Open Isar and create default UserProfile on first launch
  await IsarService.instance.db;
  await IsarService.instance.getOrCreateProfile();

  await NotificationService.instance.init();

  runApp(const ProviderScope(child: LifeLevelUpApp()));
}

class LifeLevelUpApp extends StatelessWidget {
  const LifeLevelUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'LifeLevelUp',
      theme: AppTheme.dark,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
