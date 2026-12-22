import 'dart:convert';

import 'package:drift/drift.dart' show Table, TableInfo, Value;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fsrs/fsrs.dart' as fsrs;

import 'content.dart';
import 'copy.dart';
import 'user_database.dart';

/// Filled in before the app starts. Tests give their own.
final contentProvider = Provider<Content>((_) => throw UnimplementedError());
final userDatabaseProvider = Provider<UserDatabase>((_) => throw UnimplementedError());
final firstStateProvider = Provider<LearnerState>((_) => throw UnimplementedError());
final clockProvider = Provider<DateTime Function()>((_) => DateTime.now);
final learnerProvider = NotifierProvider<Learner, LearnerState>(Learner.new);

enum Reading { always, fades, hidden }

typedef CardKey = (String item, String skill);

String dayKey(DateTime t) => '${t.year}-${'${t.month}'.padLeft(2, '0')}-${'${t.day}'.padLeft(2, '0')}';

@immutable
class LearnerState {
  const LearnerState({this.cards = const {}, this.finished = const {}, this.days = const {}, this.saved = const {}, this.settings = const {}});
  final Map<CardKey, fsrs.Card> cards;
  final Set<String> finished, saved;
  final Map<String, int> days;
  final Map<String, String> settings;

  bool get onboarded => settings['onboarded'] == '1';
  String get language => settings['language'] ?? 'en';
  String get theme => settings['theme'] ?? 'system';
  Reading get reading => Reading.values.asNameMap()[settings['reading']] ?? Reading.always;
  bool get arabic => settings['arabic'] == '1';
  /// Whether lessons may ask to listen, and to speak.
  bool get listens => settings['listening'] != '0';
  bool get speaks => settings['speaking'] != '0';
  int get goalMinutes => int.tryParse(settings['goal'] ?? '') ?? 5;

  /// A word is learned once it has been reviewed or met in a lesson.
  int get wordCount => cards.keys.where((k) => k.$1.startsWith('W')).length;
  List<CardKey> due(DateTime now) => [for (final e in cards.entries) if (!e.value.due.isAfter(now.toUtc())) e.key]..sort((a, b) => cards[a]!.due.compareTo(cards[b]!.due));

  /// 0 for a new word, 1 for one that is remembered for three weeks or more. A forgotten word drops again.
  double strength(String item) {
    final stable = [for (final e in cards.entries) if (e.key.$1 == item) e.value.stability ?? 0];
    return stable.isEmpty ? 0 : (stable.reduce((a, b) => a < b ? a : b) / 21).clamp(0, 1);
  }

  bool knowsLetter(int rune) => finished.contains('letters-${String.fromCharCode(rune & ~7)}');

  /// Days in a row. One missed day in every seven is a free rest day.
  int streak(DateTime today) {
    var count = 0, sinceRest = 7;
    var day = DateTime(today.year, today.month, today.day);
    if (!days.containsKey(dayKey(day))) day = DateTime(day.year, day.month, day.day - 1);
    while (true) {
      if (days.containsKey(dayKey(day))) {
        count++;
        sinceRest++;
      } else if (sinceRest >= 6 && count > 0 && days.containsKey(dayKey(DateTime(day.year, day.month, day.day - 1)))) {
        sinceRest = 0;
      } else {
        return count;
      }
      day = DateTime(day.year, day.month, day.day - 1);
    }
  }

  LearnerState copyWith({Map<CardKey, fsrs.Card>? cards, Set<String>? finished, Map<String, int>? days, Set<String>? saved, Map<String, String>? settings}) =>
      LearnerState(cards: cards ?? this.cards, finished: finished ?? this.finished, days: days ?? this.days, saved: saved ?? this.saved, settings: settings ?? this.settings);

  /// A word that was withdrawn from the content does not [exists], so it is not counted or asked.
  /// The database keeps it, in case it comes back.
  static Future<LearnerState> load(UserDatabase db, {bool Function(String item) exists = _all}) async => LearnerState(
    cards: {for (final r in await db.select(db.cards).get()) if (exists(r.item)) (r.item, r.skill): ?_readCard(r.state)},
    finished: {for (final r in await db.select(db.lessonProgress).get()) r.lesson},
    days: {for (final r in await db.select(db.activity).get()) r.day: r.seconds},
    saved: {for (final r in await db.select(db.savedWords).get()) if (exists(r.item)) r.item},
    settings: {for (final r in await db.select(db.settings).get()) r.key: r.value},
  );
  static bool _all(String item) => true;

