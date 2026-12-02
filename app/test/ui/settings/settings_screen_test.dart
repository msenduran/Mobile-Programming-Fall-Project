import 'package:flutter_test/flutter_test.dart';

import '../test_app.dart';

void main() {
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

    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    // The dialog's button.
    await tester.tap(find.text('Çıkış yap').last);
    await world.settle(tester);

    expect(world.session.isSignedIn, isFalse);
    expect(find.text('Hesabın yok mu? Kayıt ol'), findsOneWidget);
  });
}
