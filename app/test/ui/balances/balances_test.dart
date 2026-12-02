import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ogrenci_evim/data/repositories/bill/bill_repository.dart';
import 'package:ogrenci_evim/ui/balances/view_models/balances_view_model.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/bill/fake_bill_repository.dart';
import '../test_app.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  late FakeBillRepository bills;

  /// m1 paid ₺300 electricity split by m1, m2, m3 (₺100 each) and m2 paid
  /// ₺60 water split by m1, m2 (₺30 each). m3 already gave their share.
  ///
  /// Result: m2 owes m1 ₺100 - ₺30 = ₺70.
  Future<void> addBills() async {
    await bills.addBill(testBill(id: 'b1', amountKurus: 30000, paidBy: 'm1'), [
      'm1',
      'm2',
      'm3',
    ]);
    await bills.markSharePaid('b1', 'm3');
    await bills.addBill(
      testBill(id: 'b2', title: 'Su', amountKurus: 6000, paidBy: 'm2'),
      ['m1', 'm2'],
    );
  }

  setUp(() => bills = FakeBillRepository());

  test('BalancesViewModel calculates debts and totals', () async {
    await addBills();
    final viewModel = BalancesViewModel(bills, 'h1');
    await viewModel.load();

    expect(viewModel.debts, hasLength(1));
    expect(viewModel.debts.single.fromMemberId, 'm2');
    expect(viewModel.debts.single.toMemberId, 'm1');
    expect(viewModel.totalOwedBy('m2'), 7000);
    expect(viewModel.totalOwedTo('m1'), 7000);
    expect(viewModel.totalOwedBy('m3'), 0);
  });

  Future<void> pumpHouse(WidgetTester tester) async {
    await pumpTestApp(
      tester,
      setUp: (session) async {
        await session.createHouse('Avcılar Evi', 'Ayşe'); // m1
        await session.addMember('Mehmet'); // m2
        await session.addMember('Samet'); // m3
      },
      extraProviders: [Provider<BillRepository>.value(value: bills)],
    );
    await tester.tap(find.text('Borçlar'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the empty state when nobody owes anything', (
    tester,
  ) async {
    await pumpHouse(tester);
    expect(find.text('Borç yok'), findsOneWidget);
  });

  testWidgets('shows my totals and every debt', (tester) async {
    await addBills();
    await pumpHouse(tester);

    expect(find.text('Borcun'), findsOneWidget);
    expect(find.text('₺0,00'), findsOneWidget); // Ayşe owes nothing
    expect(find.text('Alacağın'), findsOneWidget);
    expect(find.text('₺70,00'), findsNWidgets(2)); // her total and the debt
    expect(find.text('Mehmet → Ayşe (sen)'), findsOneWidget);
  });
}
