import 'package:flutter/material.dart';

import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/sign_up_screen.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/main_shell.dart';
import '../screens/profile/manage_subjects_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/session/active_session_screen.dart';
import '../screens/session/new_session_screen.dart';
import '../screens/session/summary_screen.dart';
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
      splash => const SplashScreen(),
      login => const LoginScreen(),
      signUp => const SignUpScreen(),
      forgotPassword => const ForgotPasswordScreen(),
      newSession => const NewSessionScreen(), // F2
      activeSession => const ActiveSessionScreen(), // F3
      summary => const SummaryScreen(), // F7
      sessionDetail => const PlaceholderScreen('Session Detail'), // A8
      profile => const ProfileScreen(), // Z6 log out; Z8 adds settings
      manageSubjects => const ManageSubjectsScreen(), // Z7
      _ => const PlaceholderScreen('Page not found'),
    };
    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }
}
