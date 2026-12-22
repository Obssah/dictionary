import 'dart:convert';

import 'package:fsrs/fsrs.dart' as fsrs;

import 'content.dart' show baseLanguages;
import 'learner.dart';

/// A copy of the progress that the learner kept, read back. See [Learner.export].
/// People can change such a file, so everything in it is checked before anything is replaced.
class ProgressCopy {
  ProgressCopy._(this.made, this.cards, this.reviews, this.finished, this.saved, this.days, this.settings);
  final DateTime made;
  final Map<CardKey, fsrs.Card> cards;
  final List<({String item, String skill, int rating, DateTime at})> reviews;
  final Set<String> finished, saved;
  final Map<String, int> days;
  final Map<String, String> settings;

  int get words => cards.keys.where((k) => k.$1.startsWith('W')).length;

  /// Null when it is not a whole copy, or a newer app made it in a way this one does not know.
  static ProgressCopy? read(String text) {
    try {
      final copy = jsonDecode(text) as Map<String, dynamic>;
      if (copy['format'] != 1) return null;
      final all = <CardKey, fsrs.Card>{};
      for (final card in copy['cards'] as List) {
        // The copy can hold a card that was damaged on the old phone. The others are still good.
        final state = (card as Map)['state'];
        if (state is Map<String, dynamic>) all[(_id(card['item']), _short(card['skill']))] = fsrs.Card.fromMap(state);
      }
      return ProgressCopy._(
        DateTime.parse(copy['exported'] as String),
        all,
        [for (final r in copy['reviews'] as List) (item: _id((r as Map)['item']), skill: _short(r['skill']), rating: r['rating'] as int, at: DateTime.parse(r['at'] as String))],
        {for (final l in copy['finished'] as List) _short(l)},
        {for (final i in copy['saved'] as List) _id(i)},
        {for (final d in (copy['days'] as Map).entries) _match(d.key, _day): (d.value as int).clamp(0, 86400)},
        {for (final s in (copy['settings'] as Map).entries) if (_allowed[s.key]?.contains(s.value) ?? false) s.key as String: s.value as String},
      );
      // A file that was cut short or is something else fails in many ways, and all mean the same.
      // ignore: avoid_catches_without_on_clauses
    } catch (_) {
      return null;
    }
  }

  static final _item = RegExp(r'^[A-Z]\d{1,9}$'), _day = RegExp(r'^\d{4}-\d\d-\d\d$');
  static String _id(Object? value) => _match(value, _item);
  static String _match(Object? value, RegExp form) => form.hasMatch(value! as String) ? value as String : throw const FormatException();
  static String _short(Object? value) => (value! as String).length <= 100 ? value as String : throw const FormatException();

  /// The icon and the reminder belong to a phone, and the new one has its own.
  static final _allowed = {
    'onboarded': {'1'},
    'language': baseLanguages.toSet(),
    'reading': {'always', 'fades', 'hidden'},
    'arabic': {'0', '1'},
    'listening': {'0', '1'},
    'speaking': {'0', '1'},
    'theme': {'system', 'light', 'dark'},
    'goal': {'5', '10', '15'},
  };
}
