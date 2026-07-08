import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/stats_provider.dart';
import 'providers/task_provider.dart';
import 'screens/home_screen.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

class TimeTrackerApp extends StatelessWidget {
  const TimeTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = StorageService.instance;
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TaskProvider(storage)),
        ChangeNotifierProvider(create: (_) => StatsProvider(storage)),
      ],
      child: MaterialApp(
        title: 'TimeTracker',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const HomeScreen(),
      ),
    );
  }
}
