import 'dart:convert';

import 'package:drift/drift.dart';

import 'search.dart';

/// Languages that meanings can be shown in.
const baseLanguages = ['en', 'am', 'om'];

class Sound {
  const Sound(this.file, this.voice, this.slow);
  final String file, voice;
  final bool slow;
}

/// "form (who says it)" without the part in brackets.
String withoutRemark(String text) => text.replaceAll(RegExp(r'[(（][^)）]*[)）]?'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

/// One thing to learn: a word, sentence, letter, verb form, dialogue line, grammar example or note.
class Item {
  Item(this.id, this.kind, this.unit, this.partOfSpeech, this.gender, this.tone, this.details);
  final String id, kind;
  final String? unit, partOfSpeech, gender, tone;
  final Map<String, dynamic> details;
  final List<Sound> sounds = [];
  final Map<String, String> meanings = {};
  String ethiopic = '', latin = '', arabic = '', plural = '';

  String? detail(String key) => details[key] as String?;

  /// The meaning in [language], or in English while the translation is not approved.
  String meaning(String language) => meanings[language] ?? meanings['en'] ?? '';

  /// Other forms people use, such as "form (who says it); form".
  List<String> get variants => [for (final v in (detail('variants') ?? '').split(';')) if (v.trim().isNotEmpty) v.trim()];

  /// The same forms alone, to compare with what somebody types.
  List<String> get otherForms => [for (final v in variants) if (withoutRemark(v) case final form when form.isNotEmpty) form];

  /// Harari words of a sentence with their meanings, when a reviewer has added them.
  List<(String, String)> get wordByWord {
    final words = ethiopic.split(' '), parts = (detail('word_by_word') ?? '').split('|');
    return words.length == parts.length && parts.first.trim().isNotEmpty ? [for (var i = 0; i < words.length; i++) (words[i], parts[i].trim())] : const [];
  }
}

class Unit {
  const Unit(this.id, this.title, this.words, this.sentences);
  final String id, title;
  final List<Item> words, sentences;
}

/// Everything in the content pack. It is read once when the app opens, and never changed.
class Content {
  Content._(this.version, this.isSample, this.credits, this.items, this.units, this._db);
  final String version;

  /// The people who made the content and want to be named.
  final List<String> credits;

  /// True when the Harari is stand-in letters. The app says so on every screen that shows them.
  final bool isSample;
  final Map<String, Item> items;
  final List<Unit> units;
  final PackDatabase _db;

  late final Map<String, List<Item>> _kinds = () {
    final kinds = <String, List<Item>>{};
    for (final item in items.values) {
      (kinds[item.kind] ??= []).add(item);
    }
    return kinds;
  }();
  List<Item> kind(String kind) => _kinds[kind] ?? const [];

  late final List<Item> words = kind('word');
  late final List<Item> letters = kind('letter');
  late final Map<String, List<Item>> letterRows = _group(letters, 'family');
  late final Map<String, List<Item>> dialogues = _group(kind('dialogue'), 'dialogue');
  late final Map<String, List<Item>> verbs = _group(kind('verb_form'), 'verb');

  static Map<String, List<Item>> _group(List<Item> from, String key) {
    final groups = <String, List<Item>>{};
    for (final item in from) {
      (groups[item.detail(key) ?? ''] ??= []).add(item);
    }
    return groups;
  }

  /// The word for a stand-alone Harari form, for example a word tapped in a sentence.
  late final Map<String, Item> _byForm = {for (final w in words.reversed) for (final f in [w.ethiopic, w.plural]) if (f.isNotEmpty) simplify(f): w};
  Item? wordFor(String form) => _byForm[simplify(form)];

  /// Sentences that contain a word.
  List<Item> examplesOf(Item word) {
    final form = simplify(word.ethiopic);
    return form.isEmpty ? const [] : [for (final s in kind('sentence')) if (s.ethiopic.split(' ').any((w) => simplify(w) == form)) s];
  }

  /// The same word all day, and a different one tomorrow.
  Item? wordOf(DateTime day) => words.isEmpty ? null : words[DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/ 86400000 * 7 % words.length];

  /// Speaking needs a voice to compare with. Stand-in content has none, and offers it only for trying the app.
  bool canSpeak(Item item) => isSample || item.sounds.isNotEmpty;

  /// The word with this English meaning.
  Item? wordMeaning(String english) => words.where((w) => w.meaning('en') == english).firstOrNull;

  Future<List<Hit>> search(String typed) => _db.search.find(typed);
  Future<void> prepareSearch() => _db.search.prepare();
  List<Hit> guesses(String typed) => _db.search.guesses(typed);

  static Future<Content> load(QueryExecutor executor) async {
    final db = PackDatabase(executor);
    final meta = {for (final r in await db.all('SELECT key, value FROM meta')) r['key'] as String: r['value'] as String};
    final items = <String, Item>{
      for (final r in await db.all('SELECT * FROM item ORDER BY id'))
        r['id'] as String: Item(r['id'] as String, r['kind'] as String, r['unit_id'] as String?, r['part_of_speech'] as String?, r['gender'] as String?, r['tone'] as String?, jsonDecode(r['details'] as String) as Map<String, dynamic>),
    };
    // All texts in one piece: with thousands of words, one row at a time takes twice as long.
    final texts = await db.all('SELECT json_group_array(json_array(item_id, language, script, role, value)) AS all_texts FROM text');
    for (final row in jsonDecode(texts.single['all_texts'] as String) as List) {
      final [id, language, script, role, value as String] = row as List;
      final item = items[id]!;
      switch ((language, script, role)) {
        case ('har', 'Ethi', 'main'):
          item.ethiopic = value;
        case ('har', 'Ethi', 'plural'):
          item.plural = value;
        case ('har', 'Latn', _):
          item.latin = value;
        case ('har', 'Arab', _):
          item.arabic = value;
        case (final String language, _, _):
          item.meanings[language] = value;
      }
    }
    for (final item in items.values.where((i) => i.kind == 'letter')) {
      item.ethiopic = item.detail('letter') ?? '';
      item.latin = item.detail('sound') ?? '';
    }
    for (final r in await db.all('SELECT * FROM audio ORDER BY file')) {
      items[r['item_id']]!.sounds.add(Sound(r['file'] as String, r['voice'] as String, r['slow'] == 1));
    }
    List<Item> of(String unit, String kind) => [for (final i in items.values) if (i.unit == unit && i.kind == kind) i];
    final units = [
      for (final r in await db.all('SELECT id, title_en FROM unit ORDER BY position')) Unit(r['id'] as String, r['title_en'] as String, of(r['id'] as String, 'word'), of(r['id'] as String, 'sentence')),
    ]..removeWhere((u) => u.words.isEmpty); // A unit appears when its first words are approved.
    db.search.of(() => [
      for (final item in items.values.where((i) => i.kind == 'word' || i.kind == 'sentence'))
        for (final text in {item.ethiopic, item.latin, item.arabic, item.plural, ...item.otherForms, ...item.meanings.values})
          if (text.isNotEmpty) (item.id, text),
    ]);
    return Content._(meta['version']!, meta['sample'] == '1', [for (final name in (meta['credits'] ?? '').split('\n')) if (name.isNotEmpty) name], items, units, db);
  }
}

/// Runs plain queries on a Drift connection.
class PackDatabase extends GeneratedDatabase {
  PackDatabase(super.executor);
  late final Search search = Search(this);

  @override
  Iterable<TableInfo<Table, dynamic>> get allTables => const [];
  @override
  int get schemaVersion => 1;
  @override
  MigrationStrategy get migration => MigrationStrategy(onCreate: (_) async {}, onUpgrade: (_, _, _) async {});

  Future<List<Map<String, Object?>>> all(String sql, [List<Object?> values = const []]) async =>
      [for (final row in await customSelect(sql, variables: [for (final v in values) Variable(v)]).get()) row.data];
}
