import 'dart:math';

import 'package:sqlite3/common.dart';

/// Letters that share a sound in common use of the script, grouped by row.
/// Reviewers must confirm these for Harari before the app uses them.
const _sameSound = {0x1210: 0x1200, 0x1280: 0x1200, 0x1220: 0x1230, 0x12D0: 0x12A0, 0x1340: 0x1338};
const _plain = {'ā': 'a', 'ē': 'e', 'ī': 'i', 'ō': 'o', 'ū': 'u', 'ṭ': 't', 'ḥ': 'h', 'ṣ': 's', 'ḍ': 'd', 'ẓ': 'z', 'č': 'c', 'š': 'sh', 'ǝ': 'e', 'ə': 'e'};

/// Makes typed text and stored text comparable: no case, marks, apostrophes or look-alike letters.
String simplify(String text) {
  final out = StringBuffer();
  for (final rune in text.trim().toLowerCase().runes) {
    final mark = (rune >= 0x300 && rune <= 0x36F) || (rune >= 0x135D && rune <= 0x135F);
    if (mark || const {0x27, 0x2019, 0x2BC, 0x2BE, 0x2BF, 0x294}.contains(rune)) continue;
    final row = _sameSound[rune & ~7];
    if (row != null) {
      out.writeCharCode(row + (rune & 7));
    } else {
      final char = String.fromCharCode(rune);
      out.write(_plain[char] ?? char);
    }
  }
  return out.toString();
}

class Hit {
  Hit(this.id, this.text, {this.guess = false});
  final String id, text;
  final bool guess;
}

class Search {
  Search(this.db) {
    db.execute("CREATE VIRTUAL TABLE lookup USING fts5(item_id UNINDEXED, original UNINDEXED, plain, tokenize = 'unicode61', prefix = '1 2 3')");
  }
  final CommonDatabase db;

  void addAll(Iterable<(String, String)> rows) {
    final insert = db.prepare('INSERT INTO lookup VALUES (?, ?, ?)');
    db.execute('BEGIN');
    for (final (id, text) in rows) {
      insert.execute([id, text, simplify(text)]);
    }
    db.execute('COMMIT');
    insert.close();
  }

  List<Hit> find(String typed, {int limit = 20}) {
    final words = simplify(typed).split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return const [];
    final query = words.map((w) => '"${w.replaceAll('"', '""')}"*').join(' ');
    final exact = words.join(' ');
    final rows = db.select('SELECT item_id, original FROM lookup WHERE plain MATCH ? ORDER BY plain = ? DESC, length(plain), item_id LIMIT ?', [query, exact, limit]);
    if (rows.isNotEmpty) return [for (final r in rows) Hit(r['item_id'] as String, r['original'] as String)];
    if (exact.length < 3) return const [];
    final close = db.select('SELECT item_id, original, plain FROM lookup WHERE length(plain) BETWEEN ? AND ?', [exact.length - 1, exact.length + 1]);
    return [
      for (final r in close)
        if (_oneSlip(exact, r['plain'] as String)) Hit(r['item_id'] as String, r['original'] as String, guess: true),
    ].take(limit).toList();
  }

  /// True when one letter is missing, extra, wrong, or swapped with its neighbour.
  static bool _oneSlip(String a, String b) {
    final short = min(a.length, b.length);
    var i = 0;
    while (i < short && a[i] == b[i]) {
      i++;
    }
    if (a.length == b.length) {
      if (i == a.length || a.substring(i + 1) == b.substring(i + 1)) return true;
      return i + 1 < a.length && a[i] == b[i + 1] && a[i + 1] == b[i] && a.substring(i + 2) == b.substring(i + 2);
    }
    final (long, less) = a.length > b.length ? (a, b) : (b, a);
    return long.length - less.length == 1 && long.substring(i + 1) == less.substring(i);
  }
}

/// Invented entries for timing. Random syllables, not words in any language.
List<(String, String)> madeUpEntries(int count) {
  final random = Random(7);
  String ethiopic() => String.fromCharCodes([for (var i = 0; i < 2 + random.nextInt(4); i++) 0x1200 + 8 * random.nextInt(40) + random.nextInt(7)]);
  String latin() => [for (var i = 0; i < 2 + random.nextInt(4); i++) 'bdfghklmnrstwyz'[random.nextInt(15)] + 'aeiou'[random.nextInt(5)]].join();
  return [
    for (var i = 1; i <= count; i++)
      for (final text in [ethiopic(), latin(), latin(), ethiopic(), latin()]) ('W${'$i'.padLeft(4, '0')}', text),
  ];
}

String timeSearch(CommonDatabase db) {
  final fill = Stopwatch()..start();
  final entries = madeUpEntries(5000);
  final search = Search(db)..addAll(entries);
  fill.stop();
  final random = Random(3);
  final times = <int>[], slips = <int>[];
  for (var i = 0; i < 300; i++) {
    final word = entries[random.nextInt(entries.length)].$2;
    final watch = Stopwatch()..start();
    if (search.find(word.substring(0, 1 + random.nextInt(word.length))).isEmpty) throw StateError('nothing for $word');
    times.add(watch.elapsedMicroseconds);
    watch.reset();
    search.find('${word}qq');
    slips.add(watch.elapsedMicroseconds);
  }
  String p95(List<int> t) => ((t..sort())[(t.length * .95).floor()] / 1000).toStringAsFixed(1);
  return '5,000 entries, 25,000 texts. Filled in ${fill.elapsedMilliseconds} ms. Slowest 5%: match ${p95(times)} ms, no match ${p95(slips)} ms.';
}
