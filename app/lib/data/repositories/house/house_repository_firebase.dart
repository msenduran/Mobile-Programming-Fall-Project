import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../domain/models/house.dart';
import '../../../domain/models/member.dart';
import '../../../utils/id.dart';
import '../../../utils/invite_code.dart';
import '../../services/database/local_cache.dart';
import '../../services/firestore/firestore_docs.dart';
import '../../services/firestore/house_sync_service.dart';
import '../auth/auth_repository.dart';
import 'house_repository.dart';
import 'house_repository_sqlite.dart';

/// [HouseRepository] that keeps houses in Firestore, so every member sees
/// the same house on their own phone.
///
/// Reads come from SQLite ([HouseRepositorySqlite]), which
/// [HouseSyncService] keeps up to date. Creating and joining a house need
/// the internet: the invite code has to be checked on the server.
class HouseRepositoryFirebase implements HouseRepository {
  /// [newCode] is only given in tests, to control which invite codes are made.
  HouseRepositoryFirebase(
    this._firestore,
    this._auth,
    this._local,
    this._cache,
    this._sync, {
    String Function()? newCode,
  }) : _newCode = newCode ?? newInviteCode;

  final FirebaseFirestore _firestore;
  final AuthRepository _auth;
  final HouseRepositorySqlite _local;
  final LocalCache _cache;
  final HouseSyncService _sync;
  final String Function() _newCode;

  /// Ask the server, not Firestore's cache: without internet these calls
  /// fail at once instead of waiting.
  static const _fromServer = GetOptions(source: Source.server);

  String get _userId =>
      _auth.currentUserId ?? (throw StateError('Nobody is signed in'));

  @override
  Future<(House, Member)> createHouse(
    String houseName,
    String memberName,
  ) async {
    final userId = _userId;
    final now = DateTime.now().toUtc();
    final house = House(
      id: newId(),
      name: houseName.trim(),
      inviteCode: await _unusedInviteCode(),
      createdAt: now,
    );
    final member = Member(
      id: newId(),
      houseId: house.id,
      name: memberName.trim(),
      createdAt: now,
      userId: userId,
    );

    // All three documents are written together, or none of them.
    // member_uids is only in Firestore: the security rules use it to check
    // who may read the house (see firestore.rules).
    final batch = _firestore.batch()
      ..set(FirestoreDocs.house(_firestore, house.id), {
        ...house.toMap(),
        'member_uids': [userId],
      })
      ..set(
        FirestoreDocs.members(_firestore, house.id).doc(member.id),
        member.toMap(),
      )
      ..set(FirestoreDocs.inviteCode(_firestore, house.inviteCode), {
        'house_id': house.id,
      });
    await _offlineToException(batch.commit());

    await _cache.saveHouse(house);
    await _cache.saveMember(member);
    return (house, member);
  }

  /// Makes invite codes until one is not used by any house in Firestore.
  Future<String> _unusedInviteCode() async {
    while (true) {
      final code = _newCode();
      final doc = await _offlineToException(
        FirestoreDocs.inviteCode(_firestore, code).get(_fromServer),
      );
      if (!doc.exists) return code;
    }
  }

  @override
  Future<Member> joinHouse(String inviteCode, String memberName) async {
    final userId = _userId;
    final code = normalizeInviteCode(inviteCode);

    final invite = await _offlineToException(
      FirestoreDocs.inviteCode(_firestore, code).get(_fromServer),
    );
    if (!invite.exists) throw InviteCodeNotFoundException(code);
    final houseId = invite.data()!['house_id'] as String;

    // First add the user to member_uids; only then do the rules let them
    // read the house and add a member document.
    await _offlineToException(
      FirestoreDocs.house(_firestore, houseId).update({
        'member_uids': FieldValue.arrayUnion([userId]),
      }),
    );

    final members = FirestoreDocs.members(_firestore, houseId);
    final existing = await members
        .where('user_id', isEqualTo: userId)
        .limit(1)
        .get(_fromServer);
    final Member member;
    if (existing.docs.isNotEmpty) {
      member = Member.fromMap(existing.docs.first.data());
    } else {
      member = Member(
        id: newId(),
        houseId: houseId,
        name: memberName.trim(),
        createdAt: DateTime.now().toUtc(),
        userId: userId,
      );
      await members.doc(member.id).set(member.toMap());
    }

    await _sync.pull(houseId);
    return member;
  }

  @override
  Future<House?> getHouse(String houseId) => _local.getHouse(houseId);

  @override
  Future<List<Member>> getMembers(String houseId) => _local.getMembers(houseId);

  @override
  Future<String?> houseIdOfUser(String userId) async {
    try {
      final houses = await _firestore
          .collection('houses')
          .where('member_uids', arrayContains: userId)
          .limit(1)
          .get(_fromServer);
      if (houses.docs.isEmpty) return null;
      final houseId = houses.docs.first.id;
      await _sync.pull(houseId);
      return houseId;
    } on FirebaseException {
      // No internet: maybe this phone already has the house in SQLite.
      return _local.houseIdOfUser(userId);
    }
  }

  @override
  void startSync(String houseId) => _sync.start(houseId);

  @override
  Future<void> stopSync() async {
    _sync.stop();
    await _cache.clear();
  }

  @override
  Stream<void> get changes => _sync.changes;

  /// Firestore says "unavailable" when it can't reach the server.
  Future<T> _offlineToException<T>(Future<T> call) async {
    try {
      return await call;
    } on FirebaseException catch (e) {
      if (e.code == 'unavailable') throw const OfflineException();
      rethrow;
    }
  }
}
