import 'models/bill.dart';

/// How much a house spends in one month, in total and per category.
class MonthlySpending {
  const MonthlySpending({
    required this.year,
    required this.month,
    required this.totalKurus,
    required this.byCategory,
    required this.billCount,
  });

  final int year;

  /// 1 for January, 12 for December.
  final int month;

  /// Sum of all bills of the month, in kuruş.
  final int totalKurus;

  /// Sum per category, in kuruş. Every category is in the map, in the order
  /// of [BillCategory.values]; a category without bills has 0.
  final Map<BillCategory, int> byCategory;

  /// How many bills the month has.
  final int billCount;

  bool get isEmpty => billCount == 0;
}

/// Adds up the bills of one month: the total and the amount per category.
///
/// Rules:
/// - A bill belongs to the month of its due date, in local time. A bill due
///   on 1 December at 00:30 in Istanbul is a December bill, even though it is
///   still 30 November in UTC.
/// - Paid and unpaid bills both count: this is what the house spends, not
///   what has been paid so far.
/// - Bills of other months are ignored.
///
/// Like [calculateDebts], this is a pure function: it does not read the
/// database, so it is easy to test.
MonthlySpending calculateMonthlySpending(
  List<Bill> bills, {
  required int year,
  required int month,
}) {
  final byCategory = {for (final category in BillCategory.values) category: 0};
  var total = 0;
  var count = 0;

  for (final bill in bills) {
    final due = bill.dueDate.toLocal();
    if (due.year != year || due.month != month) continue;
    byCategory[bill.category] = byCategory[bill.category]! + bill.amountKurus;
    total += bill.amountKurus;
    count++;
  }

  return MonthlySpending(
    year: year,
    month: month,
    totalKurus: total,
    byCategory: byCategory,
    billCount: count,
  );
}
