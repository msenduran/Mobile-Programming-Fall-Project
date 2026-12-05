import 'dart:async';

import 'package:ogrenci_evim/data/repositories/bill/bill_repository.dart';
import 'package:ogrenci_evim/domain/models/bill.dart';
import 'package:ogrenci_evim/domain/models/bill_share.dart';
import 'package:ogrenci_evim/domain/monthly_repeat.dart';
import 'package:ogrenci_evim/utils/money.dart';

/// A [BillRepository] that keeps everything in memory, for ViewModel and
/// widget tests. It follows the same rules as the SQLite version.
class FakeBillRepository implements BillRepository {
  final bills = <Bill>[];
  final shares = <BillShare>[];

  static final _paidAt = DateTime.utc(2026, 11, 20);

  /// "Now" for [createMonthlyCopies]; tests can change it.
  DateTime Function() clock = DateTime.now;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  /// Test helper: a housemate changed a bill on their phone.
  void changedElsewhere() => _changes.add(null);

  @override
  Future<void> addBill(
    Bill bill,
    List<String> memberIds, {
    List<int>? amountsKurus,
  }) async {
    if (memberIds.isEmpty) throw ArgumentError('no members');
    final amounts = splitBill(
      bill.amountKurus,
      memberIds.length,
      customKurus: amountsKurus,
    );
    bills.add(bill);
    for (var i = 0; i < memberIds.length; i++) {
      shares.add(
        BillShare(
          billId: bill.id,
          memberId: memberIds[i],
          amountKurus: amounts[i],
          paidAt: memberIds[i] == bill.paidBy ? _paidAt : null,
        ),
      );
    }
  }

  @override
  Future<void> updateBill(
    Bill bill,
    List<String> memberIds, {
    List<int>? amountsKurus,
  }) async {
    final index = bills.indexWhere((b) => b.id == bill.id && !b.isPaid);
    final sharePaid = shares.any((s) => s.billId == bill.id && s.isPaid);
    if (index < 0 || sharePaid) throw StateError('Bill is paid or deleted');
    // Checked first, so a wrong split leaves the old bill as it was.
    splitBill(bill.amountKurus, memberIds.length, customKurus: amountsKurus);
    await deleteBill(bill.id);
    await addBill(bill, memberIds, amountsKurus: amountsKurus);
  }

  @override
  Future<List<Bill>> getBills(String houseId) async =>
      bills.where((b) => b.houseId == houseId).toList()
        ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

  @override
  Future<List<BillShare>> getShares(String billId) async =>
      shares.where((s) => s.billId == billId).toList();

  @override
  Future<void> markBillPaid(String billId, String memberId) async {
    final index = bills.indexWhere((b) => b.id == billId);
    final old = bills[index];
    bills[index] = Bill(
      id: old.id,
      houseId: old.houseId,
      title: old.title,
      category: old.category,
      amountKurus: old.amountKurus,
      dueDate: old.dueDate,
      createdBy: old.createdBy,
      createdAt: old.createdAt,
      paidBy: memberId,
      repeatDay: old.repeatDay,
    );
    await markSharePaid(billId, memberId);
  }

  @override
  Future<void> markSharePaid(String billId, String memberId) async {
    final index = shares.indexWhere(
      (s) => s.billId == billId && s.memberId == memberId,
    );
    if (index < 0) return;
    final old = shares[index];
    shares[index] = BillShare(
      billId: old.billId,
      memberId: old.memberId,
      amountKurus: old.amountKurus,
      paidAt: _paidAt,
    );
  }

  @override
  Future<void> deleteBill(String billId) async {
    bills.removeWhere((b) => b.id == billId);
    shares.removeWhere((s) => s.billId == billId);
  }

  @override
  Future<void> createMonthlyCopies(String houseId) async {
    final houseBills = bills.where((b) => b.houseId == houseId).toList();
    for (final (:from, :next) in monthlyRepeatsDue(houseBills, clock())) {
      if (next != null) {
        final fromShares = shares.where((s) => s.billId == from.id).toList();
        bills.add(next);
        shares.addAll([
          for (final share in fromShares)
            BillShare(
              billId: next.id,
              memberId: share.memberId,
              amountKurus: share.amountKurus,
            ),
        ]);
      }
      await stopRepeating(from.id);
    }
  }

  @override
  Future<void> stopRepeating(String billId) async {
    final index = bills.indexWhere((b) => b.id == billId);
    if (index < 0) return;
    final old = bills[index];
    bills[index] = Bill(
      id: old.id,
      houseId: old.houseId,
      title: old.title,
      category: old.category,
      amountKurus: old.amountKurus,
      dueDate: old.dueDate,
      createdBy: old.createdBy,
      createdAt: old.createdAt,
      paidBy: old.paidBy,
    );
  }
}

/// A bill for tests; only the fields a test cares about need to be given.
Bill testBill({
  String id = 'b1',
  String houseId = 'h1',
  String title = 'Kasım elektrik',
  BillCategory category = BillCategory.electricity,
  int amountKurus = 30000,
  DateTime? dueDate,
  String? paidBy,
  int? repeatDay,
}) => Bill(
  id: id,
  houseId: houseId,
  title: title,
  category: category,
  amountKurus: amountKurus,
  dueDate: dueDate ?? DateTime.utc(2026, 12, 10, 9),
  createdBy: 'm1',
  createdAt: DateTime.utc(2026, 11, 1),
  paidBy: paidBy,
  repeatDay: repeatDay,
);
