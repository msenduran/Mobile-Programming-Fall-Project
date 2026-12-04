import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenci_evim/domain/models/bill.dart';
import 'package:ogrenci_evim/domain/spending_calculator.dart';

/// A bill due on [day] of [month] 2026 at noon, local time. Local time is
/// used so the tests work in every time zone.
Bill bill(
  String id,
  BillCategory category,
  int amountKurus, {
  int year = 2026,
  int month = 11,
  int day = 15,
  int hour = 12,
  String? paidBy,
}) => Bill(
  id: id,
  houseId: 'h1',
  title: id,
  category: category,
  amountKurus: amountKurus,
  dueDate: DateTime(year, month, day, hour).toUtc(),
  paidBy: paidBy,
  createdBy: 'm1',
  createdAt: DateTime.utc(2026, 10, 1),
);

void main() {
  MonthlySpending november(List<Bill> bills) =>
      calculateMonthlySpending(bills, year: 2026, month: 11);

  test('an empty month has 0 everywhere', () {
    final spending = november([]);

    expect(spending.totalKurus, 0);
    expect(spending.billCount, 0);
    expect(spending.isEmpty, isTrue);
    expect(spending.byCategory.keys, BillCategory.values);
    expect(spending.byCategory.values, everyElement(0));
  });

  test('adds up several categories and bills of the same category', () {
    final spending = november([
      bill('rent', BillCategory.rent, 900000),
      bill('elec1', BillCategory.electricity, 30000),
      bill('elec2', BillCategory.electricity, 12550),
      bill('water', BillCategory.water, 8075, paidBy: 'm2'),
    ]);

    expect(spending.totalKurus, 900000 + 30000 + 12550 + 8075);
    expect(spending.billCount, 4);
    expect(spending.isEmpty, isFalse);
    expect(spending.byCategory, {
      BillCategory.rent: 900000,
      BillCategory.electricity: 42550,
      BillCategory.water: 8075,
      BillCategory.gas: 0,
      BillCategory.internet: 0,
      BillCategory.other: 0,
    });
  });

  test('ignores bills of other months', () {
    final spending = november([
      bill('october', BillCategory.rent, 900000, month: 10),
      bill('in november', BillCategory.internet, 25000),
      bill('december', BillCategory.rent, 900000, month: 12),
      bill('last year', BillCategory.internet, 25000, year: 2025),
    ]);

    expect(spending.totalKurus, 25000);
    expect(spending.billCount, 1);
    expect(spending.byCategory[BillCategory.rent], 0);
    expect(spending.byCategory[BillCategory.internet], 25000);
  });

  test('the first and last minute of the month belong to it', () {
    final spending = november([
      bill('first', BillCategory.gas, 100, day: 1, hour: 0),
      bill('last', BillCategory.gas, 200, day: 30, hour: 23),
      bill('next', BillCategory.gas, 400, month: 12, day: 1, hour: 0),
    ]);

    expect(spending.totalKurus, 300);
  });

  test('paid and unpaid bills both count', () {
    final spending = november([
      bill('paid', BillCategory.other, 1000, paidBy: 'm1'),
      bill('unpaid', BillCategory.other, 2000),
    ]);

    expect(spending.byCategory[BillCategory.other], 3000);
  });
}
