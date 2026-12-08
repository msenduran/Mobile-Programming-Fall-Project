import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenci_evim/data/repositories/chore/chore_repository.dart';
import 'package:ogrenci_evim/data/repositories/bill/bill_repository.dart';
import 'package:ogrenci_evim/data/repositories/chat/chat_repository.dart';
import 'package:ogrenci_evim/data/services/preferences_service.dart';
import 'package:ogrenci_evim/l10n/app_localizations.dart';
import 'package:ogrenci_evim/routing/routes.dart';
import 'package:ogrenci_evim/ui/core/session_view_model.dart';
import 'package:ogrenci_evim/ui/core/app_settings_view_model.dart';
import 'package:ogrenci_evim/ui/core/theme.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ogrenci_evim/data/repositories/shopping/shopping_repository.dart';

import '../data/repositories/shopping/fake_shopping_repository.dart';
import '../data/repositories/auth/fake_auth_repository.dart';
import '../data/repositories/bill/fake_bill_repository.dart';
import '../data/repositories/chat/fake_chat_repository.dart';
import '../data/repositories/chore/fake_chore_repository.dart';
import '../data/repositories/house/fake_house_repository.dart';

/// The fakes behind a test app, so tests can change data and check it.
class TestWorld {
  TestWorld({
    String? signedInAs,
    FakeBillRepository? bills,
    FakeChatRepository? chat,
  }) : auth = FakeAuthRepository(signedInAs: signedInAs),
       bills = bills ?? FakeBillRepository(),
       chat = chat ?? FakeChatRepository() {
    houses.currentUserId = () => auth.currentUserId;
  }

  final FakeAuthRepository auth;
  final houses = FakeHouseRepository();
  final chores = FakeChoreRepository();
  final FakeBillRepository bills;
  final FakeChatRepository chat;
  final shopping = FakeShoppingRepository();
  late final SessionViewModel session;

  /// Waits until the session has finished loading after a sign in / out.
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() async {
      for (var i = 0; i < 50 && (session.isLoading || i < 2); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    });
    await tester.pumpAndSettle();
  }
}

/// Starts the app's real routes with fake repositories, in Turkish.
///
/// By default `ayse` is signed in. [setUp] runs before the first frame,
/// e.g. to create a house. [bills] and [chat] give bills and messages made
/// before the app starts.
Future<TestWorld> pumpTestApp(
  WidgetTester tester, {
  String? signedInAs = 'ayse',
  Future<void> Function(TestWorld world)? setUp,
  FakeBillRepository? bills,
  FakeChatRepository? chat,
}) async {
  SharedPreferences.setMockInitialValues({});
  final world = TestWorld(signedInAs: signedInAs, bills: bills, chat: chat);
  world.session = SessionViewModel(
    world.auth,
    world.houses,
    PreferencesService(),
  );
  await world.settle(tester);
  if (setUp != null) await tester.runAsync(() => setUp(world));

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppSettingsViewModel>(
          create: (_) => AppSettingsViewModel(PreferencesService()),
        ),
        ChangeNotifierProvider<SessionViewModel>.value(value: world.session),
        Provider<ChoreRepository>.value(value: world.chores),
        Provider<BillRepository>.value(value: world.bills),
        Provider<ChatRepository>.value(value: world.chat),
        Provider<ShoppingRepository>.value(value: world.shopping),
      ],
      child: Consumer<AppSettingsViewModel>(
        builder: (context, settings, _) => MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: settings.themeMode,
          locale: settings.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routes: Routes.table,
        ),
      ),
    ),
  );
  await world.settle(tester);
  return world;
}

/// [setUp] for [pumpTestApp]: Ayşe (m1, signed in) created "Avcılar Evi"
/// and Mehmet (m2) joined it from his phone.
Future<void> ayseAndMehmet(TestWorld world) async {
  final house = await world.session.createHouse('Avcılar Evi', 'Ayşe');
  world.houses.addMember(house.id, 'Mehmet', 'mehmet');
}
