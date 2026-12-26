import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ogrenci_evim/domain/chore_rotation.dart';
import 'package:ogrenci_evim/domain/models/chore.dart';

import '../test_app.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  testWidgets('only the member on duty can mark a chore done', (tester) async {
    final world = await pumpTestApp(tester, setUp: ayseAndMehmet);
    final houseId = world.session.house!.id;
    final currentId = world.session.currentMember!.id;
    final otherId = world.session.members
        .firstWhere((m) => m.id != currentId)
        .id;
    final start = choreWeekStart(DateTime.now());
    await world.chores.addChore(
      Chore(
        id: 'remote-chore',
        houseId: houseId,
        name: 'Kitchen',
        memberOrder: [otherId, currentId],
        startDate: start,
      ),
    );
    await tester.tap(find.byTooltip('Ev işleri'));
    await tester.pumpAndSettle();
    expect(find.text('Kitchen'), findsOneWidget);
    expect(find.textContaining('Mehmet'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Yapıldı'), findsNothing);
    await world.chores.markDone(
      houseId,
      'remote-chore',
      otherId,
      DateTime.now(),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Bu hafta tamamlandı'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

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
