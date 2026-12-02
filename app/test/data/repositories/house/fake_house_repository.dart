import 'package:ogrenci_evim/data/repositories/house/house_repository.dart';
import 'package:ogrenci_evim/domain/models/house.dart';
import 'package:ogrenci_evim/domain/models/member.dart';

/// A [HouseRepository] that keeps everything in memory, for ViewModel and
/// widget tests. Ids are `h1`, `h2`, ... and `m1`, `m2`, ... in order.
class FakeHouseRepository implements HouseRepository {
  final houses = <House>[];
  final members = <Member>[];

  /// Invite code given to the next created house.
  String nextInviteCode = 'K7Q2XM';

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
    return (house, _addMember(house.id, memberName));
  }

  @override
  Future<Member> joinHouse(String inviteCode, String memberName) async {
    final code = inviteCode.trim().toUpperCase();
    final house = houses.where((h) => h.inviteCode == code).firstOrNull;
    if (house == null) throw InviteCodeNotFoundException(code);
    return _addMember(house.id, memberName);
  }

  @override
  Future<House?> getHouse(String houseId) async =>
      houses.where((h) => h.id == houseId).firstOrNull;

  @override
  Future<List<Member>> getMembers(String houseId) async =>
      members.where((m) => m.houseId == houseId).toList();

  Member _addMember(String houseId, String name) {
    final member = Member(
      id: 'm${members.length + 1}',
      houseId: houseId,
      name: name.trim(),
      createdAt: DateTime.utc(2026),
    );
    members.add(member);
    return member;
  }
}
