import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/bill/bill_repository.dart';
import '../../../domain/models/bill.dart';
import '../../../domain/spending_calculator.dart';

/// State of the monthly spending screen: the chosen month and how much the
/// house spends in it.
///
/// The bills are loaded once; moving to another month only adds them up
/// again with [calculateMonthlySpending].
class SpendingSummaryViewModel extends ChangeNotifier {
  /// [clock] is only given in tests, to decide which month is shown first.
  SpendingSummaryViewModel(
    this._repository,
    this.houseId, {
    DateTime Function()? clock,
  }) {
    final now = (clock ?? DateTime.now)();
    _year = now.year;
    _month = now.month;
    // A housemate added or changed a bill on their phone.
    _changes = _repository.changes.listen((_) => load());
  }

  final BillRepository _repository;
  final String houseId;
  late final StreamSubscription<void> _changes;

  bool _isLoading = true;
  List<Bill> _bills = [];
  late int _year;
  late int _month;
  late MonthlySpending _spending = _calculate();

  bool get isLoading => _isLoading;

  /// The month shown, starting with the current one.
  int get year => _year;

  /// 1 for January, 12 for December.
  int get month => _month;

  /// Total and per category for [year] and [month].
  MonthlySpending get spending => _spending;

  Future<void> load() async {
    _bills = await _repository.getBills(houseId);
    _isLoading = false;
    _spending = _calculate();
    notifyListeners();
  }

  void previousMonth() => _moveMonth(-1);

  void nextMonth() => _moveMonth(1);

  void _moveMonth(int by) {
    // DateTime handles the year: month 0 is December of the year before.
    final moved = DateTime(_year, _month + by);
    _year = moved.year;
    _month = moved.month;
    _spending = _calculate();
    notifyListeners();
  }

  MonthlySpending _calculate() =>
      calculateMonthlySpending(_bills, year: _year, month: _month);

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
