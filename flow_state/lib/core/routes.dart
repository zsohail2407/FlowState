import 'package:flutter/material.dart';

import '../screens/main_shell.dart';
import '../widgets/placeholder_screen.dart';

/// All named routes (SRS 5.2). Each owner replaces the `PlaceholderScreen`
/// for their screen with the real one:
///   Zoha   : splash, login, signUp, forgotPassword, profile, manageSubjects
///   Zainab : newSession, activeSession, summary
///   Ali    : sessionDetail
class AppRoutes {
  AppRoutes._();

  static const splash = '/splash';
  static const login = '/login';
  static const signUp = '/sign-up';
  static const forgotPassword = '/forgot-password';
  static const main = '/'; // bottom-nav shell
  static const newSession = '/new-session';
  static const activeSession = '/active-session';
  static const summary = '/summary';
  static const sessionDetail = '/session-detail';
  static const profile = '/profile';
  static const manageSubjects = '/manage-subjects';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final Widget page = switch (settings.name) {
      main => const MainShell(),
      splash => const PlaceholderScreen('Splash'), // Z5
      login => const PlaceholderScreen('Login'), // Z5
      signUp => const PlaceholderScreen('Sign Up'), // Z5
      forgotPassword => const PlaceholderScreen('Forgot Password'), // Z5
      newSession => const PlaceholderScreen('New Session'), // F2
      activeSession => const PlaceholderScreen('Active Session'), // F3
      summary => const PlaceholderScreen('Summary'), // F7
      sessionDetail => const PlaceholderScreen('Session Detail'), // A8
      profile => const PlaceholderScreen('Profile & Settings'), // Z8
      manageSubjects => const PlaceholderScreen('Manage Subjects'), // Z7
      _ => const PlaceholderScreen('Page not found'),
    };
    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }
}
