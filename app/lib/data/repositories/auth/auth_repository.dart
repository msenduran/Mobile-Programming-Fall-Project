/// Signing in with an e-mail address and a password.
///
/// Screens and ViewModels use this abstract class. The Firebase version is
/// [AuthRepositoryFirebase].
abstract class AuthRepository {
  /// The id of the signed in user, or null if nobody is signed in.
  String? get currentUserId;

  /// Fires with the user id when someone signs in and with null when they
  /// sign out. Fires once right away with the current state.
  Stream<String?> get userIdChanges;

  /// Throws [AuthException] if the e-mail or password is wrong.
  Future<void> signIn(String email, String password);

  /// Makes a new account and signs in with it. Throws [AuthException].
  Future<void> register(String email, String password);

  Future<void> signOut();
}

/// Why signing in or registering failed. Screens show a message for each.
enum AuthError {
  invalidEmail,
  wrongCredentials,
  emailInUse,
  weakPassword,
  network,
  unknown,
}

class AuthException implements Exception {
  const AuthException(this.error);

  final AuthError error;

  @override
  String toString() => 'AuthException($error)';
}
