import 'package:flutter/material.dart';

import '../../data/services/preferences_service.dart';

/// Device-wide appearance preferences, shared by all app routes.
class AppSettingsViewModel extends ChangeNotifier {
  AppSettingsViewModel(this._preferences);

  final PreferencesService _preferences;
  ThemeMode _themeMode = ThemeMode.system;
  Locale _locale = const Locale('tr');

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;

  Future<void> load() async {
    final savedTheme = await _preferences.getThemeMode();
    final savedLocale = await _preferences.getLocale();
    _themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == savedTheme,
      orElse: () => ThemeMode.system,
    );
    _locale = Locale(savedLocale == 'en' ? 'en' : 'tr');
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return;
    if (!await _preferences.setThemeMode(mode.name)) {
      throw StateError('Could not save theme');
    }
    _themeMode = mode;
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    if (locale == _locale) return;
    if (!await _preferences.setLocale(locale.languageCode)) {
      throw StateError('Could not save language');
    }
    _locale = locale;
    notifyListeners();
  }
}
