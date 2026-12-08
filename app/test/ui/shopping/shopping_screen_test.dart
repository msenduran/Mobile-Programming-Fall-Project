import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../test_app.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  testWidgets('add, buy and clear items from the home screen', (tester) async {
    await pumpTestApp(tester, setUp: ayseAndMehmet);
    await tester.tap(find.byTooltip('Alışveriş listesi'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Milk');
    await tester.tap(find.byTooltip('Ürün ekle'));
    await tester.pumpAndSettle();
    expect(find.text('Milk'), findsOneWidget);
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Milk'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      isTrue,
    );
    await tester.tap(find.byTooltip('Alınanları temizle'));
    await tester.pumpAndSettle();
    expect(find.text('Milk'), findsNothing);
  });
}
