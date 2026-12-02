import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenci_evim/data/repositories/bill/bill_repository.dart';
import 'package:ogrenci_evim/data/services/preferences_service.dart';
import 'package:ogrenci_evim/l10n/app_localizations.dart';
import 'package:ogrenci_evim/routing/routes.dart';
import 'package:ogrenci_evim/ui/core/session_view_model.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/repositories/bill/fake_bill_repository.dart';
import '../data/repositories/house/fake_house_repository.dart';

/// Starts the app's real routes with fake repositories, in Turkish.
///
/// Returns the session so tests can set up a house before or after pumping.
/// An empty [FakeBillRepository] is provided; [extraProviders] can replace
/// it with one that has bills.
Future<SessionViewModel> pumpTestApp(
  WidgetTester tester, {
  FakeHouseRepository? houses,
  Future<void> Function(SessionViewModel session)? setUp,
  List<SingleChildWidget> extraProviders = const [],
}) async {
  SharedPreferences.setMockInitialValues({});
  final session = SessionViewModel(
    houses ?? FakeHouseRepository(),
    PreferencesService(),
  );
  await tester.runAsync(() async {
    await session.load();
    await setUp?.call(session);
  });

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SessionViewModel>.value(value: session),
        Provider<BillRepository>.value(value: FakeBillRepository()),
        ...extraProviders,
      ],
      child: MaterialApp(
        locale: const Locale('tr'),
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
  );
  await tester.pumpAndSettle();
  return session;
}
