import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ogrenci_evim/domain/models/bill.dart';
import 'package:ogrenci_evim/ui/balances/view_models/spending_summary_view_model.dart';
import 'package:ogrenci_evim/utils/format.dart';

import '../../data/repositories/bill/fake_bill_repository.dart';
import '../test_app.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  late FakeBillRepository bills;

  setUp(() => bills = FakeBillRepository());

  group('SpendingSummaryViewModel', () {
    final january = DateTime(2027, 1, 20);

    test('starts at the current month and adds up its bills', () async {
      await bills.addBill(
        testBill(id: 'b1', dueDate: DateTime(2027, 1, 5, 12).toUtc()),
        ['m1'],
      );
      await bills.addBill(
        testBill(id: 'b2', dueDate: DateTime(2026, 12, 5, 12).toUtc()),
        ['m1'],
      );
      final viewModel = SpendingSummaryViewModel(
        bills,
        'h1',
        clock: () => january,
      );
      await viewModel.load();

      expect(viewModel.isLoading, isFalse);
      expect((viewModel.year, viewModel.month), (2027, 1));
      expect(viewModel.spending.billCount, 1);
      expect(viewModel.spending.totalKurus, 30000);
      viewModel.dispose();
    });

    test('moves between months across the new year', () async {
      final viewModel = SpendingSummaryViewModel(
        bills,
        'h1',
        clock: () => january,
      );
      await viewModel.load();

      viewModel.previousMonth();
      expect((viewModel.year, viewModel.month), (2026, 12));
      viewModel.nextMonth();
      viewModel.nextMonth();
      expect((viewModel.year, viewModel.month), (2027, 2));
      viewModel.dispose();
    });

    test('loads again when a bill changes on another phone', () async {
      final viewModel = SpendingSummaryViewModel(
        bills,
        'h1',
        clock: () => january,
      );
      await viewModel.load();
      expect(viewModel.spending.isEmpty, isTrue);

      await bills.addBill(
        testBill(dueDate: DateTime(2027, 1, 10, 12).toUtc()),
        ['m1'],
      );
      bills.changedElsewhere();
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.spending.totalKurus, 30000);
      viewModel.dispose();
    });
  });

  group('spending summary screen', () {
    // The screen starts at the real current month, so the bills are made
    // around it.
    final now = DateTime.now();
    DateTime inMonth(int monthsFromNow) =>
        DateTime(now.year, now.month + monthsFromNow, 15, 12).toUtc();
    String monthName(int monthsFromNow) {
      final month = DateTime(now.year, now.month + monthsFromNow);
      return formatMonth(month.year, month.month, 'tr');
    }

    Future<void> addBills() async {
      // This month: electricity ₺300 + ₺50, water ₺120,50.
      await bills.addBill(
        testBill(id: 'b1', amountKurus: 30000, dueDate: inMonth(0)),
        ['m1', 'm2'],
      );
      await bills.addBill(
        testBill(id: 'b2', amountKurus: 5000, dueDate: inMonth(0)),
        ['m1', 'm2'],
      );
      await bills.addBill(
        testBill(
          id: 'b3',
          category: BillCategory.water,
          amountKurus: 12050,
          dueDate: inMonth(0),
        ),
        ['m1', 'm2'],
      );
      // Last month: rent ₺5.000.
      await bills.addBill(
        testBill(
          id: 'b4',
          category: BillCategory.rent,
          amountKurus: 500000,
          dueDate: inMonth(-1),
        ),
        ['m1', 'm2'],
      );
    }

    /// Opens the Balances tab of Ayşe (m1) and Mehmet (m2).
    Future<void> pumpBalances(WidgetTester tester) async {
      // A tall screen, so the whole list fits without scrolling.
      await tester.binding.setSurfaceSize(const Size(400, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pumpTestApp(tester, setUp: ayseAndMehmet, bills: bills);
      await tester.tap(find.text('Borçlar'));
      await tester.pumpAndSettle();
    }

    Future<void> openSummary(WidgetTester tester) async {
      await tester.tap(find.text('Aylık harcama'));
      await tester.pumpAndSettle();
    }

    testWidgets('the Balances tab shows the card even without debts', (
      tester,
    ) async {
      await pumpBalances(tester);

      expect(find.text('Borç yok'), findsOneWidget);
      expect(find.text('Aylık harcama'), findsOneWidget);
      expect(find.text('Bu ay: ₺0,00'), findsOneWidget);
    });

    testWidgets('shows the total and every category of this month', (
      tester,
    ) async {
      await addBills();
      await pumpBalances(tester);
      expect(find.text('Bu ay: ₺470,50'), findsOneWidget);

      await openSummary(tester);

      expect(find.text(monthName(0)), findsOneWidget);
      expect(find.text('₺470,50'), findsOneWidget);
      expect(find.text('3 fatura'), findsOneWidget);
      expect(find.byType(BarChart), findsOneWidget);
      expect(find.text('Elektrik'), findsOneWidget);
      expect(find.text('₺350,00'), findsOneWidget);
      expect(find.text('Su'), findsOneWidget);
      expect(find.text('₺120,50'), findsOneWidget);
      // Last month's rent is not in this month.
      expect(find.text('Kira'), findsNothing);
      expect(find.text('₺5.000,00'), findsNothing);
    });

    testWidgets('the month picker moves to other months', (tester) async {
      await addBills();
      await pumpBalances(tester);
      await openSummary(tester);

      await tester.tap(find.byTooltip('Önceki ay'));
      await tester.pumpAndSettle();
      expect(find.text(monthName(-1)), findsOneWidget);
      expect(find.text('1 fatura'), findsOneWidget);
      expect(find.text('Kira'), findsOneWidget);
      expect(find.text('₺5.000,00'), findsNWidgets(2)); // total and rent
      expect(find.text('Elektrik'), findsNothing);

      await tester.tap(find.byTooltip('Sonraki ay'));
      await tester.tap(find.byTooltip('Sonraki ay'));
      await tester.pumpAndSettle();
      expect(find.text(monthName(1)), findsOneWidget);
      expect(find.text('Bu ay fatura yok'), findsOneWidget);
      expect(find.byType(BarChart), findsNothing);
    });
  });
}
