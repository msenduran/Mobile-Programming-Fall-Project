import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenci_evim/domain/models/bill.dart';
import 'package:ogrenci_evim/ui/bills/view_models/add_bill_view_model.dart';
import 'package:ogrenci_evim/ui/bills/view_models/bill_detail_view_model.dart';
import 'package:ogrenci_evim/ui/bills/view_models/bills_view_model.dart';

import '../../data/repositories/bill/fake_bill_repository.dart';

void main() {
  group('isBillOverdue', () {
    final now = DateTime(2026, 12, 2, 15); // local time

    test('a bill due yesterday and not paid is overdue', () {
      final bill = testBill(dueDate: DateTime(2026, 12, 1, 12).toUtc());
      expect(isBillOverdue(bill, now), isTrue);
    });

    test('a bill due today is not overdue yet', () {
      final bill = testBill(dueDate: DateTime(2026, 12, 2, 12).toUtc());
      expect(isBillOverdue(bill, now), isFalse);
    });

    test('a paid bill is never overdue', () {
      final bill = testBill(
        dueDate: DateTime(2026, 11, 1, 12).toUtc(),
        paidBy: 'm1',
      );
      expect(isBillOverdue(bill, now), isFalse);
    });
  });

  test('BillsViewModel loads the bills of its house', () async {
    final repository = FakeBillRepository();
    await repository.addBill(testBill(id: 'b1'), ['m1']);
    await repository.addBill(testBill(id: 'b2', houseId: 'other'), ['m9']);

    final viewModel = BillsViewModel(repository, 'h1');
    expect(viewModel.isLoading, isTrue);
    await viewModel.load();
    expect(viewModel.isLoading, isFalse);
    expect(viewModel.bills.map((b) => b.id), ['b1']);
  });

  group('BillDetailViewModel', () {
    late FakeBillRepository repository;
    late BillDetailViewModel viewModel;

    setUp(() async {
      repository = FakeBillRepository();
      await repository.addBill(testBill(amountKurus: 30000), ['m1', 'm2']);
      viewModel = BillDetailViewModel(repository, repository.bills.first);
      await viewModel.load();
    });

    test('anyone can pay a bill nobody has paid', () {
      expect(viewModel.canPayBill, isTrue);
      expect(viewModel.canPayShare('m2'), isFalse);
    });

    test('after m1 pays the bill, m2 can pay their share', () async {
      await viewModel.markBillPaid('m1');
      expect(viewModel.bill.paidBy, 'm1');
      expect(viewModel.canPayBill, isFalse);
      expect(viewModel.canPayShare('m1'), isFalse, reason: 'payer');
      expect(viewModel.canPayShare('m2'), isTrue);

      await viewModel.markSharePaid('m2');
      expect(viewModel.shareOf('m2')!.isPaid, isTrue);
      expect(viewModel.canPayShare('m2'), isFalse);
    });

    test('delete removes the bill', () async {
      await viewModel.delete();
      expect(repository.bills, isEmpty);
    });
  });

  test('AddBillViewModel saves the bill at noon of the picked day', () async {
    final repository = FakeBillRepository();
    final viewModel = AddBillViewModel(
      repository,
      houseId: 'h1',
      createdBy: 'm1',
    );

    await viewModel.save(
      title: '  Aralık kira ',
      category: BillCategory.rent,
      amountKurus: 1000000,
      dueDay: DateTime(2026, 12, 5),
      memberIds: ['m1', 'm2', 'm3'],
    );

    final bill = repository.bills.single;
    expect(bill.title, 'Aralık kira');
    expect(bill.houseId, 'h1');
    expect(bill.createdBy, 'm1');
    expect(bill.dueDate.isUtc, isTrue);
    expect(bill.dueDate.toLocal(), DateTime(2026, 12, 5, 12));
    expect(repository.shares.map((s) => s.amountKurus), [
      333334,
      333333,
      333333,
    ]);
    expect(viewModel.isSaving, isFalse);
  });
}
