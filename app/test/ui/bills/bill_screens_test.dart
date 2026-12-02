import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ogrenci_evim/data/repositories/bill/bill_repository.dart';
import 'package:ogrenci_evim/ui/core/session_view_model.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/bill/fake_bill_repository.dart';
import '../test_app.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  late FakeBillRepository bills;

  setUp(() => bills = FakeBillRepository());

  /// Opens the app in a house with Ayşe (m1, current member) and Mehmet (m2).
  Future<SessionViewModel> pumpHouse(WidgetTester tester) => pumpTestApp(
    tester,
    setUp: (session) async {
      await session.createHouse('Avcılar Evi', 'Ayşe');
      await session.addMember('Mehmet');
    },
    extraProviders: [Provider<BillRepository>.value(value: bills)],
  );

  testWidgets('shows the empty state when there are no bills', (tester) async {
    await pumpHouse(tester);
    expect(find.text('Henüz fatura yok'), findsOneWidget);
  });

  testWidgets('lists bills with amount and who paid', (tester) async {
    await bills.addBill(testBill(id: 'b1', title: 'Kasım elektrik'), [
      'm1',
      'm2',
    ]);
    await bills.addBill(
      testBill(id: 'b2', title: 'Kasım su', amountKurus: 12050, paidBy: 'm2'),
      ['m1', 'm2'],
    );
    await pumpHouse(tester);

    expect(find.text('Kasım elektrik'), findsOneWidget);
    expect(find.text('₺300,00'), findsOneWidget);
    expect(find.text('Kasım su'), findsOneWidget);
    expect(find.text('₺120,50'), findsOneWidget);
    expect(find.textContaining('Mehmet ödedi'), findsOneWidget);
  });

  testWidgets('marks an old unpaid bill as overdue', (tester) async {
    await bills.addBill(
      testBill(title: 'Ekim internet', dueDate: DateTime.utc(2020, 1, 1, 12)),
      ['m1'],
    );
    await pumpHouse(tester);
    expect(find.textContaining('Gecikti'), findsOneWidget);
  });

  testWidgets('paying a bill and a share from the detail screen', (
    tester,
  ) async {
    await bills.addBill(testBill(), ['m1', 'm2']);
    final session = await pumpHouse(tester);

    await tester.tap(find.text('Kasım elektrik'));
    await tester.pumpAndSettle();
    expect(find.text('Ayşe (sen)'), findsOneWidget);
    expect(find.text('₺150,00'), findsNWidgets(2));

    // Ayşe paid the whole bill.
    await tester.tap(find.text('Bu faturayı ben ödedim'));
    await tester.pumpAndSettle();
    expect(find.text('Faturayı ödedi'), findsOneWidget);
    expect(find.text('Payını vermedi'), findsOneWidget);
    expect(find.text('Payımı ödedim'), findsNothing);

    // Now Mehmet uses the phone and gives his share to Ayşe.
    await tester.runAsync(() => session.switchMember(session.members.last.id));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Payımı ödedim'));
    await tester.pumpAndSettle();
    expect(find.text('Payını verdi'), findsOneWidget);
    expect(bills.shares.every((s) => s.isPaid), isTrue);
  });

  testWidgets('add bill form checks title, amount and members', (tester) async {
    await pumpHouse(tester);
    await tester.tap(find.text('Fatura ekle'));
    await tester.pumpAndSettle();

    // Nothing filled in.
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(find.text('Bu alan boş bırakılamaz'), findsNWidgets(2));

    // Invalid and zero amounts.
    await tester.enterText(find.byType(TextFormField).at(1), '12abc');
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(find.text('Geçerli bir tutar gir'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), '0');
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(find.text('Tutar sıfırdan büyük olmalı'), findsOneWidget);

    // Nobody shares the bill.
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Ayşe'));
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Mehmet'));
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(find.text('En az bir kişi seç'), findsOneWidget);
    expect(bills.bills, isEmpty);
  });

  testWidgets('saving the form adds the bill to the list', (tester) async {
    await pumpHouse(tester);
    await tester.tap(find.text('Fatura ekle'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Aralık kira');
    await tester.enterText(find.byType(TextFormField).at(1), '10000');
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(find.text('Aralık kira'), findsOneWidget);
    expect(find.text('₺10.000,00'), findsOneWidget);
    expect(bills.shares.map((s) => s.amountKurus), [500000, 500000]);
  });
}
