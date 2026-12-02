import 'package:firebase_auth/firebase_auth.dart';

import 'auth_repository.dart';

/// [AuthRepository] that uses Firebase Authentication with e-mail and
/// password.
class AuthRepositoryFirebase implements AuthRepository {
  AuthRepositoryFirebase(this._auth);

  final FirebaseAuth _auth;

  @override
  String? get currentUserId => _auth.currentUser?.uid;

  @override
  Stream<String?> get userIdChanges =>
      _auth.authStateChanges().map((user) => user?.uid);

  @override
  Future<void> signIn(String email, String password) => _run(
    () => _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    ),
  );

  @override
  Future<void> register(String email, String password) => _run(
    () => _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    ),
  );

  @override
  Future<void> signOut() => _auth.signOut();

  /// Runs a Firebase call and turns its error codes into [AuthError]s, so
  /// the rest of the app doesn't depend on Firebase's codes.
  Future<void> _run(Future<Object?> Function() call) async {
    try {
      await call();
    } on FirebaseAuthException catch (e) {
      throw AuthException(switch (e.code) {
        'invalid-email' => AuthError.invalidEmail,
        // Newer Firebase versions say "invalid-credential" for both a wrong
        // password and an unknown e-mail, so users can't be guessed.
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => AuthError.wrongCredentials,
        'email-already-in-use' => AuthError.emailInUse,
        'weak-password' => AuthError.weakPassword,
        'network-request-failed' => AuthError.network,
        _ => AuthError.unknown,
      });
    }
  }
}
