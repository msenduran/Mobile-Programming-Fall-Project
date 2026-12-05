import 'dart:math';

import '../utils/id.dart';
import 'models/bill.dart';

/// How monthly bills come back (rent, internet...).
///
/// Only the newest bill of a series repeats. When its due day has passed,
/// next month's copy is created and the old bill stops repeating, so the
/// copy is made once. "Stop repeating" therefore only has to change the
/// newest bill, and a copy that was deleted is not made again.
///
/// This file only decides *what* to create; `BillRepository` saves it.

/// One step of a monthly series: [from] stops repeating and [next] is its
/// copy for the following month.
///
/// [next] is null when the copy already exists (another phone made it and it
/// was synced here before [from] stopped repeating): then [from] only stops
/// repeating.
typedef MonthlyRepeat = ({Bill from, Bill? next});

/// The monthly bills of [bills] whose due day is over at [now], and the
/// copies to create for them, oldest first.
///
/// If the app was not opened for a few months, one copy is made for every
/// missed month, each made from the one before. Days are compared in local
/// time, like `isBillOverdue`: a bill due today has not passed yet.
List<MonthlyRepeat> monthlyRepeatsDue(List<Bill> bills, DateTime now) {
  final localNow = now.toLocal();
  final today = DateTime(localNow.year, localNow.month, localNow.day);
  final existingIds = {for (final bill in bills) bill.id};

  final repeats = <MonthlyRepeat>[];
  for (final bill in bills) {
    var from = bill;
    while (from.repeatsMonthly && _dueDay(from).isBefore(today)) {
      final next = nextMonthCopy(from, now);
      if (existingIds.contains(next.id)) {
        // The existing copy repeats on its own; it's handled in its turn.
        repeats.add((from: from, next: null));
        break;
      }
      repeats.add((from: from, next: next));
      from = next;
    }
  }
  return repeats;
}

/// The copy of [bill] for the month after its due date: same title, amount
/// and repeat day, nobody paid yet. Its id comes from [bill]'s id with
/// [idFrom], so every phone makes the same copy.
Bill nextMonthCopy(Bill bill, DateTime now) {
  final dueDate = nextMonthlyDueDate(bill.dueDate, bill.repeatDay!);
  final local = dueDate.toLocal();
  return Bill(
    id: idFrom('${bill.id}/${local.year}-${local.month}'),
    houseId: bill.houseId,
    title: bill.title,
    category: bill.category,
    amountKurus: bill.amountKurus,
    dueDate: dueDate,
    createdBy: bill.createdBy,
    createdAt: now.toUtc(),
    repeatDay: bill.repeatDay,
  );
}

/// The due date one month after [dueDate], on [repeatDay] or on the last day
/// of the month if that month is shorter.
///
/// Like the add bill form, the date is noon local time (as UTC), so the day
/// doesn't change when it is converted.
DateTime nextMonthlyDueDate(DateTime dueDate, int repeatDay) {
  final local = dueDate.toLocal();
  // DateTime(year, 13) is January of the next year.
  final month = DateTime(local.year, local.month + 1);
  // Day 0 of the month after is the last day of this month.
  final lastDay = DateTime(month.year, month.month + 1, 0).day;
  return DateTime(month.year, month.month, min(repeatDay, lastDay), 12).toUtc();
}

DateTime _dueDay(Bill bill) {
  final due = bill.dueDate.toLocal();
  return DateTime(due.year, due.month, due.day);
}
