import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs/fsrs.dart' show Rating;
import 'package:harari_dictionary/core/parts.dart';
import 'package:harari_dictionary/data/user_database.dart';
import 'package:harari_dictionary/features/culture/culture.dart';
import 'package:harari_dictionary/features/learn/engine.dart';
import 'package:harari_dictionary/main.dart' show refuseSample;

import 'kit.dart';

void main() {
  late Content content;
  setUpAll(() async => content = await loadPack());

  group('content', () {
    test('the pack has everything the app needs', () {
      expect(content.words.length, 302);
      expect(content.units.length, 10);
      expect(content.dialogues.length, 5);
      expect(content.letterRows, isNotEmpty);
      expect({for (final u in content.units) for (final l in lessonsOf(content, u)) if (l.kind == LessonKind.dialogue) l.items.first.detail('dialogue')}, content.dialogues.keys.toSet());
    });

    test('the stand-in letters are known as such, and a store build refuses them', () {
      expect(content.isSample, isTrue);
      expect(() => refuseSample(isSample: true, isStoreBuild: true), throwsStateError);
      refuseSample(isSample: true, isStoreBuild: false);
      refuseSample(isSample: false, isStoreBuild: true);
    });

    test('search finds a word by its meaning and guesses a misspelled one', () async {
      expect((await content.search('water')).map((h) => content.items[h.id]!.meaning('en')), contains('water'));
      expect(await content.search('watre'), isEmpty);
      expect(content.guesses('watre').map((g) => g.guess), contains('water'));
      // Marks that mean something to the search engine are only text here.
      for (final odd in ['"', "'", '*', 'a OR b', 'NEAR(', '-', '()', '%', '   ']) {
        await content.search(odd);
      }
    });

    test('only sourced facts are shown on culture cards', () {
      for (final note in content.kind('note')) {
        final known = note.detail('what_we_know') ?? '';
        expect(noteText(note) != null, known.startsWith('UNESCO: '), reason: known);
      }
    });
  });

  group('lessons', () {
    test('every lesson can be answered, in every language', () {
      for (final language in baseLanguages) {
        final lessons = [...letterLessons(content), for (final u in content.units) ...[...lessonsOf(content, u), testOf(u)]];
        expect({for (final l in lessons) l.id}.length, lessons.length);
        for (final lesson in lessons) {
          for (var seed = 0; seed < 5; seed++) {
            final steps = stepsFor(lesson, content, language, random: Random(seed));
            expect(steps, isNotEmpty, reason: lesson.id);
            for (final step in steps) {
              if (step case PickStep(:final item, :final choices) || DialogueStep(:final item, :final choices)) {
                expect(choices.where((c) => c.id == item.id).length, 1, reason: '${lesson.id} ${item.id}');
                expect(choices.length, greaterThan(1), reason: '${lesson.id} ${item.id}');
                expect({for (final c in choices) c.ethiopic}.length, choices.length, reason: '${lesson.id} ${item.id}');
                if (item.kind != 'letter') expect({for (final c in choices) c.meaning(language)}.length, choices.length, reason: '${lesson.id} ${item.id}');
              }
              if (step case BuildStep(:final item, :final tiles)) {
                final left = [...tiles];
                expect(item.ethiopic.split(' ').every(left.remove), isTrue, reason: item.id);
              }
            }
          }
        }
      }
    });

    test('a unit opens when the one before it is finished', () {
      final [first, second, ...] = content.units;
      expect(isOpen(content, first, {}), isTrue);
      expect(isOpen(content, second, {}), isFalse);
      expect(isOpen(content, second, {for (final l in lessonsOf(content, first)) l.id}), isTrue);
    });

    test('typing accepts any script and one slip in a longer word', () {
      final word = content.words.firstWhere((w) => w.latin.length > 5);
      expect(checkTyped(word, word.ethiopic), Typed.right);
      expect(checkTyped(word, ' ${word.latin.toUpperCase()} '), Typed.right);
      expect(checkTyped(word, word.latin.substring(1)), Typed.close);
      expect(checkTyped(word, ''), Typed.wrong);
      expect(checkTyped(word, 'zzzzzz'), Typed.wrong);
    });

    test('another form of a word is right, and never a wrong answer to choose', () {
      final word = Item('W9999', 'word', 'U01', 'noun', null, null, const {'variants': 'hahu (older people; in one village); ሀሁ'})..ethiopic = 'ለሉሊ'..latin = 'laluli'..meanings['en'] = 'example';
      expect(withoutRemark(' hahu (older people) '), 'hahu');
      expect([for (final typed in ['hahu', 'ሀሁ', 'older people']) checkTyped(word, typed)], [Typed.right, Typed.right, Typed.wrong]);
      final other = Item('W9998', 'word', 'U01', 'noun', null, null, const {})..ethiopic = 'ሀሁ'..latin = 'xyz'..meanings['en'] = 'other';
      expect(choicesFor(word, [word, other], 'en', Random(1)), [word]);
    });
  });

  group('learner', () {
    late UserDatabase db;
    late ProviderContainer container;
    var now = day;
    LearnerState state() => container.read(learnerProvider);
    Learner learner() => container.read(learnerProvider.notifier);
    setUp(() {
      now = day;
      db = UserDatabase(NativeDatabase.memory());
      container = ProviderContainer(overrides: [contentProvider.overrideWithValue(content), userDatabaseProvider.overrideWithValue(db), firstStateProvider.overrideWithValue(const LearnerState()), clockProvider.overrideWithValue(() => now)]);
    });
    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test('everything survives closing the app', () async {
      await learner().set('language', 'om');
      await learner().toggleSaved('W0005');
      await learner().finishLesson('U01-1', {'W0001': true, 'W0002': false}, const Duration(minutes: 4));
      final again = await LearnerState.load(db);
      expect(again.settings, state().settings);
      expect(again.saved, {'W0005'});
      expect(again.finished, {'U01-1'});
      expect(again.days, {'2027-03-10': 240});
      expect(jsonEncode([for (final c in again.cards.values) c.toMap()]), jsonEncode([for (final c in state().cards.values) c.toMap()]));
    });

    test('a missed word comes back before a known one, and gaps grow with the rating', () async {
      await learner().finishLesson('U01-1', {'W0001': true, 'W0002': false}, Duration.zero);
      expect(state().due(now), isEmpty);
      final [first, last] = [state().cards[('W0001', 'read')]!.due, state().cards[('W0002', 'read')]!.due];
      expect(last.isBefore(first), isTrue);
      now = now.add(const Duration(days: 30));
      expect(state().due(now).first, ('W0002', 'read'));
      final gaps = [for (final r in Rating.values) learner().nextGap(('W0001', 'read'), r)];
      for (var i = 1; i < gaps.length; i++) {
        expect(gaps[i], greaterThanOrEqualTo(gaps[i - 1]));
      }
      await learner().rate(('W0001', 'read'), Rating.easy);
      expect(state().due(now), isNot(contains(('W0001', 'read'))));
      expect(state().strength('W0001'), greaterThan(0));
    });

    test('one missed day in seven does not break the streak, two do', () {
      LearnerState days(List<int> ago) => LearnerState(days: {for (final d in ago) dayKey(DateTime(day.year, day.month, day.day - d)): 60});
      expect(days([]).streak(day), 0);
      expect(days([0]).streak(day), 1);
      expect(days([1, 2]).streak(day), 2);
      expect(days([2, 3]).streak(day), 0);
      expect(days([0, 1, 3, 4]).streak(day), 4);
      expect(days([0, 1, 4, 5]).streak(day), 2);
      expect(days([0, 2, 4]).streak(day), 2);
    });

    test('a copy brings everything back on another phone', () async {
      for (final (key, value) in [('language', 'om'), ('goal', '10'), ('icon', 'night'), ('reminder', '19:30')]) {
        await learner().set(key, value);
      }
      await learner().finishLesson('U01-1', {'W0001': true, 'W0002': false}, const Duration(minutes: 3));
      await learner().finishLesson('letters-ሀ', const {}, const Duration(minutes: 2));
      await learner().toggleSaved('W0003');
      final old = state(), text = await learner().export();
      expect(text, isNot(contains('\n')));

      final other = memory();
      final phone = ProviderContainer(overrides: [contentProvider.overrideWithValue(content), userDatabaseProvider.overrideWithValue(other), firstStateProvider.overrideWithValue(const LearnerState()), clockProvider.overrideWithValue(() => day)]);
      addTearDown(phone.dispose);
      addTearDown(other.close);
      final there = phone.read(learnerProvider.notifier);
      await there.set('icon', 'blue');
      await there.finishLesson('U02-1', {'W0031': true}, const Duration(minutes: 1));
      final copy = ProgressCopy.read(text)!;
      expect([copy.words, copy.finished.length, dayKey(copy.made)], [2, 2, dayKey(day)]);
      await there.bringBack(copy);
      // On the screen, and after closing the app.
      for (final now in [phone.read(learnerProvider), await LearnerState.load(other)]) {
        expect(now.cards.map((k, c) => MapEntry(k, jsonEncode(c.toMap()))), old.cards.map((k, c) => MapEntry(k, jsonEncode(c.toMap()))));
        expect([now.finished, now.saved, now.days], [old.finished, old.saved, old.days]);
        // The icon and the reminder belong to the phone.
        expect([now.language, now.goalMinutes, now.settings['icon'], now.settings['reminder']], ['om', 10, 'blue', null]);
      }
      final again = jsonDecode(await there.export()) as Map<String, dynamic>, first = jsonDecode(text) as Map<String, dynamic>;
      for (final part in ['cards', 'reviews', 'finished', 'saved', 'days']) {
        expect(again[part], first[part], reason: part);
      }
    });

    test('a file that is not a whole copy changes nothing', () async {
      await learner().finishLesson('U01-1', {'W0001': true}, const Duration(minutes: 3));
      final text = await learner().export(), good = jsonDecode(text) as Map<String, dynamic>;
      expect(ProgressCopy.read(text), isNotNull);
      for (var end = 0; end < text.length; end += 7) {
        expect(ProgressCopy.read(text.substring(0, end)), isNull, reason: 'cut after $end letters');
      }
      for (final (key, value) in <(String, Object?)>[
        ('format', 2), ('exported', 'yesterday'), ('cards', null), ('cards', [{'item': 'Wx', 'skill': 'read', 'state': <String, Object?>{}}]), //
        ('finished', [5]), ('saved', ["W1'; DROP TABLE cards"]), ('days', {'today': 5}), ('days', {'2027-01-01': 'long'}), ('reviews', [{'item': 'W0001'}]), ('settings', 'none'),
      ]) {
        expect(ProgressCopy.read(jsonEncode({...good, key: value})), isNull, reason: '$key: $value');
      }
      for (final other in ['', '[]', '7', '"text"', 'null', 'PK\u0003\u0004']) {
        expect(ProgressCopy.read(other), isNull);
      }
      // A setting that means nothing is left out. The rest is still good.
      expect(ProgressCopy.read(jsonEncode({...good, 'settings': {'language': 'xx', 'theme': 'dark', 'icon': 'night', 'new': '1'}}))!.settings, {'theme': 'dark'});
    });

    test('export holds everything, and delete leaves only the settings', () async {
      await learner().set('language', 'am');
      await learner().finishLesson('U01-1', {'W0001': true}, Duration.zero);
      final copy = jsonDecode(await learner().export()) as Map<String, dynamic>;
      expect(copy['finished'], ['U01-1']);
      expect(copy['reviews'], hasLength(1));
      await learner().deleteProgress();
      final left = await LearnerState.load(db);
      expect((left.cards, left.finished, left.days, left.saved).toString(), '({}, {}, {}, {})');
      expect(await db.select(db.reviewLog).get(), isEmpty);
      expect(left.language, 'am');
    });
  });

  test('a feature uses core and data, but never another feature', () {
    for (final file in Directory('lib/features').listSync(recursive: true).whereType<File>()) {
      final feature = file.parent.path.split('/').last;
      for (final line in file.readAsLinesSync().where((l) => l.startsWith('import'))) {
        for (final other in ['first_run', 'learn', 'dictionary', 'practice', 'culture', 'me']) {
          if (other != feature) expect(line, isNot(contains('../$other/')), reason: file.path);
        }
      }
    }
  });

  test('the three languages have the same texts', () {
    Set<String> keys(String code) => {for (final k in (jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync()) as Map<String, dynamic>).keys) if (!k.startsWith('@')) k};
    expect(keys('am'), keys('en'));
    expect(keys('om'), keys('en'));
  });
}
