import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/auth_router.dart';
import 'core/constants.dart';
import 'core/routes.dart';
import 'core/theme.dart';
import 'data/subject_repository.dart';
import 'providers/auth_provider.dart';
import 'providers/history_provider.dart';
import 'providers/session_provider.dart';
import 'providers/stats_provider.dart';
import 'providers/subject_provider.dart';
import 'services/auth_service.dart';

/// Root widget. Providers are registered here so every screen can read them.
class FlowStateApp extends StatefulWidget {
  /// The providers can be passed in by tests (with fakes inside); the real
  /// app leaves them null.
  const FlowStateApp({
    super.key,
    this.authProvider,
    this.historyProvider,
    this.statsProvider,
    this.subjectRepository,
  });

  final AuthProvider? authProvider;
  final HistoryProvider? historyProvider;
  final StatsProvider? statsProvider;
  final SubjectRepository? subjectRepository;

  @override
  State<FlowStateApp> createState() => _FlowStateAppState();
}

class _FlowStateAppState extends State<FlowStateApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    final provided = widget.authProvider;
    return MultiProvider(
      providers: [
        if (provided != null)
          ChangeNotifierProvider<AuthProvider>.value(value: provided)
        else
          ChangeNotifierProvider<AuthProvider>(
              create: (_) => AuthProvider(AuthService())),
        ChangeNotifierProvider<SubjectProvider>(
            create: (_) => SubjectProvider(
                widget.subjectRepository ?? SubjectRepository())),
        if (widget.historyProvider != null)
          ChangeNotifierProvider<HistoryProvider>.value(
              value: widget.historyProvider!)
        else
          ChangeNotifierProvider<HistoryProvider>(
              create: (_) => HistoryProvider()),
        if (widget.statsProvider != null)
          ChangeNotifierProvider<StatsProvider>.value(
              value: widget.statsProvider!)
        else
          ChangeNotifierProvider<StatsProvider>(create: (_) => StatsProvider()),
        ChangeNotifierProvider<SessionProvider>(
            create: (_) => SessionProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        navigatorKey: _navigatorKey,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        // Splash checks if someone is logged in, then picks Login or Home.
        initialRoute: AppRoutes.splash,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        // Logging out anywhere sends the user back to Login.
        builder: (context, child) =>
            AuthRouter(navigatorKey: _navigatorKey, child: child!),
      ),
    );
  }
}
