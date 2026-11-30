import 'dart:async';

import 'package:flow_state/services/auth_service.dart';

/// A stand-in for [AuthService] so tests never touch Firebase.
class FakeAuthService extends AuthService {
  FakeAuthService({AuthUser? user, this.signInError}) : _user = user;

  AuthUser? _user;

  /// If set, signIn / signUp / reset throw this.
  final AuthException? signInError;

  /// Completes the pending request; lets a test check the loading state.
  Completer<void>? holdRequests;

  final signInCalls = <({String email, String password})>[];
  final signUpCalls = <({String name, String email})>[];
  final resetCalls = <String>[];

  final _controller = StreamController<AuthUser?>.broadcast();

  @override
  Stream<AuthUser?> authStateChanges() async* {
    yield _user;
    yield* _controller.stream;
  }

  @override
  AuthUser? get currentUser => _user;

  Future<void> _maybeFail() async {
    if (holdRequests != null) await holdRequests!.future;
    if (signInError != null) throw signInError!;
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    signInCalls.add((email: email, password: password));
    await _maybeFail();
    _user = AuthUser(uid: 'u1', name: 'Test User', email: email);
    _controller.add(_user);
  }

  @override
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    signUpCalls.add((name: name, email: email));
    await _maybeFail();
    _user = AuthUser(uid: 'u1', name: name, email: email);
    _controller.add(_user);
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    resetCalls.add(email);
    await _maybeFail();
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _controller.add(null);
  }
}

const testUser =
    AuthUser(uid: 'u1', name: 'Test User', email: 'test@example.com');
