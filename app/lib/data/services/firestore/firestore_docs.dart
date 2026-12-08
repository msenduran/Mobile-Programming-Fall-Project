import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../domain/models/bill.dart';
import '../../../domain/models/bill_share.dart';

/// Where our data lives in Firestore, and how a bill is turned into a
/// Firestore document.
///
/// ```
/// houses/{houseId}                  name, invite_code, created_at, member_uids
/// houses/{houseId}/members/{id}     same fields as the members table
/// houses/{houseId}/bills/{id}       same fields as the bills table + shares
/// houses/{houseId}/messages/{id}    chat messages (Message.toMap)
/// inviteCodes/{code}                house_id (to find a house by its code)
/// ```
///
/// Documents use the same field names as the SQLite columns, so the models'
/// `toMap()` / `fromMap()` work for both.
abstract final class FirestoreDocs {
  static DocumentReference<Map<String, dynamic>> house(
    FirebaseFirestore db,
    String houseId,
  ) => db.collection('houses').doc(houseId);

  static CollectionReference<Map<String, dynamic>> members(
    FirebaseFirestore db,
    String houseId,
  ) => house(db, houseId).collection('members');

  static CollectionReference<Map<String, dynamic>> chores(
    FirebaseFirestore db,
    String houseId,
  ) => house(db, houseId).collection('chores');
  static CollectionReference<Map<String, dynamic>> bills(
    FirebaseFirestore db,
    String houseId,
  ) => house(db, houseId).collection('bills');

  static CollectionReference<Map<String, dynamic>> messages(
    FirebaseFirestore db,
    String houseId,
  ) => house(db, houseId).collection('messages');

  static CollectionReference<Map<String, dynamic>> shoppingItems(
    FirebaseFirestore db,
    String houseId,
  ) => house(db, houseId).collection('shoppingItems');

  static DocumentReference<Map<String, dynamic>> inviteCode(
    FirebaseFirestore db,
    String code,
  ) => db.collection('inviteCodes').doc(code);

  /// A bill and its shares as one document. The shares are a map from member
  /// id to the share, so one share can be updated without touching the
  /// others: `update({'shares.<memberId>.paid_at': ...})`.
  static Map<String, Object?> billToDoc(Bill bill, List<BillShare> shares) => {
    ...bill.toMap(),
    'shares': {for (final share in shares) share.memberId: share.toMap()},
  };

  static (Bill, List<BillShare>) billFromDoc(Map<String, dynamic> doc) {
    final shares = (doc['shares'] as Map<String, dynamic>? ?? {}).values
        .map((share) => BillShare.fromMap(Map<String, Object?>.from(share)))
        .toList();
    return (Bill.fromMap(doc), shares);
  }
}
