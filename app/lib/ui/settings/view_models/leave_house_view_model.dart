import 'package:flutter/foundation.dart';

import '../../../data/repositories/bill/bill_repository.dart';
import '../../../domain/leave_check.dart';
import '../../../domain/models/bill_share.dart';
import '../../core/session_view_model.dart';

/// "Leave the house" on the settings screen: checks whether the current
/// member may leave, then leaves.
class LeaveHouseViewModel extends ChangeNotifier {
  LeaveHouseViewModel(this._bills, this._session);

  final BillRepository _bills;
  final SessionViewModel _session;

  bool _isBusy = false;

  /// True while checking or leaving, so the button can't be pressed twice.
  bool get isBusy => _isBusy;

  /// What is still open between the current member and the house. They can
  /// leave if [LeaveCheck.canLeave] is true.
  Future<LeaveCheck> check() => _busy(() async {
    final houseId = _session.house!.id;
    final bills = await _bills.getBills(houseId);
    final shares = <BillShare>[
      for (final bill in bills) ...await _bills.getShares(bill.id),
    ];
    return checkLeaving(_session.currentMember!.id, bills, shares);
  });

  /// Leaves the house. Throws `OfflineException` without internet.
  Future<void> leave() => _busy(_session.leaveHouse);

  Future<T> _busy<T>(Future<T> Function() work) async {
    _isBusy = true;
    notifyListeners();
    try {
      return await work();
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  bool _disposed = false;

  /// After leaving, the settings screen is already closed; don't notify then.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
