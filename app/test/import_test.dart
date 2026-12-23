/// The last step before a release: real content has replaced the stand-ins.
/// Make the packs first: python3 content/tools/rehearse.py /tmp/rehearsal
/// Then: flutter test --dart-define=REHEARSAL=/tmp/rehearsal test/import_test.dart
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:harari_dictionary/core/parts.dart';
import 'package:harari_dictionary/features/learn/engine.dart';
import 'package:harari_dictionary/main.dart' show refuseSample;

import 'kit.dart';
import 'screens_test.dart' show answerAll, learnerOfAWeek, places;

void main() {
  const rehearsal = String.fromEnvironment('REHEARSAL');
  if (rehearsal.isEmpty) {
    test('the final import', () {}, skip: 'needs the packs from content/tools/rehearse.py');
    return;
  }
  setUpAll(loadFonts);

  test('a full workbook arrives whole, and a store build accepts it', () async {
    final content = await loadPack('$rehearsal/full/app/assets/content/content.sqlite');
    expect((content.isSample, content.version), (false, '2027.01.1'));
    refuseSample(isSample: content.isSample, isStoreBuild: true);
    expect(content.words.length, 302);
    expect(content.dialogues.length, 5);
    // A translation that is still a draft is not shown. English stands in for it.
    expect(content.items['W0001']!.meanings.keys, containsAll(['en', 'am', 'om']));
    expect(content.items['W0002']!.meanings.keys, ['en']);
    expect(content.items['W0002']!.meaning('am'), content.items['W0002']!.meaning('en'));
    expect(content.credits, ['Rehearsal Reader', 'Rehearsal Voice']);
    // A letter that Harari does not use is not taught.
    expect(content.letterRows.keys, isNot(contains('ሠ')));
    final sound = SoundButton.pick(content.items['W0001']!)!;
    expect(File('$rehearsal/full/app/assets/content/${sound.file}').lengthSync(), greaterThan(1000));
    expect(SoundButton.pick(content.items['W0003']!), isNull);
  });

  // Every cell that may stay empty is filled in too, and some words are long.
  testWidgets('what the team adds is shown, and counts in the exercises', (tester) async {
    final content = await loadPack('$rehearsal/rich/app/assets/content/content.sqlite');
    final word = content.items['W0002']!;
    final [first, second] = word.otherForms;
    expect(word.variants, ['$first (older people)', '$second (in one family)']);
    expect([checkTyped(word, first), checkTyped(word, second), checkTyped(word, 'older people')], [Typed.right, Typed.right, Typed.wrong]);
    final app = TestApp(tester, content);
    for (final (place, texts) in [
      ('/word/W0002', ['Verb root', 'Plural', 'Other forms', '$first (older people)\n$second (in one family)']),
      ('/letter/A0001', ['example', '${content.items['A0001']!.ethiopic}ሀሁ']),
      ('/note/C0002', ['Harari words', 'Source: Rehearsal Reader', 'good morning']),
      ('/proverbs', ['Literally', 'What it teaches', 'When to say it', 'When someone rehearses']),
    ]) {
      await app.open(place);
      for (final text in texts) {
        expect(find.text(text, findRichText: true), findsWidgets, reason: '$place: $text');
      }
    }
    // Remarks about a form are not something to search for.
    await app.open('/dictionary');
    for (final (typed, found) in [(first, findsWidgets), ('older people', findsNothing)]) {
      await tester.enterText(find.byType(TextField), typed);
      await tester.pumpAndSettle();
      expect(find.byType(ItemRow), found, reason: typed);
    }
    // Tall, because the helper reads only the answers that are on the screen.
    for (final id in ['U01-1', 'U01-test', 'U01-dialogue']) {
      final lesson = findLesson(content, id)!, small = TestApp(tester, content, size: const Size(320, 3000), textScale: 2, seed: learnerOfAWeek(content, const {'arabic': '1'}));
      await small.open('/lesson/$id');
      await answerAll(small, content, lesson.kind == LessonKind.dialogue ? content.dialogues.values.first : content.words);
      expect(tester.takeException(), isNull, reason: id);
    }
  });

  testWidgets('every screen fits with long words and huge text', (tester) async {
    final content = await loadPack('$rehearsal/rich/app/assets/content/content.sqlite');
    for (final place in places(content)) {
      await TestApp(tester, content, size: const Size(320, 568), textScale: 2, seed: learnerOfAWeek(content, const {'language': 'om', 'arabic': '1'})).open(place);
      expect(tester.takeException(), isNull, reason: place);
      expect(await faintTexts(tester), isEmpty, reason: place);
    }
  });

  for (final pack in ['full', 'rich', 'early']) {
    testWidgets('every screen works, and none says sample: $pack', (tester) async {
      final content = await loadPack('$rehearsal/$pack/app/assets/content/content.sqlite');
      for (final place in places(content)) {
        await TestApp(tester, content, seed: learnerOfAWeek(content, const {'language': 'am'})).open(place);
        expect(tester.takeException(), isNull, reason: place);
        expect(find.text('የናሙና ፊደላት እንጂ ሐረሪ አይደሉም'), findsNothing, reason: place);
      }
    });
  }

  testWidgets('an early pack has only what is approved, and its lessons can be finished', (tester) async {
    final content = await loadPack('$rehearsal/early/app/assets/content/content.sqlite');
    expect([for (final u in content.units) u.words.length], [3, 1]);
    expect(content.dialogues, isEmpty, reason: 'one approved line is not a conversation');
    final app = TestApp(tester, content);
    for (final id in ['U01-1', 'U03-1', 'U01-test', 'letters-ሀ']) {
      final lesson = findLesson(content, id)!;
      await app.open('/lesson/$id');
      await answerAll(app, content, lesson.kind == LessonKind.letters ? content.letters : content.words);
      expect(app.tester.takeException(), isNull);
    }
  });
}
