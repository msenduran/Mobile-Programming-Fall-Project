import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenci_evim/data/services/preferences_service.dart';
import 'package:ogrenci_evim/ui/core/app_settings_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('defaults and saved choices survive a new view model', () async {
    final settings = AppSettingsViewModel(PreferencesService());
    await settings.load();
    expect(settings.themeMode, ThemeMode.system);
    expect(settings.locale, const Locale('tr'));

    await settings.setThemeMode(ThemeMode.dark);
    await settings.setLocale(const Locale('en'));
    final reopened = AppSettingsViewModel(PreferencesService());
    await reopened.load();
    expect(reopened.themeMode, ThemeMode.dark);
    expect(reopened.locale, const Locale('en'));
    settings.dispose();
    reopened.dispose();
  });
}
