# Architecture

This document explains how the Öğrenci Evim code is organized and why. Read it before adding a
new screen, table or package.

The structure is a simplified version of Flutter's official
[app architecture guide](https://docs.flutter.dev/app-architecture) and its sample app
[Compass](https://github.com/flutter/samples/tree/main/compass_app). The course follows
flutter.dev, so everything here can be traced back to the course material.

## Tech stack and where it comes from

| Area | Choice | Course week | Notes |
|---|---|---|---|
| UI | Flutter, Material widgets | 1–3 | |
| Navigation | `Navigator`, named routes | 4 | No `go_router`; the course teaches `Navigator`. |
| Localization | `flutter_localizations` + `intl` | 4 | Turkish and English. |
| State management | `provider` + `ChangeNotifier` | 5 | The "Simple app state management" approach on flutter.dev. |
| Local database | `sqflite` | 5 | `floor` (ORM) was also suggested in class but hasn't been updated in 2 years. We may try it later in a separate branch. |
| IDs | `uuid` | – | Row ids that stay unique when we move to Firebase. |
| Tests | `flutter_test`, `sqflite_common_ffi` | – | `sqflite_common_ffi` runs the real SQLite tables on the computer in database tests. |
| Settings | `shared_preferences` | 5 | Current user, language and other small values. |
| Data conversion | hand-written `fromMap` / `toMap` | 5 | No code generation, so every line can be explained. |
| Reminders | `flutter_local_notifications` + `timezone` | – | The most used local notification package; it can schedule a notification for a date even when the app is closed. `timezone` gives the 10:00 Istanbul time. We use 22.x because 23.0 had just come out. Inexact scheduling, so no "alarms & reminders" permission is needed. |
| Charts | `fl_chart` | – | Bar chart on the monthly spending screen. The most used chart package for Flutter; charts are plain widgets, no web view. |
| Remote backend | Firebase (Auth, Firestore) | 7 | Sign in, sync between phones, chat, shopping list and chores. |

**Not used on purpose:** `go_router`, `freezed`, `json_serializable`, BLoC, Riverpod. They are good
tools, but they are outside the course and make the code harder to explain in the presentation.

## Layers

```
Screen (widget)
   │  watches / calls
   ▼
ViewModel (ChangeNotifier)
   │  calls
   ▼
Repository (abstract class)
   │  implemented by
   ▼
Repository implementation (_firebase, which keeps a copy through _sqlite)
   │  uses
   ▼
Service (sqflite database, Firestore sync, notifications, shared_preferences)
```

Each layer only talks to the one directly below it:

- **Screens** draw the UI and forward user actions to their ViewModel. They never touch the
  database or a repository.
- **ViewModels** hold the screen's state, call repositories and call `notifyListeners()` when
  something changes. They don't import `sqflite` or Firebase.
- **Repositories** are the single source of truth for one kind of data (houses, bills, ...).
  The abstract class says *what* can be done; the implementation decides *how*.
- **Services** wrap one external thing (the SQLite file, the notification plugin, ...) and know
  nothing about screens.
- **Models** (`domain/models/`) are plain Dart classes used by every layer.

## Folder structure

```
app/
├── lib/
│   ├── main.dart                 # runApp and provider setup
│   ├── app.dart                  # MaterialApp, theme, routes
│   ├── config/
│   │   └── dependencies.dart     # which repository implementations are used
│   ├── domain/
│   │   ├── debt_calculator.dart  # calculateDebts: who owes whom (pure function, no database)
│   │   ├── spending_calculator.dart  # calculateMonthlySpending: total per month and category
│   │   └── models/               # house.dart, member.dart, bill.dart, bill_share.dart, debt.dart, message.dart
│   ├── data/
│   │   ├── repositories/
│   │   │   ├── house/            # house_repository.dart, house_repository_sqlite.dart
│   │   │   ├── bill/             # bill_repository.dart, bill_repository_sqlite.dart
│   │   │   └── chat/             # chat_repository.dart, chat_repository_firebase.dart
│   │   └── services/
│   │       ├── database/
│   │       │   └── app_database.dart   # opens SQLite, creates tables, migrations
│   │       ├── notification_service.dart
│   │       └── preferences_service.dart
│   ├── ui/
│   │   ├── core/                 # theme, shared widgets
│   │   ├── home/                 # first screen, tabs for bills / balances / chat
│   │   ├── house/                # create / join a house
│   │   │   ├── view_models/
│   │   │   └── widgets/
│   │   ├── bills/                # bill list, bill form
│   │   ├── balances/             # who owes whom
│   │   ├── chat/
│   │   └── settings/             # house, theme, language, leave house
│   ├── routing/
│   │   └── routes.dart           # route names and the route table
│   ├── l10n/                     # app_tr.arb, app_en.arb
│   └── utils/                    # money/date formatting, id generation (id.dart)
└── test/                         # mirrors lib/
```

UI code is grouped **by feature** (`ui/bills/`, `ui/chat/`, ...), so each feature has its own
folder and an owner who can explain it. Data code is grouped **by layer** (`repositories/`,
`services/`) because several features share it.

## Repository pattern (and the move to Firebase)

Every repository is an abstract class with one implementation per storage:

```dart
// data/repositories/bill/bill_repository.dart
abstract class BillRepository {
  Future<List<Bill>> getBills(String houseId);
  Future<void> addBill(Bill bill);
  Future<void> markPaid(String billId, String memberId);
}

// data/repositories/bill/bill_repository_sqlite.dart
class BillRepositorySqlite implements BillRepository {
  BillRepositorySqlite(this._db);
  final AppDatabase _db;
  // ... SQL queries here
}
```

`config/dependencies.dart` decides which implementation the app uses:

```dart
Provider<BillRepository>(create: (_) => BillRepositorySqlite(database)),
```

That was phase 1. In phase 2 we added `BillRepositoryFirebase` next to it and changed the registration
there. It writes to SQLite and Firestore, and `HouseSyncService` saves changes from other phones into
SQLite.

## Database design rules

These rules are there so the move to Firebase in phase 2 is an addition, not a rewrite.

- **IDs are UUID strings**, generated in the app, not SQLite `AUTOINCREMENT` integers. The same
  id can then be used in Firestore.
- **Every row that belongs to a house has a `house_id`** and, where relevant, a `member_id` /
  `created_by`.
- **Money is stored as an integer in kuruş** (`amount_kurus`, e.g. 1250.50 TL → `125050`). No
  floating-point rounding errors when splitting bills.
- **Dates are stored as UTC milliseconds since epoch** (`INTEGER`) and formatted only in the UI.
- **Schema changes bump the database version** in `app_database.dart` and add a migration step in
  `onUpgrade`. Never edit an existing `CREATE TABLE` in a way that breaks installed apps.

Tables (database version 4, defined in `app_database.dart`):

| Table | Main columns | Model |
|---|---|---|
| `houses` | `id`, `name`, `invite_code` (unique), `created_at` | `House` |
| `members` | `id`, `house_id`, `name`, `created_at`, `user_id`, `left_at` (null = still lives there) | `Member` |
| `bills` | `id`, `house_id`, `title`, `category`, `amount_kurus`, `due_date`, `paid_by` (null = not paid yet), `created_by`, `created_at`, `repeat_day` (null = not a monthly bill) | `Bill` |
| `bill_shares` | `bill_id` + `member_id` (primary key), `amount_kurus`, `paid_at` (null = still owes) | `BillShare` |

The shopping list (`houses/{houseId}/shoppingItems`) and chores (`houses/{houseId}/chores`) are only in
Firestore. Chat messages are not in SQLite either. They are at
`houses/{houseId}/messages/{id}` with the fields `id`, `house_id`, `member_id`, `text`, `sent_at`
(model `Message`). Firestore keeps its own copy on the phone, so the last messages are shown
offline too.

How a bill is paid: one member pays the whole bill and becomes `paid_by`. Every other member then
owes their share to that member until their `bill_shares.paid_at` is set. The payer's own share
counts as paid. Shares are made with `splitBill` in `utils/money.dart`: by default it calls
`splitEvenly`, which gives leftover kuruş to the first members so the shares always add up to the
bill. On the add bill form the members can also type their own amounts ("custom amounts", e.g. the
bigger room pays more rent); `splitBill` then rejects them unless they are all positive and add up
to the bill. Debts are calculated from the shares, so they work the same for both.

Monthly bills (rent, internet): a bill with a `repeat_day` comes back every month on that day
(the last day of the month in shorter months). When the Bills tab loads, `createMonthlyCopies`
adds next month's copy of every monthly bill whose due day has passed, split like the original and
unpaid; which copies to make is decided in `domain/monthly_repeat.dart`. Only the newest bill of a
series repeats: the old one gets `repeat_day = NULL` when its copy is made, so "stop repeating" only
changes one bill and a deleted copy is not made again. The copy's id is made from the old bill's id
and the month (`idFrom`, a version 5 UUID), so two phones that make it at the same time make the
same bill. The Firestore rules don't let an update change `created_at`, so a phone that comes
online late can't write its copy over one a housemate already paid.

Leaving a house (Settings): a member can only leave when nothing about money is open between
them and the house: no debts either way, no unpaid bill with their share still open, and no monthly
bill they are in (`domain/leave_check.dart`). The member is not deleted, because old bills still
show their name: `left_at` is set, and `SessionViewModel.members` only lists members who still live
there. In Firestore the user is also taken out of the house's `member_uids`, so they can no longer
read it, and the copy on the phone is deleted. Joining again with the invite code brings back the
same member.

The Firestore rules (`app/firestore.rules`) let a user change `member_uids` only for themselves
(join or leave) and a member's `left_at` only on their own member. They are tested against the
local Firestore emulator in `app/firestore_test/` (`npm install` once, then `npm test` there;
needs Java and the Firebase CLI). The tests use the project id `demo-ogrenci-evim`, so they can
never reach the real project.

Deleting a house deletes its members, bills and shares (`ON DELETE CASCADE`). Balances ("who owes
whom") are calculated from `bills` and `bill_shares`; they are not stored.

Models are plain classes with `toMap()` / `fromMap()` that use the column names above. Enums such
as `BillCategory` are stored by name (`'electricity'`), not by index, so reordering them is safe.

## State management rules

- One ViewModel per screen (or per closely related group of screens).
- ViewModels extend `ChangeNotifier` and are provided with `ChangeNotifierProvider`.
- Short-lived UI state (a text field, an open dropdown) stays in a `StatefulWidget`. This is the
  "ephemeral vs app state" split from the course.
- Use `context.watch` in `build` to redraw, and `context.read` in callbacks to call methods.

## Localization

All user-facing text goes in `lib/l10n/app_tr.arb` and `app_en.arb`. Don't hard-code strings in
widgets. Turkish is the default language.
