import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'routes.dart';

/// Sends the user to Login whenever they become logged out, from anywhere in
/// the app: the Log out button, an expired session, a deleted account.
///
/// Logging in is handled by the Login / Sign Up screens themselves, and the
/// first routing at start-up by Splash, so this only reacts to log-out.
class AuthRouter extends StatefulWidget {
  const AuthRouter({super.key, required this.navigatorKey, required this.child});

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  @override
  State<AuthRouter> createState() => _AuthRouterState();
}

class _AuthRouterState extends State<AuthRouter> {
  bool _wasLoggedIn = false;

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthProvider>().isLoggedIn;

    if (_wasLoggedIn && !isLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Clear the whole stack so Back can't return to a logged-in screen.
        widget.navigatorKey.currentState?.pushNamedAndRemoveUntil(
          AppRoutes.login,
          (_) => false,
        );
      });
    }
    _wasLoggedIn = isLoggedIn;

    return widget.child;
  }
}
