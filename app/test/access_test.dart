import 'dart:io';
import 'dart:math';
import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harari_dictionary/core/parts.dart';
import 'package:harari_dictionary/features/learn/engine.dart';
import 'package:harari_dictionary/features/learn/lesson_screen.dart' show Tile;

import 'kit.dart';

/// The promises in docs/04-ux-ui.md#accessibility that the picture of a screen does not show.
void main() {
  late Content content;
  setUpAll(() async {
    content = await loadPack();
    await loadFonts();
    // Stand-in content has no recordings. This gives every word one, so that lessons ask to listen.
    for (final word in content.words) {
      word.sounds.add(Sound('audio/${word.id}_f.opus', 'f', false));
    }
  });

  testWidgets('a screen reader hears every text in its own language', (tester) async {
    final handle = tester.ensureSemantics(), ethiopic = RegExp('[\u1200-\u139F]'), unmarked = <String>{};
    int check(String place) {
      var found = 0;
      void look(SemanticsNode node) {
        final said = node.getSemanticsData().attributedLabel;
        for (final letter in ethiopic.allMatches(said.string)) {
          found++;
          final marked = said.attributes.whereType<LocaleStringAttribute>().any((a) => {'har', 'am'}.contains(a.locale.languageCode) && a.range.start <= letter.start && a.range.end >= letter.end);
          if (!marked) unmarked.add('$place: ${said.string}');
        }
        node.visitChildren((child) {
          look(child);
          return true;
        });
      }

      look(tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
      return found;
    }

    for (final place in ['/learn', '/word/W0001', '/sentence/S0001', '/alphabet', '/letters', '/lesson/letters-ሀ', '/lesson/U01-1', '/lesson/U01-dialogue', '/verb/0', '/grammar', '/words', '/topic/U03', '/review?from=known', '/widget', '/speak/W0001', '/dictionary', '/settings', '/letter/L0001', '/unit/U01', '/journey', '/share/W0001', '/report/W0001', '/welcome', '/proverbs', '/verbs', '/me']) {
      await TestApp(tester, content, seed: LearnerState(settings: const {'onboarded': '1'}, saved: {for (final w in content.words.take(5)) w.id})).open(place);
      final found = check(place);
      if (place == '/alphabet' || place == '/word/W0001') expect(found, greaterThan(0), reason: place);
    }
    final first = TestApp(tester, content, settings: const {});
    await first.open('/welcome');
    await first.tap('Start learning');
    check('/welcome, languages');
    expect(unmarked, isEmpty, reason: 'read as if it were English');
    handle.dispose();
  });

  group('without hearing', () {
    List<LessonStep> steps() => stepsFor(lessonsOf(content, content.units.first).first, content, 'en', random: Random(1));
    test('lessons ask to listen when there are recordings, and each such question has a quiet form', () {
      final listening = [for (final s in steps()) if (s case PickStep(listen: true) || TypeStep(listen: true)) s];
      expect(listening, isNotEmpty);
      for (final step in listening) {
        expect(step.quiet.item, step.item);
        expect(switch (step.quiet) { PickStep(:final listen) || TypeStep(:final listen) => listen, _ => true }, isFalse);
      }
    });

    testWidgets('one tap shows the word, and the lesson does not ask to listen again', (tester) async {
      final app = TestApp(tester, content);
      await app.open('/lesson/U01-1');
      await app.tap('Continue');
      expect(find.text('What do you hear?'), findsOneWidget);
      await app.tap('I can’t listen now');
      expect(find.text('What does this mean?'), findsOneWidget);
      expect(find.text('I can’t listen now'), findsNothing);
      expect(app.state.listens, isTrue);
    });

    testWidgets('listening and speaking can be turned off for good', (tester) async {
      final app = TestApp(tester, content);
      await app.open('/settings');
      await app.tap('Listening exercises');
      await app.tap('Speaking exercises');
      expect([app.state.listens, app.state.speaks], [false, false]);
      final again = TestApp(tester, content, seed: app.state);
      await again.open('/lesson/U01-1');
      final asked = steps().where((s) => s is! SpeakStep).length;
      expect(find.text('1 of $asked'), findsOneWidget);
      await again.tap('Continue');
      expect(find.text('What does this mean?'), findsOneWidget);
    });
  });

  Future<TestApp> until(WidgetTester tester, String title, {bool reader = false}) async {
    final app = TestApp(tester, content, seed: const LearnerState(settings: {'onboarded': '1', 'listening': '0'}));
    await app.open('/lesson/letters-ሀ');
    if (reader) {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(accessibleNavigation: true, disableAnimations: true);
      await tester.pumpAndSettle();
    }
    await app.tap('Continue');
    expect(find.text(title), findsOneWidget);
    return app;
  }

  testWidgets('someone who uses a screen reader can go on without drawing', (tester) async {
    await until(tester, 'Trace the letter');
    FilledButton done() => tester.widget(find.widgetWithText(FilledButton, 'Done'));
    expect(done().onPressed, isNull);
    final app = await until(tester, 'Trace the letter', reader: true);
    expect(done().onPressed, isNotNull);
    await app.tap('Done');
    expect(find.text('Trace the letter'), findsNothing);
  });


  /// The names of everything that [field] stands in.
  List<String> around(SemanticsNode field) {
    final names = <String>[];
    var node = field.parent;
    while (node != null) {
      names.add(node.label);
      node = node.parent;
    }
    return names;
  }

  testWidgets('a screen reader hears what each thing is, and every number with its meaning', (tester) async {
    final handle = tester.ensureSemantics();
    List<SemanticsData> heard() {
      final all = <SemanticsData>[];
      void listen(SemanticsNode node) {
        final said = node.getSemanticsData();
        if (said.label.isNotEmpty || said.hint.isNotEmpty || said.tooltip.isNotEmpty || said.hasAction(SemanticsAction.tap)) all.add(said);
        if (node.mergeAllDescendantsIntoThisNode) return;
        node.visitChildren((child) {
          listen(child);
          return true;
        });
      }

      listen(tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
      return all;
    }

    final done = {for (final l in lessonsOf(content, content.units.first).take(2)) l.id};
    Future<List<SemanticsData>> open(String place) async {
      // Tall, so that all of a page is there.
      await TestApp(tester, content, size: const Size(390, 3000), seed: LearnerState(settings: const {'onboarded': '1'}, finished: done, saved: {content.words.first.id}, days: {dayKey(day): 240})).open(place);
      return heard();
    }

    for (final place in ['/learn', '/journey', '/unit/U01', '/letters', '/dictionary', '/topic/U01', '/word/W0001', '/sentence/S0001', '/alphabet', '/letter/${content.letters.first.id}', '/verbs', '/verb/0', '/grammar', '/words', '/speak/W0001', '/share/W0001', '/culture', '/house', '/me', '/baskets', '/settings', '/icon', '/widget', '/privacy', '/credits', '/report/W0001', '/help', '/lesson/U01-3']) {
      for (final said in await open(place)) {
        final what = '$place: ${said.label}${said.tooltip}', f = said.flagsCollection;
        expect('${said.label}${said.hint}${said.tooltip}', isNotEmpty, reason: '$place: something without a name');
        expect(RegExp(r'^\d+%?$').hasMatch(said.label), isFalse, reason: '$what: a number alone');
        // What folds out has a hint that says so.
        if (said.hasAction(SemanticsAction.tap)) expect(f.isButton || f.isTextField || f.isLink || f.isToggled != Tristate.none || said.hint.isNotEmpty, isTrue, reason: '$what: can be tapped, but is not called a button');
      }
    }

    String all(List<SemanticsData> page) => page.map((d) => d.label.replaceAll('\n', ' ')).join('; ');
    expect(all(await open('/me')), allOf(contains('4 min this month'), contains(': 4 min;')));
    // In Afaan Oromo too, which Flutter does not know.
    await TestApp(tester, content, seed: LearnerState(settings: const {'onboarded': '1', 'language': 'om'}, days: {dayKey(day): 240})).open('/me');
    expect(all(heard()), allOf(contains('Roobii, 10/3: '), isNot(contains('Mar'))));
    final unit = (await open('/unit/U01')).where((d) => d.label.contains('Lesson ') && !d.label.startsWith('Continue')).toList();
    expect([for (final row in unit) row.label.contains('Complete')], [true, true, false, false, false, false]);
    handle.dispose();
  });

  test('every text field in the app has a name', () {
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      final text = file.readAsStringSync();
      expect(RegExp(r'\bTextField\(').allMatches(text).length, RegExp(r'\bFieldName\((?!this)').allMatches(text).length, reason: file.path);
    }
  });

  for (final version in [34, 24]) {
    testWidgets('a screen reader says what each text field is for, on Android $version', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (place, name) in [('/dictionary', 'Search in any language'), ('/report/W0001', 'What should it be? You may leave this empty.')]) {
        final app = TestApp(tester, content);
        app.phone.version = version;
        await app.open(place);
        for (final typed in ['', 'ab']) {
          await tester.enterText(find.byType(TextField), typed);
          await tester.pumpAndSettle();
          final field = tester.getSemantics(find.byType(EditableText));
          expect(field.flagsCollection.isTextField, isTrue);
          // An old Android drops what the field says of itself, so there the name must be around it.
          final names = version < 28 ? around(field) : ['${field.label}${field.hint}'];
          expect(names.where((n) => n == name).length, 1, reason: '$place, typed: "$typed", said: $names');
        }
      }
      handle.dispose();
    });
  }

  testWidgets('matching says in words whether a pair was right', (tester) async {
    final handle = tester.ensureSemantics(), app = TestApp(tester, content);
    await app.open('/lesson/U01-1');
    // Skips to the pairs by answering from the content.
    for (var i = 0; i < 40 && find.text('Match the pairs').evaluate().isEmpty; i++) {
      if (find.text('I can’t listen now').evaluate().isNotEmpty) await app.tap('I can’t listen now');
      if (find.byType(Option).evaluate().isNotEmpty) await app.tap(find.byType(Option));
      if (find.text('Check').evaluate().isNotEmpty) await app.tap('Check');
      await app.tap(find.text('Got it').evaluate().isNotEmpty ? 'Got it' : 'Continue');
    }
    final tiles = tester.widgetList<Tile>(find.byType(Tile)).toList(), left = tiles.firstWhere((t) => t.harari), word = content.words.firstWhere((w) => w.ethiopic == left.text);
    await tester.tap(find.byWidget(left));
    await tester.pump();
    await tester.tap(find.widgetWithText(Tile, tiles.firstWhere((t) => !t.harari && t.text != word.meaning('en')).text));
    await tester.pump();
    expect(find.text('Not yet'), findsOneWidget);
    expect(tester.getSemantics(find.text('Not yet')), matchesSemantics(label: 'Not yet', isLiveRegion: true));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await tester.tap(find.widgetWithText(Tile, left.text));
    await tester.pump();
    await tester.tap(find.widgetWithText(Tile, word.meaning('en')));
    await tester.pump();
    expect(find.text('That’s right'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('with less motion, a page is there at once', (tester) async {
    for (final less in [true, false]) {
      final app = TestApp(tester, content);
      await app.open('/dictionary');
      tester.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(disableAnimations: less);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Alphabet').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      await tester.pump();
      expect(tester.hasRunningAnimations && find.byType(BackButton).evaluate().isEmpty, !less, reason: 'less motion: $less');
      await tester.pumpAndSettle();
    }
  });
}
