import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenci_evim/domain/leave_check.dart';
import 'package:ogrenci_evim/domain/models/bill.dart';
import 'package:ogrenci_evim/domain/models/bill_share.dart';

// Members used in the tests: Ayşe (who wants to leave) and Mehmet.
const ayse = 'ayse';
const mehmet = 'mehmet';

Bill bill(String id, {String? paidBy, int? repeatDay}) => Bill(
  id: id,
  houseId: 'h1',
  title: id,
  category: BillCategory.other,
  amountKurus: 20000,
  dueDate: DateTime.utc(2026, 11, 30),
  paidBy: paidBy,
  createdBy: ayse,
  createdAt: DateTime.utc(2026, 11, 1),
  repeatDay: repeatDay,
);

BillShare share(String billId, String memberId, {bool paid = false}) =>
    BillShare(
      billId: billId,
      memberId: memberId,
      amountKurus: 10000,
      paidAt: paid ? DateTime.utc(2026, 11, 20) : null,
    );

void main() {
  test('a member with nothing open can leave', () {
    final check = checkLeaving(ayse, [], []);

    expect(check.canLeave, isTrue);
  });

  test('a settled bill does not stop anyone from leaving', () {
    final bills = [bill('water', paidBy: mehmet)];
    final shares = [share('water', mehmet), share('water', ayse, paid: true)];

    expect(checkLeaving(ayse, bills, shares).canLeave, isTrue);
  });

  test('a member who owes a housemate cannot leave', () {
    final bills = [bill('water', paidBy: mehmet)];
    final shares = [share('water', mehmet), share('water', ayse)];

    final check = checkLeaving(ayse, bills, shares);

    expect(check.canLeave, isFalse);
    expect(check.owesKurus, 10000);
    expect(check.owedKurus, 0);
  });

  test('a member whom a housemate owes cannot leave', () {
    final bills = [bill('water', paidBy: ayse)];
    final shares = [share('water', ayse), share('water', mehmet)];

    final check = checkLeaving(ayse, bills, shares);

    expect(check.canLeave, isFalse);
    expect(check.owedKurus, 10000);
    expect(check.owesKurus, 0);
  });

  test('an unpaid bill with an open share stops leaving', () {
    final bills = [bill('rent')];
    final shares = [share('rent', ayse), share('rent', mehmet)];

    final check = checkLeaving(ayse, bills, shares);

    expect(check.canLeave, isFalse);
    expect(check.unpaidBills, 1);
    // Nobody paid it yet, so nobody owes anybody.
    expect(check.owesKurus, 0);
  });

  test('an unpaid bill does not count if the own share is paid', () {
    final bills = [bill('rent')];
    final shares = [share('rent', ayse, paid: true), share('rent', mehmet)];

    expect(checkLeaving(ayse, bills, shares).canLeave, isTrue);
  });

  test('bills of other members do not count', () {
    final bills = [bill('gym')];
    final shares = [share('gym', mehmet)];

    expect(checkLeaving(ayse, bills, shares).canLeave, isTrue);
  });

  test('a monthly bill the member is in stops leaving', () {
    final bills = [bill('rent', paidBy: mehmet, repeatDay: 30)];
    final shares = [share('rent', mehmet), share('rent', ayse, paid: true)];

    final check = checkLeaving(ayse, bills, shares);

    expect(check.canLeave, isFalse);
    expect(check.monthlyBills, 1);
    expect(check.unpaidBills, 0);
  });
}
