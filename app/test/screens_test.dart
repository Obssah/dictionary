import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs/fsrs.dart' as fsrs;
import 'package:harari_dictionary/core/parts.dart';
import 'package:harari_dictionary/features/learn/engine.dart' hide Typed;

import 'kit.dart';

/// Someone who has learned for a week, with words waiting.
LearnerState learnerOfAWeek(Content content, Map<String, String> settings) {
  final scheduler = fsrs.Scheduler(enableFuzzing: false), start = day.toUtc().subtract(const Duration(days: 7));
  return LearnerState(
    settings: {'onboarded': '1', ...settings},
    finished: {for (final l in lessonsOf(content, content.units.first)) l.id, 'letters-ሀ', 'U02-1'},
    saved: {'W0040', 'S0001'},
    days: {for (var i = 0; i < 7; i++) dayKey(DateTime(day.year, day.month, day.day - i)): 120 + i * 70},
    cards: {for (final (i, w) in content.words.take(36).indexed) (w.id, 'read'): scheduler.reviewCard(fsrs.Card(cardId: i + 1, due: start), i % 4 == 0 ? fsrs.Rating.easy : fsrs.Rating.good, reviewDateTime: start).card},
  );
}

/// Every address in the app.
List<String> places(Content content) => [
  '/welcome', '/learn', '/dictionary', '/practice', '/culture', '/me', '/journey', '/unit/U01', '/unit/U05', '/letters', '/lesson/U01-1', '/lesson/letters-ሀ', '/lesson/U01-dialogue', '/lesson/U05-test', //
  '/topic/U03', '/word/W0001', for (final w in content.words.where((w) => content.verbs.containsKey(w.meaning('en'))).take(1)) '/word/${w.id}', '/sentence/S0001', '/alphabet', for (final l in content.letters.take(1)) '/letter/${l.id}', '/verbs', '/verb/0', '/grammar', '/review', '/review?from=saved', '/words', for (final n in content.kind('note').take(1)) '/note/${n.id}', '/proverbs', '/baskets', '/settings', '/speak/W0001', '/share/W0001', '/share/S0001', '/report/W0001', '/house', '/icon', '/widget', '/privacy', '/credits', '/help', '/word/none', '/nowhere',
];

