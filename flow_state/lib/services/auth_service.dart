import 'package:firebase_auth/firebase_auth.dart';

/// The logged-in user, as the rest of the app sees them.
/// Screens never touch Firebase types directly (SRS 12.2).
class AuthUser {
  const AuthUser({required this.uid, required this.name, required this.email});

  final String uid;
  final String name;
  final String email;
}

/// An error with a message that is safe to show to the user.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Wraps Firebase Auth. Passwords go straight to Firebase and are never
/// stored by the app (NFR-08).
class AuthService {
  // A getter, not a field, so creating the service never touches Firebase.
  FirebaseAuth get _auth => FirebaseAuth.instance;

  /// Emits the current user (or null) on start and whenever it changes.
  /// Firebase remembers the login between launches (FR-AUTH-04).
  Stream<AuthUser?> authStateChanges() =>
      _auth.userChanges().map(_toAuthUser);

  AuthUser? get currentUser => _toAuthUser(_auth.currentUser);

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user?.updateDisplayName(name.trim());
      await cred.user?.reload();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e));
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e));
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e));
    }
  }

  Future<void> signOut() => _auth.signOut();

  AuthUser? _toAuthUser(User? user) {
    if (user == null) return null;
    return AuthUser(
      uid: user.uid,
      name: user.displayName ?? '',
      email: user.email ?? '',
    );
  }

  String _messageFor(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Wrong email or password.';
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'That password is too weak. Use at least 8 characters.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'No internet connection. Check your network and try again.';
      case 'operation-not-allowed':
        return 'Email sign-in is not enabled for this app yet.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
