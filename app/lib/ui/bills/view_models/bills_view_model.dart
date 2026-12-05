import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/bill/bill_repository.dart';
import '../../../domain/bill_status.dart';
import '../../../domain/models/bill.dart';
import '../../../domain/models/bill_share.dart';

/// State of the Bills tab: the bills of the current house.
class BillsViewModel extends ChangeNotifier {
  /// [clock] is only given in tests, to decide which bills are overdue.
  BillsViewModel(this._repository, this.houseId, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now {
    // A housemate added or paid a bill on their phone.
    _changes = _repository.changes.listen((_) => load());
  }

  final BillRepository _repository;
  final String houseId;
  final DateTime Function() _clock;
  late final StreamSubscription<void> _changes;

  bool _isLoading = true;
  List<Bill> _bills = [];
  Map<String, List<BillShare>> _sharesOfBill = {};

  bool get isLoading => _isLoading;

  /// Bills of the house, the one due first at the top.
  List<Bill> get bills => _bills;

  /// Loads the bills again, e.g. after a bill was added or paid.
  ///
  /// First adds next month's copy of monthly bills whose due day has passed.
  /// This runs when the app opens and after every sync, which is what we
  /// want: the copy appears as soon as someone opens the app.
  Future<void> load() async {
    await _repository.createMonthlyCopies(houseId);
    final bills = await _repository.getBills(houseId);
    // The shares are needed to see bills that everyone paid share by share.
    _sharesOfBill = {
      for (final bill in bills) bill.id: await _repository.getShares(bill.id),
    };
    _bills = bills;
    _isLoading = false;
    notifyListeners();
  }

  /// True if nothing is left to pay for [bill]. See [isBillSettled].
  bool isSettled(Bill bill) => isBillSettled(bill, _sharesOf(bill));

  /// True if [bill] is not settled and its due day is already over.
  bool isOverdue(Bill bill) =>
      isBillOverdue(bill, _clock(), shares: _sharesOf(bill));

  List<BillShare> _sharesOf(Bill bill) => _sharesOfBill[bill.id] ?? const [];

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

/// True if [bill] is not settled and its due day is before the day of [now].
///
/// [shares] are the bill's shares: a bill everyone paid share by share is
/// not overdue. Days are compared in local time: a bill due today is not
/// overdue yet.
bool isBillOverdue(
  Bill bill,
  DateTime now, {
  List<BillShare> shares = const [],
}) {
  if (isBillSettled(bill, shares)) return false;
  final due = bill.dueDate.toLocal();
  final localNow = now.toLocal();
  final today = DateTime(localNow.year, localNow.month, localNow.day);
  return DateTime(due.year, due.month, due.day).isBefore(today);
}