void main() {
  late Content content;
  setUpAll(() async {
    content = await loadPack();
    await loadFonts();
  });

  // A small phone with huge text, a usual phone, and a tablet.
  for (final (name, size, scale, settings) in [
    ('small phone, 200% text, Afaan Oromo', const Size(320, 568), 2.0, {'language': 'om'}),
    ('small phone, 200% text, Amharic', const Size(320, 568), 2.0, {'language': 'am', 'arabic': '1'}),
    ('small phone, 200% text, English', const Size(320, 568), 2.0, {'language': 'en'}),
    ('usual phone, Amharic, dark, Arabic script on', const Size(390, 844), 1.0, {'language': 'am', 'theme': 'dark', 'arabic': '1'}),
    ('tablet, English, reading hidden', const Size(1024, 768), 1.0, {'language': 'en', 'reading': 'hidden'}),
  ]) {
    testWidgets('every screen fits: $name', (tester) async {
      for (final place in places(content)) {
        final app = TestApp(tester, content, size: size, textScale: scale, seed: learnerOfAWeek(content, settings));
        await app.open(place);
        expect(tester.takeException(), isNull, reason: place);
        // Things further down must fit too.
        final list = find.byType(ListView);
        if (list.evaluate().isNotEmpty) {
          for (var i = 0; i < 6; i++) {
            await tester.drag(list.first, const Offset(0, -500), warnIfMissed: false);
            await tester.pump();
            expect(tester.takeException(), isNull, reason: '$place, scrolled');
          }
        }
      }
    });
  }

  // Found by random_test.dart: the answer panel was taller than the screen.
  for (final language in ['en', 'am', 'om']) {
    testWidgets('the answer to a question fits on a small phone with huge text: $language', (tester) async {
      final app = TestApp(tester, content, size: const Size(320, 568), textScale: 2, seed: learnerOfAWeek(content, {'language': language}));
      var answers = 0;
      for (final lesson in ['U02-2', 'letters-ለ', 'U01-dialogue', 'U05-test']) {
        await app.open('/lesson/$lesson');
        for (var step = 0; step < 12; step++) {
          final options = find.byType(Option), next = find.byType(FilledButton);
          for (var i = 0; i < 6 && options.evaluate().isEmpty; i++) {
            await tester.drag(find.byType(ListView).first, const Offset(0, -200), warnIfMissed: false);
            await tester.pumpAndSettle();
          }
          final asked = options.evaluate().isNotEmpty;
          if (asked) {
            await tester.ensureVisible(options.last);
            await tester.pumpAndSettle();
            await tester.tap(options.last);
            await tester.pumpAndSettle();
          }
          // Matching has no such button, and typing and building need more than this test does.
          if (next.evaluate().isEmpty || !tester.widget<FilledButton>(next.last).enabled) break;
          for (var press = 0; press < (asked ? 2 : 1); press++) {
            await tester.ensureVisible(next.last);
            await tester.pumpAndSettle();
            await tester.tap(next.last);
            await tester.pumpAndSettle();
          }
          if (asked) answers++;
          expect(tester.takeException(), isNull, reason: '$lesson, step $step');
        }
      }
      expect(answers, greaterThan(4));
    });
  }

  for (final theme in ['light', 'dark']) {
    testWidgets('buttons are big enough, named and readable: $theme', (tester) async {
      final handle = tester.ensureSemantics();
      for (final place in places(content)) {
        await TestApp(tester, content, seed: learnerOfAWeek(content, {'theme': theme})).open(place);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline), reason: '$place $theme');
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline), reason: '$place $theme');
        expect(await faintTexts(tester), isEmpty, reason: '$place $theme');
      }
      handle.dispose();
    });
  }

  testWidgets('a new learner goes from the welcome to a finished lesson', (tester) async {
    final app = TestApp(tester, content, settings: const {});
    await app.open();
    await app.tap('Start learning');
    await app.tap('Continue');
    await app.tap('To speak with my family');
    await app.tap('Continue');
    await app.tap('A little');
    await app.tap('10 min');
    await app.tap('Create my plan');
    expect(app.state.settings, containsPair('reason', 'family'));
    expect(app.state.reading, Reading.fades);
    expect(app.state.goalMinutes, 10);

    await app.tap('Start lesson');
    app.now = day.add(const Duration(minutes: 5));
    await answerAll(app, content, content.units.first.words, missFirst: true);
    expect(find.textContaining('Your basket grew by 6 words'), findsOneWidget);
    await app.tap('Continue');
    expect(app.state.finished, {'U01-1'});
    expect(app.state.wordCount, 6);
    expect(app.state.days.values, [300]);
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('letters, a dialogue and the test to skip a unit can all be finished', (tester) async {
    final app = TestApp(tester, content);
    await app.open('/lesson/letters-ሀ');
    await answerAll(app, content, content.letters);
    expect(app.state.finished, contains('letters-ሀ'));
    expect(app.state.cards, isEmpty);

    final second = TestApp(tester, content);
    await second.open('/lesson/U01-dialogue');
    await answerAll(second, content, content.dialogues.values.first);
    expect(second.state.finished, contains('U01-dialogue'));

    final third = TestApp(tester, content);
    await third.open('/lesson/U03-test');
    await answerAll(third, content, content.units[2].words);
    expect(find.text('You can skip this unit'), findsOneWidget);
    expect(isOpen(content, content.units[3], third.state.finished), isTrue);
  });

  testWidgets('leaving a lesson asks first', (tester) async {
    final app = TestApp(tester, content);
    await app.open('/learn');
    await app.tap('Start lesson');
    await app.tap('Continue');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await app.tap('Stay');
    expect(find.text('Leave this lesson?'), findsNothing);
    await app.tap(find.byTooltip('Close'));
    await app.tap('Leave');
    expect(find.text('Start lesson'), findsOneWidget);
    expect(app.state.finished, isEmpty);
  });

  testWidgets('search finds words as you type, and offers a guess after a slip', (tester) async {
    final app = TestApp(tester, content);
    await app.open('/dictionary');
    await tester.enterText(find.byType(TextField), 'water');
    await tester.pumpAndSettle();
    expect(find.text('water'), findsWidgets);
    await tester.enterText(find.byType(TextField), 'watre');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('No match for'), findsOneWidget);
    await app.tap(find.widgetWithText(Pill, 'water'));
    await app.tap(find.byType(ItemRow));
    expect(find.text('Sample letters, not Harari'), findsWidgets);
    await app.tap(find.byTooltip('Save word'));
    expect(app.state.saved, hasLength(1));
    await app.tap(find.byTooltip('Back'));
    expect(find.byType(TextField), findsOneWidget);
  });

  // Found on the old phone in phones.yml: the offer was below the edge of the screen.
  testWidgets('after a slip the right word is offered where a small phone shows it', (tester) async {
    final app = TestApp(tester, content, size: const Size(320, 533));
    await app.open('/dictionary');
    // With the keyboard open, as it is while somebody types.
    tester.view.viewInsets = const FakeViewPadding(bottom: 220 * 2);
    await tester.enterText(find.byType(TextField), 'wter');
    // The answer first, then the pause before the slower look.
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Pill, 'water').hitTestable(), findsOneWidget);
    // What a screen reader outlines is the button, not the whole row, and what is typed stands in the middle.
    final handle = tester.ensureSemantics();
    await tester.pumpAndSettle();
    expect(tester.getSemantics(find.widgetWithText(Pill, 'water')).rect.size, tester.getSize(find.widgetWithText(Pill, 'water')));
    handle.dispose();
    expect(tester.getCenter(find.byType(EditableText)).dy, closeTo(tester.getCenter(find.byIcon(LucideIcons.search).first).dy, 2));
    await tester.tap(find.widgetWithText(Pill, 'water'));
    await tester.pumpAndSettle();
    expect(find.text('wter'), findsNothing);
    expect(find.byType(ItemRow).hitTestable(), findsWidgets);
  });

  testWidgets('a review goes through the words that are due', (tester) async {
    final app = TestApp(tester, content, seed: learnerOfAWeek(content, const {}));
    await app.open('/practice');
    final due = app.state.due(day).length;
    expect(due, greaterThan(3));
    await app.tap('Start review');
    for (var i = 0; i < min(due, 20) + 1; i++) {
      await app.tap('Show the meaning');
      await app.tap(i == 0 ? 'Again' : 'Good');
    }
    expect(find.text('Review finished'), findsOneWidget);
    expect(await app.db.select(app.db.reviewLog).get(), hasLength(min(due, 20) + 1));
  });

  testWidgets('settings change the app at once, and progress is only deleted after a yes', (tester) async {
    final app = TestApp(tester, content, seed: learnerOfAWeek(content, const {}));
    await app.open('/me');
    await app.tap('Settings');
    await app.tap('Explain in');
    await app.tap('Afaan Oromoo');
    expect(find.text('Qindaa\'ina'), findsOneWidget);
    await app.tap('Guddina koo haqi');
    await app.tap('Dhiisi');
    expect(app.state.cards, isNotEmpty);
    await app.tap('Guddina koo haqi');
    await app.tap('Haqi');
    expect(app.state.cards, isEmpty);
    expect(app.state.language, 'om');
  });

  testWidgets('progress goes to another phone as a file', (tester) async {
    final old = TestApp(tester, content, settings: const {'onboarded': '1', 'language': 'am'});
    await old.open('/settings');
    await old.container.read(learnerProvider.notifier).finishLesson('U01-1', {'W0001': true, 'W0002': true}, const Duration(minutes: 2));
    await old.tap('የእድገቴን ቅጂ አስቀምጥ');
    expect(old.phone.asked, contains('share harari-progress-2027-03-10.json'));

    final fresh = TestApp(tester, content, size: const Size(320, 568), textScale: 2);
    await fresh.open('/settings');
    // None picked, then something else, then a no, then a yes.
    await fresh.tap('Open a saved copy');
    expect(find.byType(AlertDialog), findsNothing);
    fresh.phone.file = 'a shopping list';
    await fresh.tap('Open a saved copy');
    expect(find.textContaining('Nothing was changed.'), findsOneWidget);
    fresh.phone.file = old.phone.shared;
    await fresh.tap('Open a saved copy');
    expect(find.textContaining('Words: 2'), findsOneWidget);
    expect(find.textContaining('Mar 10, 2027'), findsOneWidget);
    await fresh.tap('Cancel');
    expect(fresh.state.wordCount, 0);
    await fresh.tap('Open a saved copy');
    await fresh.tap('Use the copy');
    expect([fresh.state.wordCount, fresh.state.finished.length], [2, old.state.finished.length]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the reading hides when the learner wants it, and a tap shows it', (tester) async {
    final word = content.words.first;
    final app = TestApp(tester, content, settings: const {'onboarded': '1', 'reading': 'hidden'});
    await app.open('/word/${word.id}');
    expect(find.text(word.latin), findsNothing);
    await app.tap(word.ethiopic);
    expect(find.text(word.latin), findsOneWidget);
  });
}

