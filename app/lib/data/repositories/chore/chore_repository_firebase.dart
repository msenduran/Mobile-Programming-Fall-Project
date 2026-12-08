import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../domain/chore_rotation.dart';
import '../../../domain/models/chore.dart';
import '../../services/firestore/firestore_docs.dart';
import 'chore_repository.dart';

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
  Future<void> addChore(Chore chore) =>
      FirestoreDocs.chores(_db, chore.houseId).doc(chore.id).set(chore.toMap());

  @override
  Future<void> markDone(
    String houseId,
    String choreId,
    String memberId,
    DateTime now,
  ) async {
    final ref = FirestoreDocs.chores(_db, houseId).doc(choreId);
    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);
      if (!snapshot.exists) return;
      final chore = Chore.fromMap(snapshot.data()!);
      if (choreMemberOnDuty(chore, now) != memberId ||
          choreDoneThisWeek(chore, now)) {
        return;
      }
      transaction.update(ref, {
        'last_done_by': memberId,
        'last_done_at': now.toUtc().millisecondsSinceEpoch,
      });
    });
  }
}
