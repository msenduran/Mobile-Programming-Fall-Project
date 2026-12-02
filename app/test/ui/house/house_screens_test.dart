import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../data/repositories/house/fake_house_repository.dart';
import '../test_app.dart';

void main() {
  testWidgets('starts on the welcome screen when there is no house', (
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
    final session = await pumpTestApp(tester);
    await tester.tap(find.text('Ev oluştur'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Avcılar Evi');
    await tester.enterText(find.byType(TextFormField).at(1), 'Ayşe');
    await tester.tap(find.widgetWithText(FilledButton, 'Ev oluştur'));
    await tester.pumpAndSettle();

    expect(find.text('Ev oluşturuldu'), findsOneWidget);
    expect(find.text('K7Q2XM'), findsOneWidget);

    await tester.tap(find.text('Devam'));
    await tester.pumpAndSettle();
    expect(session.hasHouse, isTrue);
    expect(find.text('Avcılar Evi'), findsOneWidget);
    expect(find.text('Sen: Ayşe'), findsOneWidget);
  });

  testWidgets('join form shows an error for a wrong code', (tester) async {
    final houses = FakeHouseRepository();
    await houses.createHouse('Avcılar Evi', 'Ayşe');
    final session = await pumpTestApp(tester, houses: houses);

    await tester.tap(find.text('Davet koduyla katıl'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'WRONG1');
    await tester.enterText(find.byType(TextFormField).at(1), 'Mehmet');
    await tester.tap(find.widgetWithText(FilledButton, 'Davet koduyla katıl'));
    await tester.pumpAndSettle();

    expect(find.text('Bu koda sahip bir ev bulunamadı'), findsOneWidget);
    expect(session.hasHouse, isFalse);

    // The right code (typed in lowercase) joins the house.
    await tester.enterText(find.byType(TextFormField).at(0), 'k7q2xm');
    await tester.tap(find.widgetWithText(FilledButton, 'Davet koduyla katıl'));
    await tester.pumpAndSettle();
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