/// Answers every step of the open lesson as a learner would, by touching the screen.
Future<void> answerAll(TestApp app, Content content, List<Item> pool, {bool missFirst = false}) async {
  final tester = app.tester;
  var miss = missFirst;
  Future<void> pick(Item Function() right, String Function(Item) face) async {
    final texts = [for (final o in tester.widgetList(find.descendant(of: find.byType(Option), matching: find.byType(Text))).cast<Text>()) o.data!];
    final good = face(right());
    expect(texts, contains(good));
    await app.tap(find.descendant(of: find.byType(Option), matching: find.text(miss ? texts.firstWhere((t) => t != good) : good)));
    await app.tap('Check');
    expect(find.text(miss ? 'Not yet' : 'That’s right'), findsOneWidget);
    await app.tap(miss ? 'Got it' : 'Continue');
    miss = false;
  }

  bool shows(String text) => find.text(text).evaluate().isNotEmpty;
  Item shown(String Function(Item) face) {
    final outside = find.byWidgetPredicate((w) => w is Text).evaluate().where((e) => e.findAncestorWidgetOfExactType<Option>() == null).map((e) => (e.widget as Text).data).toSet();
    return pool.firstWhere((i) => outside.contains(face(i)));
  }

  for (var step = 0; step < 40; step++) {
    if (shows('What does this mean?')) {
      await pick(() => shown((i) => i.ethiopic), (i) => i.meaning('en'));
    } else if (shows('How does this letter sound?')) {
      await pick(() => shown((i) => i.ethiopic), (i) => i.latin);
    } else if (shows('Which one means this?')) {
      await pick(() => shown((i) => i.meaning('en')), (i) => i.ethiopic);
    } else if (shows('Which letter sounds like this?')) {
      await pick(() => shown((i) => i.latin), (i) => i.ethiopic);
    } else if (shows('Your turn to answer')) {
      await pick(() => shown((i) => '“${i.meaning('en')}”'), (i) => i.ethiopic);
    } else if (shows('Match the pairs')) {
      for (final i in pool.where((i) => shows(i.ethiopic) && shows(i.kind == 'letter' ? i.latin : i.meaning('en')))) {
        await app.tap(i.ethiopic);
        await app.tap(i.kind == 'letter' ? i.latin : i.meaning('en'));
      }
      await app.tap('Continue');
    } else if (shows('Write this in Harari')) {
      await tester.enterText(find.byType(TextField), shown((i) => i.meaning('en')).latin);
      await tester.pumpAndSettle();
      await app.tap('Check');
      expect(find.text('That’s right'), findsOneWidget);
      await app.tap('Continue');
    } else if (shows('Build this sentence')) {
      final sentence = content.kind('sentence').firstWhere((s) => shows('“${s.meaning('en')}”'));
      for (final word in sentence.ethiopic.split(' ')) {
        await app.tap(find.text(word).last);
      }
      await app.tap('Check');
      expect(find.text('That’s right'), findsOneWidget);
      await app.tap('Continue');
    } else if (shows('Trace the letter')) {
      await tester.dragFrom(tester.getCenter(find.byKey(const ValueKey('trace'))), const Offset(60, 80));
      await tester.pumpAndSettle();
      await app.tap('Done');
    } else if (shows('Say it, then compare')) {
      await app.tap('I can’t speak now');
    } else if (shows('New words') || shows('A row of letters') || shows('Read the conversation')) {
      await app.tap('Continue');
    } else {
      return;
    }
    expect(tester.takeException(), isNull);
  }
  fail('The lesson does not end.');
}
