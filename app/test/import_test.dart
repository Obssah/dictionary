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

  for (final pack in ['full', 'early']) {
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
