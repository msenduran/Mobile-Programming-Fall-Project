import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../domain/models/shopping_item.dart';
import '../../services/firestore/firestore_docs.dart';
import 'shopping_repository.dart';

class ShoppingRepositoryFirebase implements ShoppingRepository {
  ShoppingRepositoryFirebase(this._db);
  final FirebaseFirestore _db;

  @override
  Stream<List<ShoppingItem>> watchItems(String houseId) =>
      FirestoreDocs.shoppingItems(_db, houseId)
          .orderBy('created_at')
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map((doc) => ShoppingItem.fromMap(doc.data()))
                .toList(),
          );

  @override
  Future<void> addItem(ShoppingItem item) => FirestoreDocs.shoppingItems(
    _db,
    item.houseId,
  ).doc(item.id).set(item.toMap());

  @override
  Future<void> toggleBought(
    String houseId,
    String itemId,
    String memberId,
    bool bought,
  ) async {
    final ref = FirestoreDocs.shoppingItems(_db, houseId).doc(itemId);
    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);
      if (!snapshot.exists) return;
      final buyer = snapshot.data()!['bought_by'];
      if ((buyer != null) == bought) return;
      transaction.update(ref, {'bought_by': bought ? memberId : null});
    });
  }

  @override
  Future<void> deleteItem(
    String houseId,
    String itemId, {
    bool onlyIfBought = false,
  }) async {
    final ref = FirestoreDocs.shoppingItems(_db, houseId).doc(itemId);
    if (!onlyIfBought) {
      await ref.delete();
      return;
    }
    // Do not remove an item another housemate has just unchecked.
    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);
      if (snapshot.exists && snapshot.data()!['bought_by'] != null) {
        transaction.delete(ref);
      }
    });
  }
}
