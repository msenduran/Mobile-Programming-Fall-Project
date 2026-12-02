import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_app.dart';

void main() {
  testWidgets('switching the member changes the name on the home screen', (
    tester,
  ) async {
    await pumpTestApp(
      tester,
      setUp: (session) async {
        await session.createHouse('Avcılar Evi', 'Ayşe');
        await session.addMember('Mehmet');
      },
    );
    expect(find.text('Sen: Ayşe'), findsOneWidget);

    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();
    expect(find.text('K7Q2XM'), findsOneWidget);

    await tester.tap(find.text('Mehmet'));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    expect(find.text('Sen: Mehmet'), findsOneWidget);
  });

  testWidgets('adding a housemate lists them', (tester) async {
    await pumpTestApp(
      tester,
      setUp: (session) => session.createHouse('Avcılar Evi', 'Ayşe'),
    );
    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ev arkadaşı ekle'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Samet');
    await tester.tap(find.widgetWithText(FilledButton, 'Ekle'));
    await tester.pumpAndSettle();

    expect(find.text('Samet'), findsOneWidget);
  });

  testWidgets('leaving the house goes back to the welcome screen', (
    tester,
  ) async {
    await pumpTestApp(
      tester,
      setUp: (session) => session.createHouse('Avcılar Evi', 'Ayşe'),
    );
    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Bu telefonda evden çık'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Bu telefonda evden çık'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Çık'));
    await tester.pumpAndSettle();

    expect(find.text("Öğrenci Evim'e hoş geldin"), findsOneWidget);
  });
}
