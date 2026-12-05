import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/models/bill.dart';
import '../../../domain/models/bill_share.dart';
import '../../services/firestore/firestore_docs.dart';
import '../../services/firestore/house_sync_service.dart';
import 'bill_repository.dart';
import 'bill_repository_sqlite.dart';

/// [BillRepository] that shares bills with the other members' phones.
///
/// Every change is first saved in SQLite with [BillRepositorySqlite] (which
/// also handles the reminders), then sent to Firestore. Bills therefore work
/// without internet: Firestore keeps the write in a queue and sends it when
/// the phone is online again. Changes from other phones come in through
/// [HouseSyncService].
class BillRepositoryFirebase implements BillRepository {
  BillRepositoryFirebase(this._firestore, this._local, this._sync);

  final FirebaseFirestore _firestore;
  final BillRepositorySqlite _local;
  final HouseSyncService _sync;

  @override
  Future<void> addBill(
    Bill bill,
    List<String> memberIds, {
    List<int>? amountsKurus,
  }) async {
    // The SQLite version splits the amount and checks the member ids and
    // amounts. The shares are sent with their amounts, so the other phones
    // get the same split.
    await _local.addBill(bill, memberIds, amountsKurus: amountsKurus);
    final shares = await _local.getShares(bill.id);
    _send(
      FirestoreDocs.bills(
        _firestore,
        bill.houseId,
      ).doc(bill.id).set(FirestoreDocs.billToDoc(bill, shares)),
    );
  }

  @override
  Future<void> updateBill(
    Bill bill,
    List<String> memberIds, {
    List<int>? amountsKurus,
  }) async {
    await _local.updateBill(bill, memberIds, amountsKurus: amountsKurus);
    final shares = await _local.getShares(bill.id);
    // paid_by is left out: if a housemate pays the bill at the same moment,
    // this edit must not make it unpaid again.
    final doc = FirestoreDocs.billToDoc(bill, shares)..remove('paid_by');
    _send(
      FirestoreDocs.bills(_firestore, bill.houseId).doc(bill.id).update(doc),
    );
  }

  @override
  Future<List<Bill>> getBills(String houseId) => _local.getBills(houseId);

  @override
  Future<List<BillShare>> getShares(String billId) => _local.getShares(billId);

  @override
  Future<void> markBillPaid(String billId, String memberId) async {
    await _local.markBillPaid(billId, memberId);
    await _sendPayment(billId, memberId, alsoPaidBy: true);
  }

  @override
  Future<void> markSharePaid(String billId, String memberId) async {
    await _local.markSharePaid(billId, memberId);
    await _sendPayment(billId, memberId, alsoPaidBy: false);
  }

  /// Sends only the fields that changed, not the whole bill. If two members
  /// pay their shares at the same time on two phones, both payments are
  /// kept.
  Future<void> _sendPayment(
    String billId,
    String memberId, {
    required bool alsoPaidBy,
  }) async {
    final bill = await _local.getBill(billId);
    if (bill == null) return;
    final shares = await _local.getShares(billId);
    final share = shares.where((s) => s.memberId == memberId).firstOrNull;

    _send(
      FirestoreDocs.bills(
        _firestore,
        bill.houseId,
      ).doc(billId).update(<Object, Object?>{
        if (alsoPaidBy) 'paid_by': memberId,
        // A FieldPath reaches into the shares map: shares -> member -> paid_at.
        if (share != null)
          FieldPath(['shares', memberId, 'paid_at']):
              share.paidAt?.millisecondsSinceEpoch,
      }),
    );
  }

  @override
  Future<void> deleteBill(String billId) async {
    final bill = await _local.getBill(billId);
    await _local.deleteBill(billId);
    if (bill == null) return;
    _send(FirestoreDocs.bills(_firestore, bill.houseId).doc(billId).delete());
  }

  /// The copies are made in SQLite first, then sent. Two phones that open
  /// the app at the same time make the same copy with the same id, so it is
  /// still one bill. A phone that was offline for a while could send its
  /// copy late, after a housemate already paid the one in Firestore: the
  /// Firestore rules refuse that write (`created_at` can't change), so the
  /// payment is kept.
  @override
  Future<void> createMonthlyCopies(String houseId) async {
    final repeats = await _local.createMonthlyCopies(houseId);
    final bills = FirestoreDocs.bills(_firestore, houseId);
    for (final (:from, :next) in repeats) {
      if (next != null) {
        final shares = await _local.getShares(next.id);
        _send(bills.doc(next.id).set(FirestoreDocs.billToDoc(next, shares)));
      }
      _send(bills.doc(from.id).update({'repeat_day': null}));
    }
  }

  @override
  Future<void> stopRepeating(String billId) async {
    final bill = await _local.getBill(billId);
    await _local.stopRepeating(billId);
    if (bill == null) return;
    _send(
      FirestoreDocs.bills(
        _firestore,
        bill.houseId,
      ).doc(billId).update({'repeat_day': null}),
    );
  }

  @override
  Stream<void> get changes => _sync.changes;

  /// Firestore applies a write to its own cache at once and sends it to the
  /// server when it can. We don't wait for the server, otherwise the app
  /// would hang without internet.
  void _send(Future<void> write) {
    write.catchError((Object error) => debugPrint('Firestore error: $error'));
  }
}
