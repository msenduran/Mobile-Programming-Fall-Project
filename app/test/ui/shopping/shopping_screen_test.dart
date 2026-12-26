import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ogrenci_evim/domain/models/shopping_item.dart';

import '../test_app.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  testWidgets('remote items update live, sort, uncheck and swipe to delete', (
    tester,
  ) async {
    final world = await pumpTestApp(tester, setUp: ayseAndMehmet);
    await tester.tap(find.byTooltip('Alışveriş listesi'));
    await tester.pumpAndSettle();
    final houseId = world.session.house!.id;
    final memberId = world.session.members
        .firstWhere((m) => m.name == 'Mehmet')
        .id;
    await world.shopping.addItem(
      ShoppingItem(
        id: 'remote-milk',
        houseId: houseId,
        name: 'Milk',
        addedBy: memberId,
        createdAt: DateTime.utc(2026, 1, 1),
      ),
    );
    await world.shopping.addItem(
      ShoppingItem(
        id: 'remote-bread',
        houseId: houseId,
        name: 'Bread',
        addedBy: memberId,
        createdAt: DateTime.utc(2026, 1, 2),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Milk')).dy,
      lessThan(tester.getTopLeft(find.text('Bread')).dy),
    );

    await tester.tap(find.widgetWithText(CheckboxListTile, 'Milk'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Milk')).dy,
      greaterThan(tester.getTopLeft(find.text('Bread')).dy),
    );
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Milk'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<CheckboxListTile>(
            find.widgetWithText(CheckboxListTile, 'Milk'),
          )
          .value,
      isFalse,
    );

    await tester.drag(
      find.byKey(const ValueKey('remote-milk')),
      const Offset(-600, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('Milk'), findsNothing);
    expect(find.text('Bread'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await world.shopping.dispose();
  });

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