  /// Null when it cannot be read: one bad row must not keep the app from opening.
  static fsrs.Card? _readCard(String state) {
    try {
      return fsrs.Card.fromMap(jsonDecode(state) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}

/// Every change goes to the screen and to the database at once, so nothing is lost if the app closes.
class Learner extends Notifier<LearnerState> {
  UserDatabase get _db => ref.read(userDatabaseProvider);
  DateTime get _now => ref.read(clockProvider)();
  static final scheduler = fsrs.Scheduler(maximumInterval: 180);

  @override
  LearnerState build() => ref.read(firstStateProvider);

  Future<void> set(String key, String value) {
    state = state.copyWith(settings: {...state.settings, key: value});
    return _db.into(_db.settings).insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));
  }

  Future<void> toggleSaved(String item) {
    if (state.saved.contains(item)) {
      state = state.copyWith(saved: {...state.saved}..remove(item));
      return (_db.delete(_db.savedWords)..where((t) => t.item.equals(item))).go();
    }
    state = state.copyWith(saved: {...state.saved, item});
    return _db.into(_db.savedWords).insertOnConflictUpdate(SavedWordsCompanion.insert(item: item, at: _now));
  }

  /// What a rating would do, without saving it: the time until the next review.
  Duration nextGap(CardKey key, fsrs.Rating rating) => fsrs.Scheduler(maximumInterval: 180, enableFuzzing: false).reviewCard(_card(key), rating, reviewDateTime: _now.toUtc()).card.due.difference(_now.toUtc());

  fsrs.Card _card(CardKey key) => state.cards[key] ?? fsrs.Card(cardId: int.parse(key.$1.substring(1)), due: _now.toUtc());

  Future<void> rate(CardKey key, fsrs.Rating rating) async {
    final now = _now, card = scheduler.reviewCard(_card(key), rating, reviewDateTime: now.toUtc()).card;
    state = state.copyWith(cards: {...state.cards, key: card});
    await _db.transaction(() async {
      await _db.into(_db.cards).insertOnConflictUpdate(CardsCompanion.insert(item: key.$1, skill: key.$2, state: jsonEncode(card.toMap()), due: card.due));
      await _db.into(_db.reviewLog).insert(ReviewLogCompanion.insert(id: const Value.absent(), item: key.$1, skill: key.$2, rating: rating.value, at: now));
    });
  }

  Future<void> addTime(Duration spent) {
    final day = dayKey(_now), seconds = (state.days[day] ?? 0) + spent.inSeconds.clamp(1, 1800);
    state = state.copyWith(days: {...state.days, day: seconds});
    return _db.into(_db.activity).insertOnConflictUpdate(ActivityCompanion.insert(day: day, seconds: seconds));
  }

  /// Saves a finished lesson. New words enter review with how well they went: true for right at the first try.
  Future<void> finishLesson(String lesson, Map<String, bool> words, Duration spent) async {
    state = state.copyWith(finished: {...state.finished, lesson});
    await _db.into(_db.lessonProgress).insertOnConflictUpdate(LessonProgressCompanion.insert(lesson: lesson, finishedAt: _now));
    for (final MapEntry(key: item, value: good) in words.entries) {
      if (!state.cards.containsKey((item, 'read'))) await rate((item, 'read'), good ? fsrs.Rating.good : fsrs.Rating.again);
    }
    await addTime(spent);
  }

  /// Everything, as text for a file. [ProgressCopy] reads it back.
  Future<String> export() async => jsonEncode({
    'format': 1,
    'exported': _now.toIso8601String(),
    'settings': state.settings,
    'finished': [...state.finished],
    'saved': [for (final r in await _db.select(_db.savedWords).get()) r.item],
    'days': state.days,
    'cards': [for (final r in await _db.select(_db.cards).get()) {'item': r.item, 'skill': r.skill, 'state': LearnerState._readCard(r.state)?.toMap() ?? r.state}],
    'reviews': [for (final r in await _db.select(_db.reviewLog).get()) {'item': r.item, 'skill': r.skill, 'rating': r.rating, 'at': r.at.toIso8601String()}],
  });

  /// Puts [copy] in place of the progress on this phone, all of it or nothing.
  Future<void> bringBack(ProgressCopy copy) async {
    await _db.transaction(() async {
      await _deleteAll();
      await _db.batch((b) => b
        ..insertAll(_db.cards, [for (final MapEntry(key: (item, skill), value: card) in copy.cards.entries) CardsCompanion.insert(item: item, skill: skill, state: jsonEncode(card.toMap()), due: card.due)])
        ..insertAll(_db.reviewLog, [for (final r in copy.reviews) ReviewLogCompanion.insert(id: const Value.absent(), item: r.item, skill: r.skill, rating: r.rating, at: r.at)])
        ..insertAll(_db.lessonProgress, [for (final l in copy.finished) LessonProgressCompanion.insert(lesson: l, finishedAt: copy.made)])
        ..insertAll(_db.activity, [for (final d in copy.days.entries) ActivityCompanion.insert(day: d.key, seconds: d.value)])
        ..insertAll(_db.savedWords, [for (final i in copy.saved) SavedWordsCompanion.insert(item: i, at: copy.made)])
        ..insertAllOnConflictUpdate(_db.settings, [for (final s in copy.settings.entries) SettingsCompanion.insert(key: s.key, value: s.value)]));
    });
    state = await LearnerState.load(_db, exists: ref.read(contentProvider).items.containsKey);
  }

  /// Deletes everything except how the app looks and speaks.
  Future<void> deleteProgress() async {
    state = LearnerState(settings: state.settings);
    await _db.transaction(_deleteAll);
  }

  Future<void> _deleteAll() async {
    for (final table in <TableInfo<Table, Object?>>[_db.cards, _db.reviewLog, _db.lessonProgress, _db.activity, _db.savedWords]) {
      await _db.delete(table).go();
    }
  }
}
