import 'package:flutter/foundation.dart';

import '../../data/repositories/house/house_repository.dart';
import '../../data/services/preferences_service.dart';
import '../../domain/models/house.dart';
import '../../domain/models/member.dart';

/// The house and member this phone is using right now.
///
/// Every screen needs to know the current house and member, so this is app
/// state ("ephemeral vs app state" in the course) and is provided once for the
/// whole app in `config/dependencies.dart`.
///
/// The ids are remembered with [PreferencesService], so the app opens in the
/// same house after a restart. In phase 1 all housemates share one phone and
/// [switchMember] is used to act as another member.
class SessionViewModel extends ChangeNotifier {
  SessionViewModel(this._houseRepository, this._preferences);

  final HouseRepository _houseRepository;
  final PreferencesService _preferences;

  bool _isLoading = true;
  House? _house;
  List<Member> _members = [];
  Member? _currentMember;

  /// True until [load] has finished reading the saved ids.
  bool get isLoading => _isLoading;

  /// The current house, or null if the user hasn't created or joined one.
  House? get house => _house;

  /// Members of the current house, oldest first.
  List<Member> get members => _members;

  /// The member who is using the app right now.
  Member? get currentMember => _currentMember;

  bool get hasHouse => _house != null && _currentMember != null;

  /// The name of the member with [memberId], or `?` if they are not in the
  /// house (should not happen, but a screen must never crash on it).
  String memberName(String memberId) {
    for (final member in _members) {
      if (member.id == memberId) return member.name;
    }
    return '?';
  }

  /// Reads the saved house and member. Called once when the app starts.
  ///
  /// If the saved house or member no longer exists, the saved ids are cleared
  /// and the user starts again from the house screen.
  Future<void> load() async {
    final houseId = await _preferences.getCurrentHouseId();
    final memberId = await _preferences.getCurrentMemberId();
    if (houseId != null && memberId != null) {
      await _open(houseId, memberId);
      if (!hasHouse) {
        await _clearSaved();
        _house = null;
        _members = [];
      }
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Creates a house with [memberName] as its first member and opens it.
  Future<House> createHouse(String houseName, String memberName) async {
    final (house, member) = await _houseRepository.createHouse(
      houseName,
      memberName,
    );
    await _save(house.id, member.id);
    return house;
  }

  /// Joins the house with [inviteCode] as a new member and opens it.
  ///
  /// Throws [InviteCodeNotFoundException] if the code is wrong.
  Future<void> joinHouse(String inviteCode, String memberName) async {
    final member = await _houseRepository.joinHouse(inviteCode, memberName);
    await _save(member.houseId, member.id);
  }

  /// Adds another member to the current house without switching to them.
  ///
  /// In phase 1 this is how housemates are added on the same phone. It uses
  /// the invite code, just like a housemate joining from their own phone.
  Future<void> addMember(String memberName) async {
    final house = _house;
    if (house == null) return;
    await _houseRepository.joinHouse(house.inviteCode, memberName);
    _members = await _houseRepository.getMembers(house.id);
    notifyListeners();
  }

  /// Makes [memberId] the current member (phase 1 demo).
  Future<void> switchMember(String memberId) async {
    final member = _members.where((m) => m.id == memberId).firstOrNull;
    if (member == null) return;
    await _preferences.setCurrentMemberId(member.id);
    _currentMember = member;
    notifyListeners();
  }

  /// Forgets the current house on this phone. The house stays in the
  /// database and can be joined again with its invite code.
  Future<void> leaveHouse() async {
    await _clearSaved();
    _house = null;
    _members = [];
    _currentMember = null;
    notifyListeners();
  }

  Future<void> _save(String houseId, String memberId) async {
    await _preferences.setCurrentHouseId(houseId);
    await _preferences.setCurrentMemberId(memberId);
    await _open(houseId, memberId);
    notifyListeners();
  }

  /// Loads the house and its members into the fields.
  Future<void> _open(String houseId, String memberId) async {
    _house = await _houseRepository.getHouse(houseId);
    _members = _house == null ? [] : await _houseRepository.getMembers(houseId);
    _currentMember = _members.where((m) => m.id == memberId).firstOrNull;
  }

  Future<void> _clearSaved() async {
    await _preferences.clearCurrentHouseId();
    await _preferences.clearCurrentMemberId();
  }
}
