import 'package:drift/drift.dart' show QueryExecutor;
// ignore: experimental_member_use
import 'package:drift/remote.dart' show DriftRemoteException;
import 'package:sqlite3/common.dart' show SqlError, SqliteException;

import 'learner.dart';
import 'user_database.dart';

typedef Start = ({UserDatabase db, LearnerState state, bool damaged});

/// Opens what the learner has done. A damaged file is put aside, never deleted, and the learner starts
/// fresh, because an app that never opens again is worse. Any other problem, such as a full phone, is
/// passed on: then the progress is still good, and must not be replaced.
Future<Start> openLearner(Future<QueryExecutor> Function() open, Future<bool> Function() putAside, {required bool Function(String item) exists}) async {
  var db = UserDatabase(await open());
  try {
    return (db: db, state: await LearnerState.load(db, exists: exists), damaged: false);
  } catch (error) {
    if (!isDamaged(error)) rethrow;
    try {
      await db.close();
    } catch (_) {
      // It could not be opened, so there may be nothing to close.
    }
    if (!await putAside()) rethrow;
    db = UserDatabase(await open());
    return (db: db, state: await LearnerState.load(db, exists: exists), damaged: true);
  }
}

bool isDamaged(Object error) => switch (error) {
  DriftRemoteException(:final remoteCause) => isDamaged(remoteCause),
  SqliteException(:final resultCode) => resultCode == SqlError.SQLITE_CORRUPT || resultCode == SqlError.SQLITE_NOTADB,
  _ => false,
};
