import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

/// Holds the login state for the whole app. Screens read this, they never
/// call Firebase directly.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._service) {
    _subscription = _service.authStateChanges().listen((user) {
      _user = user;
      _initialized = true;
      notifyListeners();
    });
  }

  final AuthService _service;
  StreamSubscription<AuthUser?>? _subscription;

  AuthUser? _user;
  bool _initialized = false;
  bool _busy = false;
  String? _error;

  /// The logged-in user, or null.
  AuthUser? get user => _user;
  bool get isLoggedIn => _user != null;

  /// False until Firebase has told us whether someone is logged in.
  /// The Splash screen waits for this.
  bool get initialized => _initialized;

  /// True while a request is running (FR-AUTH-07).
  bool get busy => _busy;

  /// Message from the last failed request, if any.
  String? get error => _error;

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) =>
      _run(() => _service.signUp(name: name, email: email, password: password));

  Future<bool> signIn({required String email, required String password}) =>
      _run(() => _service.signIn(email: email, password: password));

  Future<bool> sendPasswordReset(String email) =>
      _run(() => _service.sendPasswordReset(email));

  Future<void> signOut() => _service.signOut();

  /// Runs a request with loading and error handling. Returns true on success.
  Future<bool> _run(Future<void> Function() action) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AuthException catch (e) {
      _error = e.message;
      return false;
    } catch (_) {
      _error = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
