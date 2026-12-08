import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../test_app.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  testWidgets('create a chore and complete the current week', (tester) async {
    await pumpTestApp(tester, setUp: ayseAndMehmet);
    await tester.tap(find.byTooltip('Ev işleri'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Görev ekle'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Bathroom');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Görev ekle'));
    await tester.pumpAndSettle();
    expect(find.text('Bathroom'), findsOneWidget);
    expect(find.textContaining('Bu hafta:'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Yapıldı'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Bu hafta tamamlandı'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Yapıldı'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
