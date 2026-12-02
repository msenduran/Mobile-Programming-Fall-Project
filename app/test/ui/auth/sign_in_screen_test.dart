import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_app.dart';

void main() {
  Finder field(int index) => find.byType(TextFormField).at(index);

  testWidgets('shows the sign in screen when nobody is signed in', (
    tester,
  ) async {
    await pumpTestApp(tester, signedInAs: null);
    expect(find.widgetWithText(FilledButton, 'Giriş yap'), findsOneWidget);
    expect(find.text('Hesabın yok mu? Kayıt ol'), findsOneWidget);
  });

  testWidgets('empty fields show errors', (tester) async {
    await pumpTestApp(tester, signedInAs: null);
    await tester.tap(find.widgetWithText(FilledButton, 'Giriş yap'));
    await tester.pumpAndSettle();
    expect(find.text('Bu alan boş bırakılamaz'), findsNWidgets(2));
  });

  testWidgets('a wrong password shows an error', (tester) async {
    final world = await pumpTestApp(tester, signedInAs: null);
    world.auth.accounts['ayse@test.com'] = 'secret1';

    await tester.enterText(field(0), 'ayse@test.com');
    await tester.enterText(field(1), 'wrong');
    await tester.tap(find.widgetWithText(FilledButton, 'Giriş yap'));
    await world.settle(tester);
    expect(find.text('E-posta veya şifre yanlış'), findsOneWidget);
    expect(world.session.isSignedIn, isFalse);
  });

  testWidgets('signing up opens the welcome screen', (tester) async {
    final world = await pumpTestApp(tester, signedInAs: null);
    await tester.tap(find.text('Hesabın yok mu? Kayıt ol'));
    await tester.pumpAndSettle();
    expect(find.text('Hesap oluştur'), findsOneWidget);

    await tester.enterText(field(0), 'ayse@test.com');
    await tester.enterText(field(1), '123');
    await tester.tap(find.widgetWithText(FilledButton, 'Kayıt ol'));
    await world.settle(tester);
    expect(find.text('Şifre en az 6 karakter olmalı'), findsOneWidget);

    await tester.enterText(field(1), 'secret1');
    await tester.tap(find.widgetWithText(FilledButton, 'Kayıt ol'));
    await world.settle(tester);
    expect(find.text("Öğrenci Evim'e hoş geldin"), findsOneWidget);
  });
}
