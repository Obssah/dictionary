import 'package:drift/drift.dart';

part 'user_database.g.dart';

/// What the learner has done. It holds item ids, never copies of content.
class Cards extends Table {
  TextColumn get item => text()();
  TextColumn get skill => text()();

  /// The FSRS state as JSON.
  TextColumn get state => text()();
  DateTimeColumn get due => dateTime()();
  @override
  Set<Column> get primaryKey => {item, skill};
}

class ReviewLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get item => text()();
  TextColumn get skill => text()();
  IntColumn get rating => integer()();
  DateTimeColumn get at => dateTime()();
}

class LessonProgress extends Table {
  TextColumn get lesson => text()();
  DateTimeColumn get finishedAt => dateTime()();
  @override
  Set<Column> get primaryKey => {lesson};
}

/// Time spent learning, by day (yyyy-mm-dd).
class Activity extends Table {
  TextColumn get day => text()();
  IntColumn get seconds => integer()();
  @override
  Set<Column> get primaryKey => {day};
}

class SavedWords extends Table {
  TextColumn get item => text()();
  DateTimeColumn get at => dateTime()();
  @override
  Set<Column> get primaryKey => {item};
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [Cards, ReviewLog, LessonProgress, Activity, SavedWords, Settings])
class UserDatabase extends _$UserDatabase {
  UserDatabase(super.executor);
  @override
  int get schemaVersion => 1;
}
