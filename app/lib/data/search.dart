import 'dart:math';

import 'content.dart';

/// Letters that share a sound in common use of the script, by alphabet row.
/// Provisional: Harari reviewers confirm this list with the spelling key.
const _sameSound = {0x1210: 0x1200, 0x1280: 0x1200, 0x1220: 0x1230, 0x12D0: 0x12A0, 0x1340: 0x1338};
const _plain = {
  'ā': 'a', 'ē': 'e', 'ī': 'i', 'ō': 'o', 'ū': 'u', 'ṭ': 't', 'ḥ': 'h', 'ṣ': 's', 'ḍ': 'd', 'ẓ': 'z', 'č': 'c', 'š': 'sh', 'ǝ': 'e', 'ə': 'e', //
  'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ى': 'ي', 'ة': 'ه',
};

/// Makes typed and stored text comparable: no case, marks, apostrophes, punctuation or look-alike letters.
String simplify(String text) {
  final out = StringBuffer();
  for (final rune in text.trim().toLowerCase().runes) {
    final mark = (rune >= 0x300 && rune <= 0x36F) || (rune >= 0x135D && rune <= 0x135F) || (rune >= 0x64B && rune <= 0x652);
    if (mark || const {0x27, 0x2018, 0x2019, 0x2BC, 0x2BE, 0x2BF, 0x294}.contains(rune)) continue;
    if ((rune >= 0x1361 && rune <= 0x1368) || '.,;:!?()"“”-'.contains(String.fromCharCode(rune))) {
      out.write(' ');
      continue;
    }
    final row = _sameSound[rune & ~7];
    final char = String.fromCharCode(rune);
    out.write(row != null ? String.fromCharCode(row + (rune & 7)) : _plain[char] ?? char);
  }
  return out.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

class Hit {
  const Hit(this.id, {this.guess});
  final String id;

  /// Set when nothing matched, and this text is one letter away from what was typed.
  final String? guess;
}

/// Finds words and sentences in any language or script.
class Search {
  Search(this._db);
  final PackDatabase _db;
  final List<(String, String, String)> _texts = [];
  late final List<(String, String)> Function() _rows;
  late final Future<void> _ready = _fill();
  bool _isReady = false;

  /// Says what can be found. Nothing is prepared yet, so that the first screen does not wait for it.
  void of(List<(String, String)> Function() rows) => _rows = rows;

  /// Gets ready for the first search. Searching does this too, and waits for it.
  Future<void> prepare() => _ready;

  Future<void> _fill() async {
    await _db.customStatement("CREATE VIRTUAL TABLE temp.lookup USING fts5(item_id UNINDEXED, plain, tokenize = 'unicode61', prefix = '1 2 3')");
    final rows = _rows();
    // Many rows in one statement: much faster on the web. Not too many, so that the screen can move in between.
    for (var i = 0; i < rows.length; i += 400) {
      final part = [for (final (id, text) in rows.skip(i).take(400)) (id, text, simplify(text))];
      _texts.addAll(part);
      await _db.customStatement('INSERT INTO temp.lookup VALUES ${List.filled(part.length, '(?,?)').join(',')}', [for (final (id, _, plain) in part) ...[id, plain]]);
    }
    _isReady = true;
  }

  Future<List<Hit>> find(String typed, {int limit = 40}) async {
    final exact = simplify(typed);
    if (exact.isEmpty) return const [];
    if (!_isReady) await _ready;
    final query = exact.split(' ').map((w) => '"$w"*').join(' ');
    final rows = await _db.all(
      'SELECT item_id, max(plain = ?1) AS same, min(length(plain)) AS size FROM temp.lookup WHERE lookup MATCH ?2 GROUP BY item_id ORDER BY same DESC, item_id LIKE \'S%\', size, item_id LIMIT ?3',
      [exact, query, limit],
    );
    return [for (final r in rows) Hit(r['item_id'] as String)];
  }

  /// Words one letter away from what was typed. Slower, so the screen asks only after typing stops.
  List<Hit> guesses(String typed, {int limit = 5}) {
    final exact = simplify(typed);
    if (exact.length < 3) return const [];
    final seen = <String>{};
    return [
      for (final (id, text, plain) in _texts)
        if (id.startsWith('W') && (plain.length - exact.length).abs() <= 1 && oneSlip(exact, plain) && seen.add(plain)) Hit(id, guess: text),
    ].take(limit).toList();
  }
}

/// True when one letter is missing, extra, wrong, or swapped with its neighbour.
bool oneSlip(String a, String b) {
  if (a == b) return true;
  final short = min(a.length, b.length);
  var i = 0;
  while (i < short && a[i] == b[i]) {
    i++;
  }
  if (a.length == b.length) {
    if (a.substring(i + 1) == b.substring(i + 1)) return true;
    return i + 1 < a.length && a[i] == b[i + 1] && a[i + 1] == b[i] && a.substring(i + 2) == b.substring(i + 2);
  }
  final (long, less) = a.length > b.length ? (a, b) : (b, a);
  return long.length - less.length == 1 && long.substring(i + 1) == less.substring(i);
}
