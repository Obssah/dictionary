import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs/fsrs.dart' show Rating;
import 'package:harari_dictionary/core/parts.dart';
import 'package:harari_dictionary/features/learn/engine.dart' hide Typed;

import 'kit.dart';
import 'screens_test.dart' show learnerOfAWeek;

/// Someone who taps anything, types nonsense and goes back at any moment. Each run is the same every time.
/// More: flutter test test/random_test.dart --dart-define=TAPS=3000 --dart-define=SEED=10
void main() {
  const taps = int.fromEnvironment('TAPS', defaultValue: 250);
  late Content content;
  setUpAll(() async {
    content = await loadPack();
    await loadFonts();
    // Every other word can be heard, so that lessons mix both kinds.
    for (final (i, word) in content.words.indexed) {
      if (i.isEven) word.sounds.add(Sound('audio/${word.id}_f.opus', 'f', false));
    }
  });

  for (final (seed, size, scale, settings) in [
    (1, const Size(390, 844), 1.0, {'language': 'en'}),
    (2, const Size(320, 568), 2.0, {'language': 'am', 'arabic': '1', 'reading': 'hidden'}),
    (3, const Size(360, 640), 1.3, {'language': 'om', 'theme': 'dark', 'reading': 'fades'}),
    (4, const Size(844, 390), 1.0, {'language': 'en', 'theme': 'dark'}),
  ]) {
    testWidgets('$taps random taps do not break the app: ${size.width.round()} wide, text × $scale, ${settings['language']}', (tester) async {
      final random = Random(seed + const int.fromEnvironment('SEED')), app = TestApp(tester, content, size: size, textScale: scale, seed: seed == 1 ? null : learnerOfAWeek(content, settings), settings: settings);
      await app.open();
      final done = <String>[];
      for (var i = 0; i < taps; i++) {
        final choices = [...find.byWidgetPredicate((w) => w is InkWell && w.onTap != null || w is GestureDetector && w.onTap != null || w is ButtonStyleButton && w.enabled || w is IconButton && w.onPressed != null).hitTestable().evaluate()];
        final fields = find.byType(EditableText).hitTestable(), lists = find.byType(Scrollable).hitTestable();
        final what = random.nextInt(10);
        if (what == 0 && fields.evaluate().isNotEmpty) {
          final text = ['ሀሁሂ', 'water', '%', '"', "o'", '  ', 'ሰላም', 'x' * 60, '(', 'hahuhi', '*', ''][random.nextInt(12)];
          done.add('type $text');
          await tester.enterText(fields.first, text);
        } else if (what == 1) {
          done.add('back');
          await tester.binding.handlePopRoute();
        } else if (what == 2 && lists.evaluate().isNotEmpty) {
          done.add('scroll');
          await tester.drag(lists.first, Offset(0, random.nextInt(900) - 600), warnIfMissed: false);
        } else if (choices.isNotEmpty) {
          final chosen = choices[random.nextInt(choices.length)];
          final words = find.descendant(of: find.byWidget(chosen.widget), matching: find.byType(RichText)).evaluate();
          done.add('tap ${words.isEmpty ? chosen.widget.runtimeType : (words.first.widget as RichText).text.toPlainText()}');
          await tester.tapAt(tester.getCenter(find.byElementPredicate((e) => e == chosen)));
        }
        // Sometimes the next tap comes before the page has settled.
        // Flutter's own clock complains in test builds when an hour is tapped twice very quickly.
        if (find.byType(TimePickerDialog).evaluate().isNotEmpty) await tester.pump(const Duration(milliseconds: 400));
        random.nextInt(4) == 0 ? await tester.pump(const Duration(milliseconds: 60)) : await tester.pumpAndSettle();
        if (random.nextInt(30) == 0) app.now = app.now.add(Duration(hours: random.nextInt(60)));
        final wrong = tester.takeException();
        if (wrong != null) fail('$wrong\nafter: ${done.reversed.take(12).toList().reversed.join(' > ')}');
      }
      await tester.pumpAndSettle();
      // What the learner did is all in the database.
      final kept = await LearnerState.load(app.db), now = app.state;
      expect(kept.finished.difference(now.finished), isEmpty);
      if (seed == 1) expect([kept.cards.length, kept.saved, kept.days], [now.cards.length, now.saved, now.days]);
      await tester.pumpAndSettle(const Duration(seconds: 20));
    });
  }

  test('a year of daily learning keeps its sense, and stays quick', () async {
    var now = day;
    final app = ProviderContainer(overrides: [contentProvider.overrideWithValue(content), userDatabaseProvider.overrideWithValue(memory()), firstStateProvider.overrideWithValue(const LearnerState(settings: {'onboarded': '1'})), clockProvider.overrideWithValue(() => now)]);
    addTearDown(app.dispose);
    LearnerState state() => app.read(learnerProvider);
    final learner = app.read(learnerProvider.notifier), random = Random(5);
    var most = 0, reviews = 0;
    for (var d = 0; d < 365; d++) {
      now = DateTime(day.year, day.month, day.day + d, 18);
      // One missed day in every nine.
      if (d % 9 == 8) continue;
      final next = nextLesson(content, state().finished);
      if (next != null) await learner.finishLesson(next.id, next.kind == LessonKind.words ? {for (final w in next.items) w.id: random.nextInt(5) > 0} : const {}, const Duration(minutes: 4));
      final due = state().due(now);
      most = max(most, due.length);
      for (final key in due) {
        reviews++;
        await learner.rate(key, [Rating.again, Rating.hard, Rating.good, Rating.good, Rating.good, Rating.good, Rating.easy][random.nextInt(7)]);
      }
      // On a day with nothing to do, the app offers extra practice.
      await learner.addTime(Duration(seconds: 10 * max(1, due.length)));
    }
    expect(nextLesson(content, state().finished), isNull, reason: 'the course ends');
    expect(state().wordCount, content.words.length);
    expect(state().streak(now), greaterThan(300));
    expect(state().cards.values.every((c) => c.due.isAfter(now.toUtc()) || c.due.difference(now.toUtc()).inDays > -2), isTrue);
    printOnFailure('$reviews reviews, at most $most on one day');
    expect(most, lessThan(80), reason: 'nobody finishes more than that');
    final watch = Stopwatch()..start();
    final again = await LearnerState.load(app.read(userDatabaseProvider));
    expect(again.cards.length, state().cards.length);
    expect(watch.elapsedMilliseconds, lessThan(1000));
  }, timeout: const Timeout(Duration(minutes: 2)));
}
