import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/repositories/auth/auth_repository.dart';
import '../../data/repositories/house/house_repository.dart';
import '../../data/services/preferences_service.dart';
import '../../domain/models/house.dart';
import '../../domain/models/member.dart';

/// Who is signed in, and the house and member they are using.
///
/// Every screen needs this, so it is app state ("ephemeral vs app state" in
/// the course) and is provided once for the whole app in
/// `config/dependencies.dart`.
///
/// The current member is always the member of the house that belongs to the
/// signed in user. The house id is remembered with [PreferencesService], so
/// the app opens the house at once, even without internet.
class SessionViewModel extends ChangeNotifier {
  SessionViewModel(this._auth, this._houseRepository, this._preferences) {
    _authSubscription = _auth.userIdChanges.listen(_onUserChanged);
    _changesSubscription = _houseRepository.changes.listen(
      (_) => _reloadMembers(),
    );
  }

  final AuthRepository _auth;
  final HouseRepository _houseRepository;
  final PreferencesService _preferences;
  late final StreamSubscription<String?> _authSubscription;
  late final StreamSubscription<void> _changesSubscription;

  bool _isLoading = true;
  String? _userId;
  House? _house;
  List<Member> _members = [];

  /// True until we know whether someone is signed in and which house they
  /// are in.
  bool get isLoading => _isLoading;

  bool get isSignedIn => _userId != null;

  /// The current house, or null if the user hasn't created or joined one.
  House? get house => _house;

  /// Members who live in the current house now, oldest first. Members who
  /// left are not here, so they can't be added to new bills.
  List<Member> get members => _members.where((m) => !m.hasLeft).toList();

  /// The member who is using the app: the one linked to the signed in user.
  /// Null after they left the house.
  Member? get currentMember =>
      members.where((m) => m.userId == _userId).firstOrNull;

  bool get hasHouse => _house != null && currentMember != null;

  /// The name of the member with [memberId], also for members who left (old
  /// bills still show them), or `?` if they are not in the house (should not
  /// happen, but a screen must never crash on it).
  String memberName(String memberId) {
    for (final member in _members) {
      if (member.id == memberId) return member.name;
    }
    return '?';
  }

  /// Throws [AuthException] if the e-mail or password is wrong. On success
  /// the auth stream calls [_onUserChanged], which opens the user's house.
  Future<void> signIn(String email, String password) =>
      _auth.signIn(email, password);

  /// Makes a new account. Throws [AuthException].
  Future<void> register(String email, String password) =>
      _auth.register(email, password);

  Future<void> signOut() => _auth.signOut();

  /// Creates a house with [memberName] as its first member and opens it.
  Future<House> createHouse(String houseName, String memberName) async {
    final (house, _) = await _houseRepository.createHouse(
      houseName,
      memberName,
    );
    await _open(house.id);
    return house;
  }

  /// Joins the house with [inviteCode] as a new member and opens it.
  ///
  /// Throws [InviteCodeNotFoundException] if the code is wrong and
  /// [OfflineException] without internet.
  Future<void> joinHouse(String inviteCode, String memberName) async {
    final member = await _houseRepository.joinHouse(inviteCode, memberName);
    await _open(member.houseId);
  }

  /// The current member leaves the house. The app then shows the welcome
  /// screen, where the user can create or join another house.
  ///
  /// Check first with `checkLeaving` that they may. Throws
  /// [OfflineException] without internet; then nothing changed.
  Future<void> leaveHouse() async {
    final house = _house;
    final member = currentMember;
    if (house == null || member == null) return;
    await _houseRepository.leaveHouse(house.id, member.id);
    await _preferences.clearCurrentHouseId();
    _house = null;
    _members = [];
    notifyListeners();
  }

  Future<void> _onUserChanged(String? userId) async {
    _userId = userId;
    _isLoading = true;
    notifyListeners();

    if (userId == null) {
      await _houseRepository.stopSync();
      await _preferences.clearCurrentHouseId();
      _house = null;
      _members = [];
    } else {
      // The saved id opens the house at once; on a new phone we ask
      // Firestore which house this user is in.
      final houseId =
          await _preferences.getCurrentHouseId() ??
          await _houseRepository.houseIdOfUser(userId);
      if (houseId != null) await _open(houseId);
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Loads the house into the fields, saves its id and starts the sync.
  Future<void> _open(String houseId) async {
    _house = await _houseRepository.getHouse(houseId);
    _members = _house == null ? [] : await _houseRepository.getMembers(houseId);
    if (!hasHouse) {
      // Saved id of a house this user is not (or no longer) in.
      _house = null;
      await _preferences.clearCurrentHouseId();
    } else {
      await _preferences.setCurrentHouseId(houseId);
      _houseRepository.startSync(houseId);
    }
    notifyListeners();
  }

  /// A housemate joined on their phone, or a name changed.
  Future<void> _reloadMembers() async {
    final house = _house;
    if (house == null) return;
    _house = await _houseRepository.getHouse(house.id) ?? house;
    _members = await _houseRepository.getMembers(house.id);
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    _changesSubscription.cancel();
    super.dispose();
  }
}
