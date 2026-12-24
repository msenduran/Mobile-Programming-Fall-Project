import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../data/repositories/bill/fake_bill_repository.dart';
import '../test_app.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  late FakeBillRepository bills;

  // A fixed "today" before the test bills' due date (10 December 2026), so
  // the results don't depend on the day the tests run.
  setUp(
    () => bills = FakeBillRepository()..clock = () => DateTime(2026, 12, 1, 9),
  );

  /// Scrolls the add bill form down to its save button. The list only
  /// builds what is on screen, so the button may not exist before this.
  Future<void> scrollToSave(WidgetTester tester) => tester.scrollUntilVisible(
    find.text('Kaydet'),
    200,
    scrollable: find.byType(Scrollable).first,
  );

  /// Opens the app in a house with Ayşe (m1, signed in) and Mehmet (m2),
  /// on a phone-sized screen so the whole add bill form fits.
  Future<TestWorld> pumpHouse(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(412, 915));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    return pumpTestApp(tester, setUp: ayseAndMehmet, bills: bills);
  }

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
    final world = await pumpHouse(tester);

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

    // Mehmet signs in (like opening the app on his phone) and gives his
    // share to Ayşe.
    world.auth.switchTo('mehmet');
    await world.settle(tester);
    await tester.tap(find.text('Payımı ödedim'));
    await tester.pumpAndSettle();
    expect(find.text('Payını verdi'), findsOneWidget);
    expect(bills.shares.every((s) => s.isPaid), isTrue);
  });

  testWidgets('paying only my share of an unpaid bill', (tester) async {
    await bills.addBill(testBill(), ['m1', 'm2']);
    final world = await pumpHouse(tester);
    await tester.tap(find.text('Kasım elektrik'));
    await tester.pumpAndSettle();

    // Nobody paid yet: both buttons, with a hint which one is which.
    expect(find.text('Bu faturayı ben ödedim'), findsOneWidget);
    expect(find.text('Payımı ödedim'), findsOneWidget);
    expect(find.textContaining('sadece kendi payını'), findsOneWidget);
    expect(find.byTooltip('Faturayı düzenle'), findsOneWidget);

    // Ayşe sent only her share to the company.
    await tester.tap(find.text('Payımı ödedim'));
    await tester.pumpAndSettle();
    expect(bills.bills.single.paidBy, isNull);
    expect(find.text('Payını verdi'), findsOneWidget); // Ayşe
    expect(find.text('Fatura henüz ödenmedi'), findsOneWidget); // Mehmet
    expect(find.text('Payımı ödedim'), findsNothing);
    expect(find.text('Kalanını ben ödedim'), findsOneWidget);
    expect(find.text('Ödenmedi'), findsOneWidget);
    // The amounts can't change any more.
    expect(find.byTooltip('Faturayı düzenle'), findsNothing);

    // Mehmet pays his share on his phone too: nothing is left to pay.
    world.auth.switchTo('mehmet');
    await world.settle(tester);
    await tester.tap(find.text('Payımı ödedim'));
    await tester.pumpAndSettle();
    expect(find.text('Herkes payını ödedi'), findsOneWidget);
    expect(find.text('Payını verdi'), findsNWidgets(2));
    expect(find.text('Kalanını ben ödedim'), findsNothing);
    expect(find.text('Payımı ödedim'), findsNothing);
    expect(bills.bills.single.paidBy, isNull);
  });

  testWidgets('a bill paid share by share is not overdue in the list', (
    tester,
  ) async {
    await bills.addBill(
      testBill(title: 'Ekim internet', dueDate: DateTime.utc(2020, 1, 1, 12)),
      ['m1', 'm2'],
    );
    await bills.markSharePaid('b1', 'm1');
    await bills.markSharePaid('b1', 'm2');
    await pumpHouse(tester);

    expect(find.textContaining('Gecikti'), findsNothing);
    expect(find.textContaining('Herkes payını ödedi'), findsOneWidget);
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

  testWidgets('editing an unpaid bill', (tester) async {
    await bills.addBill(testBill(amountKurus: 125050), ['m1']);
    await pumpHouse(tester);
    await tester.tap(find.text('Kasım elektrik'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Faturayı düzenle'));
    await tester.pumpAndSettle();

    // The form starts with the bill as it is now.
    expect(find.text('Faturayı düzenle'), findsOneWidget);
    expect(find.text('Kasım elektrik'), findsOneWidget);
    expect(find.text('1250,50'), findsOneWidget);
    expect(find.text('10 Ara 2026'), findsOneWidget);
    CheckboxListTile tile(String name) => tester.widget<CheckboxListTile>(
      find.widgetWithText(CheckboxListTile, name),
    );
    expect(tile('Ayşe').value, isTrue);
    expect(tile('Mehmet').value, isFalse);

    await tester.enterText(find.byType(TextFormField).at(0), 'Aralık elektrik');
    await tester.enterText(find.byType(TextFormField).at(1), '400');
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Mehmet'));
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    // Back on the detail screen, with the new details.
    expect(find.text('Aralık elektrik'), findsOneWidget);
    expect(find.text('₺400,00'), findsOneWidget);
    expect(find.text('₺200,00'), findsNWidgets(2));
    expect(bills.bills.single.id, 'b1');
  });

  testWidgets('splitting a bill with custom amounts', (tester) async {
    await pumpHouse(tester);
    await tester.tap(find.text('Fatura ekle'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Aralık kira');
    await tester.enterText(find.byType(TextFormField).at(1), '10000');
    await tester.ensureVisible(find.text('Farklı tutarlar'));
    await tester.tap(find.text('Farklı tutarlar'));
    await tester.pumpAndSettle();

    // The fields start with the even split.
    final ayse = find.byKey(const ValueKey('share-m1'));
    final mehmet = find.byKey(const ValueKey('share-m2'));
    expect(tester.widget<TextFormField>(ayse).controller!.text, '5000,00');
    expect(tester.widget<TextFormField>(mehmet).controller!.text, '5000,00');

    // The bigger room pays more; the form shows what is not shared yet.
    await tester.enterText(ayse, '6000');
    await tester.pump();
    expect(find.text('Paylar faturayı ₺1.000,00 aşıyor'), findsOneWidget);
    await tester.enterText(mehmet, '3000');
    await tester.pump();
    expect(find.text('Paylaştırılacak ₺1.000,00 kaldı'), findsOneWidget);

    // Saving is refused until the shares add up to the bill.
    await scrollToSave(tester);
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(
      find.text('Payların toplamı ₺9.000,00, fatura ise ₺10.000,00'),
      findsOneWidget,
    );
    expect(bills.bills, isEmpty);

    await tester.enterText(mehmet, '4000');
    await tester.pump();
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(find.text('Aralık kira'), findsOneWidget);
    expect(bills.shares.map((s) => s.amountKurus), [600000, 400000]);
  });

  testWidgets('a bill with custom amounts opens with them in edit mode', (
    tester,
  ) async {
    await bills.addBill(
      testBill(amountKurus: 1000000),
      ['m1', 'm2'],
      amountsKurus: [600000, 400000],
    );
    await pumpHouse(tester);
    await tester.tap(find.text('Kasım elektrik'));
    await tester.pumpAndSettle();

    // The detail screen shows each member's own amount.
    expect(find.text('₺6.000,00'), findsOneWidget);
    expect(find.text('₺4.000,00'), findsOneWidget);

    await tester.tap(find.byTooltip('Faturayı düzenle'));
    await tester.pumpAndSettle();

    final ayse = find.byKey(const ValueKey('share-m1'));
    final mehmet = find.byKey(const ValueKey('share-m2'));
    expect(tester.widget<TextFormField>(ayse).controller!.text, '6000,00');
    expect(tester.widget<TextFormField>(mehmet).controller!.text, '4000,00');

    // Back to an even split.
    await tester.ensureVisible(find.text('Eşit'));
    await tester.tap(find.text('Eşit'));
    await tester.pumpAndSettle();
    expect(ayse, findsNothing);
    await scrollToSave(tester);
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(bills.shares.map((s) => s.amountKurus), [500000, 500000]);
  });

  testWidgets('a bill can be added as a monthly bill', (tester) async {
    await pumpHouse(tester);
    await tester.tap(find.text('Fatura ekle'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Aralık kira');
    await tester.enterText(find.byType(TextFormField).at(1), '10000');
    await tester.tap(find.text('Her ay tekrarla'));
    await tester.pump();
    await scrollToSave(tester);
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    // It repeats on the day of its due date (today, the form's default).
    final bill = bills.bills.single;
    expect(bill.repeatDay, bill.dueDate.toLocal().day);
  });

  testWidgets('a monthly bill comes back after its due day', (tester) async {
    bills.clock = () => DateTime(2026, 12, 11, 9);
    await bills.addBill(testBill(repeatDay: 10), ['m1', 'm2']);
    await pumpHouse(tester);

    // November's bill (due 10 December) and its copy for January.
    expect(find.text('Kasım elektrik'), findsNWidgets(2));
    expect(find.textContaining('10 Oca 2027'), findsOneWidget);
  });

  testWidgets('stopping a monthly bill from the detail screen', (tester) async {
    await bills.addBill(testBill(repeatDay: 10), ['m1', 'm2']);
    await pumpHouse(tester);
    await tester.tap(find.text('Kasım elektrik'));
    await tester.pumpAndSettle();

    expect(find.text('Her ayın 10. günü tekrarlanır'), findsOneWidget);
    await tester.tap(find.text('Durdur'));
    await tester.pumpAndSettle();
    expect(find.text('Tekrar durdurulsun mu?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Durdur'));
    await tester.pumpAndSettle();

    expect(find.text('Her ayın 10. günü tekrarlanır'), findsNothing);
    expect(bills.bills.single.repeatDay, isNull);
  });

  testWidgets('a paid bill has no edit button', (tester) async {
    await bills.addBill(testBill(paidBy: 'm2'), ['m1', 'm2']);
    await pumpHouse(tester);
    await tester.tap(find.text('Kasım elektrik'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Faturayı sil'), findsOneWidget);
    expect(find.byTooltip('Faturayı düzenle'), findsNothing);
  });
}
