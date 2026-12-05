import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/bill/bill_repository.dart';
import '../../../domain/bill_status.dart';
import '../../../domain/models/bill.dart';
import '../../../domain/models/bill_share.dart';

/// State of the bill detail screen: one bill and its shares.
class BillDetailViewModel extends ChangeNotifier {
  BillDetailViewModel(this._repository, this._bill) {
    // A housemate paid their share while this screen is open.
    _changes = _repository.changes.listen((_) => load());
  }

  final BillRepository _repository;
  late final StreamSubscription<void> _changes;
  Bill _bill;
  List<BillShare> _shares = [];
  bool _isLoading = true;

  Bill get bill => _bill;

  /// One share per member who splits this bill.
  List<BillShare> get shares => _shares;

  bool get isLoading => _isLoading;

  /// The share of [memberId], or null if they don't split this bill.
  BillShare? shareOf(String memberId) =>
      _shares.where((s) => s.memberId == memberId).firstOrNull;

  /// True when nothing is left to pay: someone paid the whole bill, or
  /// everyone paid their own share. See [isBillSettled].
  bool get isSettled => isBillSettled(_bill, _shares);

  /// True if nobody paid the whole bill yet, but some members already paid
  /// their own share. "I paid this bill" then means "I paid the rest".
  bool get isPartlyPaid => !_bill.isPaid && _shares.any((s) => s.isPaid);

  /// True while "I paid this bill" can be pressed: the bill is not settled.
  /// Waits for the shares, to know whether everyone already paid.
  bool get canPayBill => !_isLoading && !isSettled;

  /// True while the bill can be edited: nobody paid anything yet, not the
  /// whole bill and not a share, because editing splits the amount again.
  /// Also waits for the shares, because the form needs to know who splits
  /// the bill.
  bool get canEdit =>
      !_isLoading && !_bill.isPaid && !_shares.any((s) => s.isPaid);

  /// True if [memberId] can press "I paid my share": they split this bill
  /// and haven't paid their share yet. Before anyone paid the whole bill it
  /// means they paid the landlord or the company directly; after, that they
  /// gave their share to the member who paid.
  bool canPayShare(String memberId) {
    final share = shareOf(memberId);
    return share != null && !share.isPaid && _bill.paidBy != memberId;
  }

  Future<void> load() async {
    // The repository has no "get one bill", so the bill is found in the
    // list of its house. This also picks up a new paidBy after markBillPaid.
    final bills = await _repository.getBills(_bill.houseId);
    _bill = bills.firstWhere((b) => b.id == _bill.id, orElse: () => _bill);
    _shares = await _repository.getShares(_bill.id);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> markBillPaid(String memberId) async {
    await _repository.markBillPaid(_bill.id, memberId);
    await load();
  }

  Future<void> markSharePaid(String memberId) async {
    await _repository.markSharePaid(_bill.id, memberId);
    await load();
  }

  Future<void> delete() => _repository.deleteBill(_bill.id);

  /// The bill no longer comes back every month.
  Future<void> stopRepeating() async {
    await _repository.stopRepeating(_bill.id);
    await load();
  }

  bool _disposed = false;

  /// A load can still finish after the screen was closed; don't notify then.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _changes.cancel();
    super.dispose();
  }
}
