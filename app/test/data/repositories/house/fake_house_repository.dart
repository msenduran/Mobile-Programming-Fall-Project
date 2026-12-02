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
    return existing ?? addMember(house.id, memberName, userId);
  }

  @override
  Future<House?> getHouse(String houseId) async =>
      houses.where((h) => h.id == houseId).firstOrNull;

  @override
  Future<List<Member>> getMembers(String houseId) async =>
      members.where((m) => m.houseId == houseId).toList();

  @override
  Future<String?> houseIdOfUser(String userId) async =>
      members.where((m) => m.userId == userId).firstOrNull?.houseId;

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
