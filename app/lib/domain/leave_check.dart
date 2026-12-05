import 'bill_status.dart';
import 'debt_calculator.dart';
import 'models/bill.dart';
import 'models/bill_share.dart';

/// Whether a member can leave the house, and if not, why.
///
/// A member can only leave when nothing about money is left open between
/// them and the house, because after leaving they no longer see its bills:
///
/// - [owesKurus]: what they still owe housemates ([calculateDebts]),
/// - [owedKurus]: what housemates still owe them,
/// - [unpaidBills]: bills nobody has paid yet in which their own share is
///   still open (when someone pays it, they would owe that share),
/// - [monthlyBills]: monthly bills they are part of; next month's copy would
///   be split with them again (see `monthly_repeat.dart`).
class LeaveCheck {
  const LeaveCheck({
    required this.owesKurus,
    required this.owedKurus,
    required this.unpaidBills,
    required this.monthlyBills,
  });

  final int owesKurus;
  final int owedKurus;
  final int unpaidBills;
  final int monthlyBills;

  bool get canLeave =>
      owesKurus == 0 && owedKurus == 0 && unpaidBills == 0 && monthlyBills == 0;
}

/// Checks the house's [bills] and their [shares] for [memberId]. A pure
/// function, like [calculateDebts], so it is easy to test.
LeaveCheck checkLeaving(
  String memberId,
  List<Bill> bills,
  List<BillShare> shares,
) {
  final debts = calculateDebts(bills, shares);
  final sharesOfBill = <String, List<BillShare>>{};
  for (final share in shares) {
    (sharesOfBill[share.billId] ??= []).add(share);
  }

  var unpaidBills = 0;
  var monthlyBills = 0;
  for (final bill in bills) {
    final billShares = sharesOfBill[bill.id] ?? const <BillShare>[];
    final mine = billShares.where((s) => s.memberId == memberId).firstOrNull;
    if (mine == null) continue;
    if (!bill.isPaid && !mine.isPaid && !isBillSettled(bill, billShares)) {
      unpaidBills++;
    }
    if (bill.repeatsMonthly) monthlyBills++;
  }

  return LeaveCheck(
    owesKurus: debts
        .where((d) => d.fromMemberId == memberId)
        .fold(0, (sum, d) => sum + d.amountKurus),
    owedKurus: debts
        .where((d) => d.toMemberId == memberId)
        .fold(0, (sum, d) => sum + d.amountKurus),
    unpaidBills: unpaidBills,
    monthlyBills: monthlyBills,
  );
}
