import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ogrenci_evim/app.dart';
import 'package:ogrenci_evim/config/dependencies.dart';

import 'data/services/fake_notification_service.dart';

void main() {
  testWidgets('App starts on the welcome screen on a new phone', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MultiProvider(
        providers: providers(FakeNotificationService()),
        child: const OgrenciEvimApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text("Öğrenci Evim'e hoş geldin"), findsOneWidget);
  });
}
