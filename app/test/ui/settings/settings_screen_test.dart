import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../data/repositories/bill/fake_bill_repository.dart';
import '../test_app.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  testWidgets('shows the invite code and the housemates', (tester) async {
    await pumpTestApp(tester, setUp: ayseAndMehmet);
    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();

    expect(find.text('K7Q2XM'), findsOneWidget);
    expect(find.text('Ayşe (sen)'), findsOneWidget);
    expect(find.text('Mehmet'), findsOneWidget);
  });

  testWidgets('a housemate who joins on their phone appears', (tester) async {
    final world = await pumpTestApp(tester, setUp: ayseAndMehmet);
    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();

    world.houses.addMember(world.session.house!.id, 'Samet', 'samet');
    await world.settle(tester);
    expect(find.text('Samet'), findsOneWidget);
  });

  testWidgets('signing out goes back to the sign in screen', (tester) async {
    final world = await pumpTestApp(tester, setUp: ayseAndMehmet);
    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();

    // Below theme and language, out of the test screen.
    await tester.scrollUntilVisible(
      find.text('Çıkış yap'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    // The dialog's button.
    await tester.tap(find.text('Çıkış yap').last);
    await world.settle(tester);

    expect(world.session.isSignedIn, isFalse);
    expect(find.text('Hesabın yok mu? Kayıt ol'), findsOneWidget);
  });

  testWidgets('theme and language selections update the app', (tester) async {
    await pumpTestApp(tester, setUp: ayseAndMehmet);
    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Tema'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Tema'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Koyu'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    await tester.scrollUntilVisible(
      find.text('Dil'),
      100,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Dil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).locale,
      const Locale('en'),
    );
    expect(find.text('Theme'), findsOneWidget);
  });

  group('leaving the house', () {
    late FakeBillRepository bills;

    setUp(() => bills = FakeBillRepository());

    /// Opens the settings of a house with Ayşe (m1, signed in) and Mehmet
    /// (m2), and taps "Evden ayrıl".
    Future<TestWorld> tapLeave(WidgetTester tester) async {
      final world = await pumpTestApp(
        tester,
        setUp: ayseAndMehmet,
        bills: bills,
      );
      await tester.tap(find.byTooltip('Ayarlar'));
      await tester.pumpAndSettle();
      // Below theme and language, out of the test screen.
      await tester.scrollUntilVisible(
        find.text('Evden ayrıl'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Evden ayrıl'));
      await tester.pumpAndSettle();
      return world;
    }

    testWidgets('says why a member with open debts cannot leave', (
      tester,
    ) async {
      // Mehmet paid the bill; Ayşe still owes her share.
      await bills.addBill(testBill(amountKurus: 30000, paidBy: 'm2'), [
        'm1',
        'm2',
      ]);
      final world = await tapLeave(tester);

      expect(find.text('Henüz ayrılamazsın'), findsOneWidget);
      expect(
        find.text('• Ev arkadaşlarına ₺150,00 borcun var'),
        findsOneWidget,
      );
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();

      expect(world.session.hasHouse, isTrue);
      expect(world.houses.members.any((m) => m.hasLeft), isFalse);
    });

    testWidgets('a member with nothing open leaves and sees the welcome '
        'screen', (tester) async {
      final world = await tapLeave(tester);

      expect(find.text('Evden ayrılınsın mı?'), findsOneWidget);
      // The dialog's button.
      await tester.tap(find.widgetWithText(FilledButton, 'Evden ayrıl'));
      await world.settle(tester);

      expect(world.session.hasHouse, isFalse);
      expect(find.text('Öğrenci Evim\'e hoş geldin'), findsOneWidget);
      final ayse = world.houses.members.firstWhere((m) => m.name == 'Ayşe');
      expect(ayse.hasLeft, isTrue);
      expect(world.houses.syncing, isNull);
    });

    testWidgets('without internet the member stays in the house', (
      tester,
    ) async {
      final world = await tapLeave(tester);
      world.houses.failLeaving = true;

      await tester.tap(find.widgetWithText(FilledButton, 'Evden ayrıl'));
      await world.settle(tester);

      expect(
        find.text('Bunun için internet bağlantısı gerekli'),
        findsOneWidget,
      );
      expect(world.session.hasHouse, isTrue);
    });
  });
}
