import 'dart:async';

import 'package:ogrenci_evim/data/repositories/auth/auth_repository.dart';

/// An [AuthRepository] that keeps accounts in memory. The user id of an
/// account is its e-mail address, which keeps tests easy to read.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({String? signedInAs}) : _userId = signedInAs;

  /// e-mail -> password
  final accounts = <String, String>{};
  String? _userId;
  final _controller = StreamController<String?>.broadcast();

  @override
  String? get currentUserId => _userId;

  @override
  Stream<String?> get userIdChanges async* {
    yield _userId;
    yield* _controller.stream;
  }

  @override
  Future<void> signIn(String email, String password) async {
    if (accounts[email.trim()] != password) {
      throw const AuthException(AuthError.wrongCredentials);
    }
    _set(email.trim());
  }

  @override
  Future<void> register(String email, String password) async {
    final e = email.trim();
    if (!e.contains('@')) throw const AuthException(AuthError.invalidEmail);
    if (accounts.containsKey(e)) {
      throw const AuthException(AuthError.emailInUse);
    }
    if (password.length < 6) {
      throw const AuthException(AuthError.weakPassword);
    }
    accounts[e] = password;
    _set(e);
  }

  @override
  Future<void> signOut() async => _set(null);

  /// Test helper: act as another user, like a housemate on their phone.
  void switchTo(String? userId) => _set(userId);

  void _set(String? userId) {
    _userId = userId;
    _controller.add(userId);
  }
}
