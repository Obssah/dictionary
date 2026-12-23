import 'dart:math';

import '../../data/content.dart';
import '../../data/search.dart';

enum LessonKind { words, letters, dialogue, test }

class Lesson {
  const Lesson(this.id, this.kind, this.number, this.items, {this.unit, this.sentences = const []});
  final String id;
  final LessonKind kind;
  final int number;
  final List<Item> items, sentences;
  final Unit? unit;
}

/// The dialogue that ends each of the first five units, by its name in the workbook.
const dialogueOf = {'U01': 'At the gate', 'U02': 'Visiting the family house', 'U03': 'Buying fruit', 'U04': 'Over coffee', 'U05': 'Asking the way'};

/// The lessons of a unit: six new words each, then a dialogue if there is one.
List<Lesson> lessonsOf(Content content, Unit unit) {
  const size = 6;
  final count = (unit.words.length / size).ceil();
  final dialogue = content.dialogues[dialogueOf[unit.id]];
  return [
    for (var i = 0; i < count; i++)
      Lesson('${unit.id}-${i + 1}', LessonKind.words, i + 1, unit.words.skip(i * size).take(size).toList(), unit: unit, sentences: [for (var s = i; s < unit.sentences.length; s += count) unit.sentences[s]]),
    if (dialogue != null) Lesson('${unit.id}-dialogue', LessonKind.dialogue, count + 1, dialogue, unit: unit),
  ];
}

/// Script and Sounds: one alphabet row in each lesson.
List<Lesson> letterLessons(Content content) => [for (final (i, row) in content.letterRows.entries.indexed) Lesson('letters-${row.key}', LessonKind.letters, i + 1, row.value)];

/// Ten words from a unit. Eight right at the first try lets a learner skip the unit.
Lesson testOf(Unit unit) => Lesson('${unit.id}-test', LessonKind.test, 0, unit.words, unit: unit);
const testSize = 10;
int testPass(int asked) => (asked * .8).ceil();

Lesson? findLesson(Content content, String id) =>
    [...letterLessons(content), for (final u in content.units) ...[...lessonsOf(content, u), testOf(u)]].where((l) => l.id == id).firstOrNull;

/// The first unfinished lesson. Letters run beside the units, so they are offered on their own.
Lesson? nextLesson(Content content, Set<String> finished) => [for (final u in content.units) ...lessonsOf(content, u)].where((l) => !finished.contains(l.id)).firstOrNull;

/// A unit is open when the one before it is finished.
bool isOpen(Content content, Unit unit, Set<String> finished) {
  final i = content.units.indexOf(unit);
  return i == 0 || finished.contains('${unit.id}-1') || lessonsOf(content, content.units[i - 1]).every((l) => finished.contains(l.id));
}

/* ---------- Steps ---------- */

sealed class LessonStep {
  const LessonStep();

  /// The item that is practised, or null when nothing is asked.
  Item? get item => null;

  /// The same question without having to hear anything.
  LessonStep get quiet => this;
}

/// Shows new items. Nothing to answer.
class MeetStep extends LessonStep {
  const MeetStep(this.items);
  final List<Item> items;
}

/// Pick the meaning of a Harari word, the word for a meaning, or the word that is heard.
class PickStep extends LessonStep {
  const PickStep(this.item, this.choices, {this.toHarari = false, this.listen = false});
  @override
  final Item item;
  final List<Item> choices;
  final bool toHarari, listen;
  @override
  LessonStep get quiet => PickStep(item, choices, toHarari: toHarari);
}

class MatchStep extends LessonStep {
  const MatchStep(this.items);
  final List<Item> items;
}

class BuildStep extends LessonStep {
  const BuildStep(this.item, this.tiles);
  @override
  final Item item;
  final List<String> tiles;
}

class TypeStep extends LessonStep {
  const TypeStep(this.item, {this.listen = false});
  @override
  final Item item;
  final bool listen;
  @override
  LessonStep get quiet => TypeStep(item);
}

class TraceStep extends LessonStep {
  const TraceStep(this.item);
  @override
  final Item item;
}

/// Say a word and compare it with the speaker. Nobody grades it.
class SpeakStep extends LessonStep {
  const SpeakStep(this.word);
  final Item word;
}

/// One line of a conversation. The learner answers the lines of speaker B.
class DialogueStep extends LessonStep {
  const DialogueStep(this.before, this.item, this.choices);
  final List<Item> before;
  @override
  final Item item;
  final List<Item> choices;
}

List<LessonStep> stepsFor(Lesson lesson, Content content, String language, {Random? random}) {
  final r = random ?? Random();
  return switch (lesson.kind) {
    LessonKind.words => _wordSteps(lesson, content, language, r),
    LessonKind.letters => _letterSteps(lesson, content, r),
    LessonKind.dialogue => _dialogueSteps(lesson, r),
    LessonKind.test => [for (final (i, w) in ([...lesson.items]..shuffle(r)).take(testSize).indexed) PickStep(w, choicesFor(w, _poolFor(lesson.unit!, content), language, r), toHarari: i.isOdd)],
  };
}

