import 'package:flutter/material.dart';

import 'core/constants.dart';
import 'core/routes.dart';
import 'core/theme.dart';

/// Root widget. Providers are added in Z5 and later.
class FlowStateApp extends StatelessWidget {
  const FlowStateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      // Goes to Splash instead once auth exists (Z5/Z6).
      initialRoute: AppRoutes.main,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
