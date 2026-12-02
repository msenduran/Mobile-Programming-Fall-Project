import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_app.dart';

void main() {
  testWidgets('a signed in user without a house sees the welcome screen', (
    tester,
  ) async {
    await pumpTestApp(tester);
    expect(find.text("Öğrenci Evim'e hoş geldin"), findsOneWidget);
    expect(find.text('Ev oluştur'), findsOneWidget);
    expect(find.text('Davet koduyla katıl'), findsOneWidget);
  });

  testWidgets('create form shows errors for empty names', (tester) async {
    await pumpTestApp(tester);
    await tester.tap(find.text('Ev oluştur'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Ev oluştur'));
    await tester.pumpAndSettle();
    expect(find.text('Bu alan boş bırakılamaz'), findsNWidgets(2));
  });

  testWidgets('creating a house shows the invite code and opens home', (
    tester,
  ) async {
    final world = await pumpTestApp(tester);
    await tester.tap(find.text('Ev oluştur'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Avcılar Evi');
    await tester.enterText(find.byType(TextFormField).at(1), 'Ayşe');
    await tester.tap(find.widgetWithText(FilledButton, 'Ev oluştur'));
    await world.settle(tester);

    expect(find.text('Ev oluşturuldu'), findsOneWidget);
    expect(find.text('K7Q2XM'), findsOneWidget);

    await tester.tap(find.text('Devam'));
    await tester.pumpAndSettle();
    expect(world.session.hasHouse, isTrue);
    expect(find.text('Avcılar Evi'), findsOneWidget);
    expect(find.text('Sen: Ayşe'), findsOneWidget);
  });

  testWidgets('join form shows an error for a wrong code', (tester) async {
    final world = await pumpTestApp(
      tester,
      signedInAs: 'mehmet',
      setUp: (world) async {
        // Ayşe made the house on her phone.
        world.houses.currentUserId = () => 'ayse';
        await world.houses.createHouse('Avcılar Evi', 'Ayşe');
        world.houses.currentUserId = () => world.auth.currentUserId;
      },
    );

    await tester.tap(find.text('Davet koduyla katıl'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'WRONG1');
    await tester.enterText(find.byType(TextFormField).at(1), 'Mehmet');
    await tester.tap(find.widgetWithText(FilledButton, 'Davet koduyla katıl'));
    await world.settle(tester);

    expect(find.text('Bu koda sahip bir ev bulunamadı'), findsOneWidget);
    expect(world.session.hasHouse, isFalse);

    // The right code (typed in lowercase) joins the house.
    await tester.enterText(find.byType(TextFormField).at(0), 'k7q2xm');
    await tester.tap(find.widgetWithText(FilledButton, 'Davet koduyla katıl'));
    await world.settle(tester);
    expect(find.text('Sen: Mehmet'), findsOneWidget);
  });

  testWidgets('join form shows errors for empty fields', (tester) async {
    await pumpTestApp(tester);
    await tester.tap(find.text('Davet koduyla katıl'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Davet koduyla katıl'));
    await tester.pumpAndSettle();
    expect(find.text('Bu alan boş bırakılamaz'), findsNWidgets(2));
  });
}