/// Wrong answers come from the same unit, or from everywhere while the unit is still small.
List<Item> _poolFor(Unit unit, Content content) => unit.words.length >= 8 ? unit.words : content.words;

List<LessonStep> _wordSteps(Lesson lesson, Content content, String language, Random r) {
  final words = lesson.items, pool = _poolFor(lesson.unit!, content);
  PickStep pick(Item w, {bool toHarari = false}) => PickStep(w, choicesFor(w, pool, language, r), toHarari: toHarari, listen: !toHarari && w.sounds.isNotEmpty);
  final half = (words.length / 2).ceil(), first = words.take(half).toList(), second = words.skip(half).toList();
  final sentence = lesson.sentences.where((s) => s.wordByWord.length > 1).firstOrNull;
  return [
    MeetStep(first),
    pick(first[0]),
    if (first.length > 1) pick(first[1]),
    if (first.length > 2) pick(first[2], toHarari: true),
    if (second.isNotEmpty) ...[
      MeetStep(second),
      pick(second[0]),
      if (second.length > 1) pick(second[1], toHarari: true),
    ],
    if (words.length > 2) MatchStep(([...words]..shuffle(r)).take(5).toList()),
    if (words.where(content.canSpeak).firstOrNull case final word?) SpeakStep(word),
    TypeStep(words.last, listen: words.last.sounds.isNotEmpty),
    if (sentence != null) BuildStep(sentence, _tiles(sentence, pool, r)),
  ];
}

List<LessonStep> _letterSteps(Lesson lesson, Content content, Random r) {
  final row = lesson.items, pool = content.letters.where((l) => l.latin.isNotEmpty).toList();
  PickStep pick(Item l, {bool toHarari = false}) => PickStep(l, choicesFor(l, [...row, ...([...pool]..shuffle(r)).take(6)], 'en', r), toHarari: toHarari, listen: !toHarari && l.sounds.isNotEmpty);
  return [
    MeetStep(row),
    TraceStep(row.first),
    for (final (i, l) in ([...row]..shuffle(r)).take(4).indexed) pick(l, toHarari: i.isOdd),
    if (row.length > 2) MatchStep(([...row]..shuffle(r)).take(5).toList()),
    TraceStep(row[r.nextInt(row.length)]),
  ];
}

List<LessonStep> _dialogueSteps(Lesson lesson, Random r) {
  final lines = lesson.items;
  return [
    MeetStep(lines),
    for (final (i, line) in lines.indexed)
      if (line.detail('speaker') == 'B') DialogueStep(lines.sublist(0, i), line, choicesFor(line, [for (final l in lines) if (l.detail('speaker') == 'B') l], 'en', r)),
  ];
}

/// The right answer and up to three wrong ones, shuffled.
/// Wrong ones are of the same kind first, and never another correct answer: no synonym, variant or look-alike.
List<Item> choicesFor(Item right, List<Item> pool, String language, Random r) {
  final forms = {simplify(right.ethiopic), simplify(right.plural), for (final v in right.otherForms) simplify(v)}..remove('');
  bool clashes(Item a, Item b) => simplify(a.ethiopic) == simplify(b.ethiopic) || a.latin == b.latin || (a.kind != 'letter' && (a.meaning(language) == b.meaning(language) || a.meaning('en') == b.meaning('en')));
  final wrong = <Item>[];
  final others = [...pool]..shuffle(r);
  for (final other in [...others.where((o) => o.partOfSpeech == right.partOfSpeech), ...others.where((o) => o.partOfSpeech != right.partOfSpeech)]) {
    if (wrong.length == 3) break;
    if (other.id == right.id || forms.contains(simplify(other.ethiopic)) || clashes(other, right) || wrong.any((w) => clashes(w, other))) continue;
    wrong.add(other);
  }
  return [right, ...wrong]..shuffle(r);
}

List<String> _tiles(Item sentence, List<Item> pool, Random r) {
  final words = sentence.ethiopic.split(' ');
  final extra = ([for (final w in pool) if (!w.ethiopic.contains(' ') && !words.contains(w.ethiopic)) w.ethiopic]..shuffle(r)).take(2);
  return [...words, ...extra]..shuffle(r);
}

/// Typed answers may be in Ethiopic or Latin. "Close" is accepted, and the right spelling is shown.
enum Typed { right, close, wrong }

Typed checkTyped(Item item, String typed) {
  final text = simplify(typed);
  final answers = {for (final a in [item.ethiopic, item.latin, item.arabic, ...item.otherForms]) if (a.isNotEmpty) simplify(a)};
  if (text.isEmpty) return Typed.wrong;
  if (answers.contains(text)) return Typed.right;
  return text.length >= 4 && answers.any((a) => oneSlip(text, a)) ? Typed.close : Typed.wrong;
}
