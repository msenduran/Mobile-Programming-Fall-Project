import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/bill/bill_repository.dart';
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

  /// True while "I paid this bill" can be pressed: nobody paid it yet.
  bool get canPayBill => !_bill.isPaid;

  /// True while the bill can be edited: nobody paid it yet. Also waits for
  /// the shares, because the form needs to know who splits the bill.
  bool get canEdit => !_isLoading && !_bill.isPaid;

  /// True if [memberId] can press "I paid my share": someone else paid the
  /// bill and this member still owes their share.
  bool canPayShare(String memberId) {
    final share = shareOf(memberId);
    return _bill.isPaid &&
        _bill.paidBy != memberId &&
        share != null &&
        !share.isPaid;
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
