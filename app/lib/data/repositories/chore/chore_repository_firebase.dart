import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/chore_rotation.dart';
import '../../../domain/models/chore.dart';
import '../../services/firestore/firestore_docs.dart';
import 'chore_repository.dart';

/// [ChoreRepository] that keeps the chores in Firestore, shared by the whole
/// house.
///
/// Like the shopping list, writes are not awaited so they also work without
/// internet: Firestore queues them and [watchChores] shows them at once. The
/// security rules check on the server that only the member on duty marks a
/// chore as done, once a week.
class ChoreRepositoryFirebase implements ChoreRepository {
  ChoreRepositoryFirebase(this._db);
  final FirebaseFirestore _db;

  @override
  Stream<List<Chore>> watchChores(String houseId) =>
      FirestoreDocs.chores(_db, houseId)
          .orderBy('start_date')
          .snapshots()
          .map(
            (snapshot) =>
                snapshot.docs.map((doc) => Chore.fromMap(doc.data())).toList(),
          );

  @override
  Future<void> addChore(Chore chore) async {
    _send(
      FirestoreDocs.chores(_db, chore.houseId).doc(chore.id).set(chore.toMap()),
    );
  }

  @override
  Future<void> markDone(Chore chore, String memberId, DateTime now) async {
    if (choreMemberOnDuty(chore, now) != memberId ||
        choreDoneThisWeek(chore, now)) {
      return;
    }
    _send(
      FirestoreDocs.chores(_db, chore.houseId).doc(chore.id).update({
        'last_done_by': memberId,
        'last_done_at': now.toUtc().millisecondsSinceEpoch,
      }),
    );
  }

  @override
  Future<void> updateRota(Chore chore) async {
    _send(
      FirestoreDocs.chores(_db, chore.houseId).doc(chore.id).update({
        'member_order': chore.memberOrder,
        'start_date': chore.startDate.millisecondsSinceEpoch,
      }),
    );
  }

  @override
  Future<void> deleteChore(String houseId, String choreId) async {
    _send(FirestoreDocs.chores(_db, houseId).doc(choreId).delete());
  }

  /// Sends a write without waiting for the server (see the class comment).
  void _send(Future<void> write) {
    write.catchError((Object error) => debugPrint('Firestore error: $error'));
  }
}
