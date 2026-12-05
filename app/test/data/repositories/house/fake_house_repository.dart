import 'dart:async';

import 'package:ogrenci_evim/data/repositories/house/house_repository.dart';
import 'package:ogrenci_evim/domain/models/house.dart';
import 'package:ogrenci_evim/domain/models/member.dart';

/// A [HouseRepository] that keeps everything in memory, for ViewModel and
/// widget tests. Ids are `h1`, `h2`, ... and `m1`, `m2`, ... in order.
///
/// New members get the user id from [currentUserId], like the Firebase
/// version gets it from the signed in user.
class FakeHouseRepository implements HouseRepository {
  FakeHouseRepository({String? Function()? currentUserId})
    : currentUserId = currentUserId ?? (() => null);

  String? Function() currentUserId;
  final houses = <House>[];
  final members = <Member>[];
  final _changes = StreamController<void>.broadcast();

  /// Invite code given to the next created house.
  String nextInviteCode = 'K7Q2XM';

  /// The house [startSync] was last called with, or null after [stopSync].
  String? syncing;

  @override
  Future<(House, Member)> createHouse(
    String houseName,
    String memberName,
  ) async {
    final house = House(
      id: 'h${houses.length + 1}',
      name: houseName.trim(),
      inviteCode: nextInviteCode,
      createdAt: DateTime.utc(2026),
    );
    houses.add(house);
    return (house, addMember(house.id, memberName, currentUserId()));
  }

  @override
  Future<Member> joinHouse(String inviteCode, String memberName) async {
    final code = inviteCode.trim().toUpperCase();
    final house = houses.where((h) => h.inviteCode == code).firstOrNull;
    if (house == null) throw InviteCodeNotFoundException(code);
    final userId = currentUserId();
    final existing = members
        .where((m) => m.houseId == house.id && m.userId == userId)
        .firstOrNull;
    if (existing == null) return addMember(house.id, memberName, userId);
    // Coming back after leaving.
    final back = _withLeftAt(existing, null);
    members[members.indexOf(existing)] = back;
    return back;
  }

  @override
  Future<House?> getHouse(String houseId) async =>
      houses.where((h) => h.id == houseId).firstOrNull;

  @override
  Future<List<Member>> getMembers(String houseId) async =>
      members.where((m) => m.houseId == houseId).toList();

  @override
  Future<String?> houseIdOfUser(String userId) async => members
      .where((m) => m.userId == userId && !m.hasLeft)
      .firstOrNull
      ?.houseId;

  /// Houses the user can't see any more after leaving, like Firestore's
  /// member_uids.
  @override
  Future<void> leaveHouse(String houseId, String memberId) async {
    if (failLeaving) throw const OfflineException();
    final index = members.indexWhere((m) => m.id == memberId);
    members[index] = _withLeftAt(members[index], DateTime.utc(2026, 12, 5));
    await stopSync();
  }

  /// Test helper: a housemate left the house on their own phone.
  void leftElsewhere(String memberId) {
    final index = members.indexWhere((m) => m.id == memberId);
    members[index] = _withLeftAt(members[index], DateTime.utc(2026, 12, 5));
    _changes.add(null);
  }

  /// Test helper: [leaveHouse] fails as if there were no internet.
  bool failLeaving = false;

  Member _withLeftAt(Member m, DateTime? leftAt) => Member(
    id: m.id,
    houseId: m.houseId,
    name: m.name,
    createdAt: m.createdAt,
    userId: m.userId,
    leftAt: leftAt,
  );

  @override
  void startSync(String houseId) => syncing = houseId;

  @override
  Future<void> stopSync() async => syncing = null;

  @override
  Stream<void> get changes => _changes.stream;

  /// Test helper: a housemate joined on their own phone.
  Member addMember(String houseId, String name, String? userId) {
    final member = Member(
      id: 'm${members.length + 1}',
      houseId: houseId,
      name: name.trim(),
      createdAt: DateTime.utc(2026),
      userId: userId,
    );
    members.add(member);
    _changes.add(null);
    return member;
  }
}
