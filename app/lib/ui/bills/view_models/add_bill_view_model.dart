import 'package:flutter/foundation.dart';

import '../../../data/repositories/bill/bill_repository.dart';
import '../../../domain/models/bill.dart';
import '../../../utils/id.dart';

/// Saves a new bill from the add bill form.
///
/// The form fields themselves are short-lived UI state and stay in the
/// screen's State; this ViewModel only turns them into a [Bill].
class AddBillViewModel extends ChangeNotifier {
  /// [clock] is only given in tests, for `createdAt`.
  AddBillViewModel(
    this._repository, {
    required this.houseId,
    required this.createdBy,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final BillRepository _repository;
  final String houseId;

  /// The current member, who is adding the bill.
  final String createdBy;
  final DateTime Function() _clock;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  /// Saves the bill and splits it evenly between [memberIds].
  ///
  /// [dueDay] is the day picked in the date picker. It is saved as noon on
  /// that day in local time, so the day doesn't change when it is converted
  /// to UTC and back.
  Future<void> save({
    required String title,
    required BillCategory category,
    required int amountKurus,
    required DateTime dueDay,
    required List<String> memberIds,
  }) async {
    _isSaving = true;
    notifyListeners();
    try {
      final bill = Bill(
        id: newId(),
        houseId: houseId,
        title: title.trim(),
        category: category,
        amountKurus: amountKurus,
        dueDate: DateTime(dueDay.year, dueDay.month, dueDay.day, 12).toUtc(),
        createdBy: createdBy,
        createdAt: _clock().toUtc(),
      );
      await _repository.addBill(bill, memberIds);
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
