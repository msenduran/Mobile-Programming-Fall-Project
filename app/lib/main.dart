import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'config/dependencies.dart';
import 'data/services/notification_service.dart';
import 'data/services/preferences_service.dart';
import 'firebase_options.dart';
import 'ui/core/app_settings_view_model.dart';

Future<void> main() async {
  // Plugins can only be used after this.
  WidgetsFlutterBinding.ensureInitialized();

  // firebase_options.dart was made by `flutterfire configure` and says which
  // Firebase project the app talks to.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final notificationService = NotificationService();
  await notificationService.init();
  // Android 13+ asks the user once; later calls return without a dialog.
  await notificationService.requestPermission();

  // Theme and language are loaded before the first frame, so the app doesn't
  // flash in the default theme and language.
  final settings = AppSettingsViewModel(PreferencesService());
  await settings.load();

  runApp(
    MultiProvider(
      providers: providers(notificationService, settings),
      child: const OgrenciEvimApp(),
    ),
  );
}
