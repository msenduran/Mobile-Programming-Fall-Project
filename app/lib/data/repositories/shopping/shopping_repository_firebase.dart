import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/models/shopping_item.dart';
import '../../services/firestore/firestore_docs.dart';
import 'shopping_repository.dart';

/// [ShoppingRepository] that keeps the list in Firestore, shared by the
/// whole house.
///
/// Writes are not awaited: without internet Firestore keeps them in a queue
/// and sends them later, and the list on this phone changes at once (the
/// [watchItems] stream also shows local writes). This matters in a shop with
/// bad signal. The security rules check every write when it reaches the
/// server; a refused write is undone in the stream.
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
  Future<void> addItem(ShoppingItem item) async {
    _send(
      FirestoreDocs.shoppingItems(
        _db,
        item.houseId,
      ).doc(item.id).set(item.toMap()),
    );
  }

  @override
  Future<void> toggleBought(
    String houseId,
    String itemId,
    String memberId,
    bool bought,
  ) async {
    _send(
      FirestoreDocs.shoppingItems(
        _db,
        houseId,
      ).doc(itemId).update({'bought_by': bought ? memberId : null}),
    );
  }

  @override
  Future<void> deleteItem(String houseId, String itemId) async {
    _send(FirestoreDocs.shoppingItems(_db, houseId).doc(itemId).delete());
  }

  /// Sends a write without waiting for the server (see the class comment).
  void _send(Future<void> write) {
    write.catchError((Object error) => debugPrint('Firestore error: $error'));
  }
}
