import 'package:flutter/foundation.dart';

import '../../../data/repositories/bill/bill_repository.dart';
import '../../../domain/models/bill.dart';
import '../../../utils/id.dart';

/// Saves a new or edited bill from the add bill form.
///
/// The form fields themselves are short-lived UI state and stay in the
/// screen's State; this ViewModel only turns them into a [Bill].
class AddBillViewModel extends ChangeNotifier {
  /// [clock] is only given in tests, for `createdAt`.
  AddBillViewModel(
    this._repository, {
    required this.houseId,
    required this.createdBy,
    this.editedBill,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final BillRepository _repository;
  final String houseId;

  /// The current member, who is adding the bill.
  final String createdBy;

  /// The bill that is being edited, or null when adding a new one.
  final Bill? editedBill;
  final DateTime Function() _clock;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  /// Saves the bill and splits it between [memberIds]: evenly, or with
  /// [amountsKurus] (one amount per member, in the same order) when the
  /// members pay different amounts.
  ///
  /// If [repeatMonthly] is true, the bill comes back every month on the day
  /// of [dueDay].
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
    List<int>? amountsKurus,
    bool repeatMonthly = false,
  }) async {
    _isSaving = true;
    notifyListeners();
    try {
      final old = editedBill;
      final bill = Bill(
        id: old?.id ?? newId(),
        houseId: old?.houseId ?? houseId,
        title: title.trim(),
        category: category,
        amountKurus: amountKurus,
        dueDate: DateTime(dueDay.year, dueDay.month, dueDay.day, 12).toUtc(),
        createdBy: old?.createdBy ?? createdBy,
        createdAt: old?.createdAt ?? _clock().toUtc(),
        repeatDay: repeatMonthly ? dueDay.day : null,
      );
      old == null
          ? await _repository.addBill(
              bill,
              memberIds,
              amountsKurus: amountsKurus,
            )
          : await _repository.updateBill(
              bill,
              memberIds,
              amountsKurus: amountsKurus,
            );
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
