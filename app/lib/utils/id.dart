import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Creates a new unique id for a database row.
///
/// We use UUID strings instead of SQLite AUTOINCREMENT so the same ids can be
/// used in Firebase later. See docs/architecture.md.
String newId() => _uuid.v4();

/// Our own namespace for [idFrom], so our ids can't clash with other apps'
/// name-based UUIDs. Any fixed UUID works; this one was made with [newId].
const _namespace = '6f1c2a9e-3b4d-4e8f-9a1b-2c3d4e5f6a7b';

/// Always the same id for the same [name] (a version 5 UUID).
///
/// Used when two phones must create the same row without talking to each
/// other, e.g. next month's copy of a monthly bill: both phones get the
/// same id, so the bill is saved once and not twice.
String idFrom(String name) => _uuid.v5(_namespace, name);
