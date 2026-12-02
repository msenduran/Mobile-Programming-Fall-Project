import 'package:flutter/foundation.dart';

import '../../../data/repositories/bill/bill_repository.dart';
import '../../../domain/debt_calculator.dart';
import '../../../domain/models/bill_share.dart';
import '../../../domain/models/debt.dart';

/// State of the Balances tab: who owes whom in the current house.
///
/// Debts are not stored; they are calculated from the bills and shares with
/// [calculateDebts] every time the tab is opened.
class BalancesViewModel extends ChangeNotifier {
  BalancesViewModel(this._repository, this.houseId);

  final BillRepository _repository;
  final String houseId;

  bool _isLoading = true;
  List<Debt> _debts = [];

  bool get isLoading => _isLoading;

  /// Every debt in the house, largest first.
  List<Debt> get debts => _debts;

  Future<void> load() async {
    final bills = await _repository.getBills(houseId);
    final shares = <BillShare>[
      for (final bill in bills) ...await _repository.getShares(bill.id),
    ];
    _debts = calculateDebts(bills, shares);
    _isLoading = false;
    notifyListeners();
  }

  /// How much [memberId] has to pay to others in total, in kuruş.
  int totalOwedBy(String memberId) => _debts
      .where((d) => d.fromMemberId == memberId)
      .fold(0, (sum, d) => sum + d.amountKurus);

  /// How much others have to pay to [memberId] in total, in kuruş.
  int totalOwedTo(String memberId) => _debts
      .where((d) => d.toMemberId == memberId)
      .fold(0, (sum, d) => sum + d.amountKurus);
}
