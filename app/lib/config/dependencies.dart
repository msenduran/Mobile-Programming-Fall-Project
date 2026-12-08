import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../data/repositories/auth/auth_repository.dart';
import '../data/repositories/auth/auth_repository_firebase.dart';
import '../data/repositories/bill/bill_repository.dart';
import '../data/repositories/bill/bill_repository_firebase.dart';
import '../data/repositories/bill/bill_repository_sqlite.dart';
import '../data/repositories/chore/chore_repository.dart';
import '../data/repositories/chore/chore_repository_firebase.dart';
import '../data/repositories/chat/chat_repository.dart';
import '../data/repositories/chat/chat_repository_firebase.dart';
import '../data/repositories/house/house_repository.dart';
import '../data/repositories/house/house_repository_firebase.dart';
import '../data/repositories/house/house_repository_sqlite.dart';
import '../data/services/database/app_database.dart';
import '../data/repositories/shopping/shopping_repository.dart';
import '../data/repositories/shopping/shopping_repository_firebase.dart';
import '../data/services/database/local_cache.dart';
import '../data/services/firestore/house_sync_service.dart';
import '../data/services/notification_service.dart';
import '../data/services/preferences_service.dart';
import '../ui/core/app_settings_view_model.dart';
import '../ui/core/session_view_model.dart';

/// Every object the app shares through provider is registered here.
///
/// This is the only place that knows which repository implementation is used.
/// The app uses the `_firebase` repositories; they keep a copy in SQLite
/// through the `_sqlite` ones. See docs/architecture.md.
///
/// [notificationService] and [settings] are created in `main()` because they
/// have to be ready before the app starts.
List<SingleChildWidget> providers(
  NotificationService notificationService,
  AppSettingsViewModel settings,
) => [
  Provider<AppDatabase>(create: (_) => AppDatabase()),
  Provider<NotificationService>.value(value: notificationService),
  Provider<PreferencesService>(create: (_) => PreferencesService()),
  Provider<LocalCache>(
    create: (context) => LocalCache(context.read<AppDatabase>()),
  ),
  Provider<HouseSyncService>(
    create: (context) => HouseSyncService(
      FirebaseFirestore.instance,
      context.read<LocalCache>(),
      context.read<NotificationService>(),
    ),
    dispose: (_, sync) => sync.stop(),
  ),
  Provider<AuthRepository>(
    create: (_) => AuthRepositoryFirebase(FirebaseAuth.instance),
  ),
  Provider<HouseRepository>(
    create: (context) => HouseRepositoryFirebase(
      FirebaseFirestore.instance,
      context.read<AuthRepository>(),
      HouseRepositorySqlite(context.read<AppDatabase>()),
      context.read<LocalCache>(),
      context.read<HouseSyncService>(),
    ),
  ),
  Provider<ChoreRepository>(
    create: (_) => ChoreRepositoryFirebase(FirebaseFirestore.instance),
  ),
  Provider<BillRepository>(
    create: (context) => BillRepositoryFirebase(
      FirebaseFirestore.instance,
      BillRepositorySqlite(
        context.read<AppDatabase>(),
        context.read<NotificationService>(),
      ),
      context.read<HouseSyncService>(),
    ),
  ),
  Provider<ChatRepository>(
    create: (_) => ChatRepositoryFirebase(FirebaseFirestore.instance),
  ),
  Provider<ShoppingRepository>(
    create: (_) => ShoppingRepositoryFirebase(FirebaseFirestore.instance),
  ),
  // Theme and language, used by MaterialApp.
  ChangeNotifierProvider<AppSettingsViewModel>.value(value: settings),
  // App state: who is signed in and their house, used by every screen.
  ChangeNotifierProvider<SessionViewModel>(
    create: (context) => SessionViewModel(
      context.read<AuthRepository>(),
      context.read<HouseRepository>(),
      context.read<PreferencesService>(),
    ),
  ),
];
