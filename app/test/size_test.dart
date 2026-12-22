import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:harari_dictionary/core/parts.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

/// The plan's target is 5,000 words, answers in 100 ms and a quick start, on a low-cost phone.
/// These limits are loose, because the computer may be busy. They catch a mistake that makes things many times slower.
/// The real times: flutter test test/size_test.dart --dart-define=REPORT=true, then look in build/size.txt.
void main() {
  late Directory folder;
  late File pack;
  final random = Random(1), words = <String>[];
  String letters(int from, int count, int length) => String.fromCharCodes([for (var i = 0; i < length; i++) from + random.nextInt(count)]);

  setUpAll(() {
    folder = Directory.systemTemp.createTempSync('size');
    pack = File('assets/content/content.sqlite').copySync('${folder.path}/content.sqlite');
    final db = sqlite3.open(pack.path), units = [for (final r in db.select('SELECT id FROM unit')) r['id']];
    db.execute('BEGIN');
    // Random letters, not Harari and not any other language.
    for (var i = 1; i <= 5000; i++) {
      final id = 'W${9000 + i}', latin = letters(97, 26, 3 + random.nextInt(7));
      words.add(latin);
      db.execute("INSERT INTO item VALUES (?, 'word', ?, 'noun', NULL, NULL, ?, 'nobody')", [id, units[i % units.length], jsonEncode({})]);
      for (final (language, script, text) in [('har', 'Ethi', letters(0x1200, 0x80, 4)), ('har', 'Latn', latin), ('en', 'Latn', '${letters(97, 26, 5)} ${letters(97, 26, 4)}'), ('am', 'Ethi', letters(0x1200, 0x80, 5)), ('om', 'Latn', letters(97, 26, 8))]) {
        db.execute("INSERT INTO text VALUES (?, ?, ?, 'main', ?)", [id, language, script, text]);
      }
    }
    db.execute('COMMIT');
    db.close();
  });
  tearDownAll(() => folder.deleteSync(recursive: true));

  Future<int> time(Future<void> Function() work) async {
    final watch = Stopwatch()..start();
    await work();
    return watch.elapsedMicroseconds;
  }

  Future<Content> open() => Content.load(NativeDatabase.createInBackground(pack, enableMigrations: false));

  test('5,000 words open and are found quickly', () async {
    late Content content;
    final report = <String>[];
    void check(String what, int micros, int most) {
      report.add('$what: ${micros / 1000} ms, at most $most');
      printOnFailure(report.last);
      expect(micros, lessThan(most * 1000), reason: what);
    }

    check('open', await time(() async => content = await open()), 1000);
    expect(content.words.length, greaterThan(5000));
    check('get ready to search', await time(content.prepareSearch), 1500);
    for (final (name, typed) in [('one letter', ['a', 'e', 'ለ', 's']), ('two letters', ['ab', 'to', 'ሀለ']), ('a word', words.take(40)), ('nothing', ['qqqqqqq', 'zzxzzx'])]) {
      for (final t in typed) {
        check('$name: $t', await time(() => content.search(t)), 100);
      }
    }
    for (final w in words.where((w) => w.length > 4).take(20)) {
      final slip = w.substring(0, 2) + w.substring(3);
      check('a slip: $slip', await time(() async => expect(content.guesses(slip), isNotEmpty)), 100);
    }
    if (const bool.fromEnvironment('REPORT')) File('build/size.txt').writeAsStringSync(report.join('\n'));
  });

  test('someone who searches at once gets the answer, not an empty list', () async {
    final content = await open();
    expect((await content.search(words.first)).map((h) => h.id), contains('W9001'));
  });
}
