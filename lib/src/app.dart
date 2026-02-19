import 'package:flutter/material.dart';

import 'config/app_config.dart';
import 'dashboard/dashboard_page.dart';

class DramabalApp extends StatelessWidget {
  const DramabalApp({super.key});

  @override
  Widget build(BuildContext context) {
    final config = AppConfig.fromEnvironment();

    return MaterialApp(
      title: 'Dramabal Portal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: DashboardPage(config: config),
    );
  }
}
