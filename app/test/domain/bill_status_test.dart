import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenci_evim/domain/bill_status.dart';
import 'package:ogrenci_evim/domain/models/bill.dart';
import 'package:ogrenci_evim/domain/models/bill_share.dart';

void main() {
  Bill bill({String? paidBy}) => Bill(
    id: 'b1',
    houseId: 'h1',
    title: 'Aralık kira',
    category: BillCategory.rent,
    amountKurus: 1000000,
    dueDate: DateTime.utc(2026, 12, 5),
    paidBy: paidBy,
    createdBy: 'm1',
    createdAt: DateTime.utc(2026, 12, 1),
  );

  BillShare share(String memberId, {bool paid = false}) => BillShare(
    billId: 'b1',
    memberId: memberId,
    amountKurus: 500000,
    paidAt: paid ? DateTime.utc(2026, 12, 2) : null,
  );

  test('a bill nobody paid is not settled', () {
    expect(isBillSettled(bill(), [share('m1'), share('m2')]), isFalse);
  });

  test('a bill paid by one member is settled', () {
    expect(
      isBillSettled(bill(paidBy: 'm1'), [share('m1', paid: true), share('m2')]),
      isTrue,
    );
  });

  test('some shares paid is not enough', () {
    expect(
      isBillSettled(bill(), [share('m1', paid: true), share('m2')]),
      isFalse,
    );
  });

  test('every share paid settles the bill without a payer', () {
    expect(
      isBillSettled(bill(), [share('m1', paid: true), share('m2', paid: true)]),
      isTrue,
    );
  });

  test('without its shares, only paidBy counts', () {
    expect(isBillSettled(bill(), []), isFalse);
    expect(isBillSettled(bill(paidBy: 'm1'), []), isTrue);
  });
}
