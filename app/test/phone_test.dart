/// The parts that reach outside the app: sharing, reports, the microphone, reminders, the widget and the icon.
library;

import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:harari_dictionary/core/ahead.dart';
import 'package:harari_dictionary/core/parts.dart';
import 'package:harari_dictionary/features/culture/scene.dart';

import 'kit.dart';
import 'screens_test.dart' show learnerOfAWeek;

void main() {
  late Content content;
  setUpAll(() async {
    content = await loadPack();
    await loadFonts();
  });
  final english = lookupTexts(const Locale('en'));

  testWidgets('a report names the entry and the content, and nothing about the learner', (tester) async {
    final app = TestApp(tester, content, seed: learnerOfAWeek(content, const {'language': 'am', 'reason': 'family'}));
    await app.open('/word/W0001');
    await app.tap('ችግር አሳውቅ');
    await app.tap('የሪፖርት ገጹን ክፈት');
    expect(app.phone.asked, isEmpty, reason: 'nothing is chosen yet');
    await app.tap('ትርጉሙ');
    await tester.enterText(find.byType(TextField), 'peace & "calm"\nሰላም');
    await tester.pumpAndSettle();
    await app.tap('የሪፖርት ገጹን ክፈት');
    final link = Uri.parse(app.phone.asked.single.substring(5));
    expect((link.host, link.path), ('github.com', '/Obssah/dictionary/issues/new'));
    expect(link.queryParameters.keys, ['title', 'body']);
    final word = content.items['W0001']!, body = link.queryParameters['body']!;
    expect(link.queryParameters['title'], 'Entry W0001: meaning');
    expect(body, 'Entry: W0001 (${word.meaning('en')})\nHarari shown: ${word.ethiopic}\nContent version: ${content.version}\nWhat is wrong: meaning\nIt should be: peace & "calm"\nሰላም');

    app.phone.allows = false;
    await app.tap('የሪፖርት ገጹን ክፈት');
    expect(find.text('ገጹ አልተከፈተም። በሌላ መንገድ ላክ።'), findsOneWidget);
    await app.tap('በሌላ መንገድ ላክ');
    expect(app.phone.asked.last, 'share $body');
  });

  testWidgets('a card is shared as a sharp picture, in the chosen colour, whatever the text size', (tester) async {
    for (final scale in [1.0, 2.0]) {
      final app = TestApp(tester, content, textScale: scale);
      await app.open('/word/W0001');
      await app.tap(find.byTooltip('Share this word'));
      await app.tap(find.bySemanticsLabel('Blue gate'));
      final clock = Stopwatch()..start();
      await tester.runAsync(() async {
        await tester.tap(find.text('Share picture'));
        while (app.phone.picture == null && clock.elapsedMilliseconds < 5000) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
      });
      final image = (await tester.runAsync(() async => (await (await ui.instantiateImageCodec(app.phone.picture!)).getNextFrame()).image))!;
      expect(image.width, 1080);
      expect(image.height, greaterThan(1000));
      final corner = (await tester.runAsync(image.toByteData))!.getUint32(0);
      expect(corner.toRadixString(16), '3f4da8ff');
      expect(app.phone.asked, ['share harari-W0001']);
    }
  });

  testWidgets('saving a card says what happened', (tester) async {
    final app = TestApp(tester, content);
    await app.open('/share/W0001');
    for (final (allows, text) in [(true, 'Saved to your photos.'), (false, 'Could not save. Allow access to photos.')]) {
      app.phone.allows = allows;
      await tester.runAsync(() async {
        await tester.tap(find.text('Save to phone'));
        await Future<void>.delayed(const Duration(milliseconds: 500));
      });
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    }
  });

  testWidgets('a learner records, hears it, records again, and nothing stays', (tester) async {
    final app = TestApp(tester, content);
    await app.open('/word/W0001');
    await app.tap('Say it, then compare');
    FilledButton right() => tester.widget(find.widgetWithText(FilledButton, 'Sounds right'));
    expect(right().onPressed, isNull);
    expect(app.voice.asked, isEmpty);
    await app.tap(find.byTooltip('Record me'));
    await app.tap(find.byTooltip('Stop recording'));
    await app.tap(find.byTooltip('Play my recording'));
    await app.tap(find.byTooltip('Record again'));
    // A recording ends by itself.
    await tester.pump(const Duration(seconds: 16));
    await tester.pumpAndSettle();
    expect(app.voice.asked, ['start', 'stop', 'play', 'start', 'stop']);
    await app.tap('Sounds right');
    expect(find.text('Examples'), findsOneWidget);
    expect(app.voice.asked.last, 'gone');
  });

  testWidgets('without a microphone the lesson goes on', (tester) async {
    final app = TestApp(tester, content);
    app.voice.allows = false;
    await app.open('/speak/W0001');
    await app.tap(find.byTooltip('Record me'));
    expect(find.textContaining('The app may not use the microphone'), findsOneWidget);
    expect(app.voice.asked, isEmpty);
    await app.tap('I can’t speak now');
    expect(find.text('Examples'), findsOneWidget);
  });

  testWidgets('leaving while recording stops it', (tester) async {
    final app = TestApp(tester, content);
    await app.open('/word/W0001');
    await app.tap('Say it, then compare');
    await app.tap(find.byTooltip('Record me'));
    await app.tap(find.byTooltip('Back'));
    await tester.pump(const Duration(seconds: 20));
    expect(app.voice.asked, ['start', 'gone']);
  });

  testWidgets('everything in the house can be found', (tester) async {
    final app = TestApp(tester, content);
    await app.open('/culture');
    await app.tap(find.descendant(of: find.ancestor(of: find.text('Explore a Harari house'), matching: find.byType(ClipRRect)), matching: find.byType(InkWell)));
    expect(houseThings.every((t) => content.wordMeaning(t.$1) != null), isTrue, reason: 'each thing has a word');
    for (final (i, (english, _)) in houseThings.indexed) {
      await app.tap(find.bySemanticsLabel(english));
      expect(find.textContaining('Found ${i + 1} of ${houseThings.length}'), findsOneWidget);
    }
    await app.tap('See word');
    expect(find.text(content.wordMeaning(houseThings.last.$1)!.latin), findsWidgets);
  });

  testWidgets('the icon changes, and stays the old one when the phone refuses', (tester) async {
    final app = TestApp(tester, content);
    await app.open('/settings');
    await app.tap('App icon');
    app.phone.allows = false;
    await app.tap('Night gate');
    await app.tap('Use this icon');
    expect(find.text('The icon did not change. Try again.'), findsOneWidget);
    expect(app.state.settings['icon'], isNull);
    app.phone.allows = true;
    await tester.pumpAndSettle(const Duration(seconds: 5));
    await app.tap('Use this icon');
    expect(app.phone.asked, ['icon night', 'icon night']);
    expect(app.state.settings['icon'], 'night');
  });

  testWidgets('the widget is added, or the app explains how', (tester) async {
    final app = TestApp(tester, content);
    await app.open('/widget');
    await app.tap(find.widgetWithText(FilledButton, 'Add widget'));
    expect(find.byType(AlertDialog), findsNothing);
    app.phone.allows = false;
    await app.tap(find.widgetWithText(FilledButton, 'Add widget'));
    expect(find.textContaining('Press and hold an empty place'), findsOneWidget);
  });

  testWidgets('reminders are off until chosen, need a yes from the phone, and can be turned off', (tester) async {
    final app = TestApp(tester, content);
    await app.open('/settings');
    await tester.pump(const Duration(seconds: 2));
    expect(app.phone.reminders, isEmpty);
    app.phone.allows = false;
    await app.tap('Reminder');
    await app.tap('OK');
    expect(find.text('Allow notifications in your phone’s settings first.'), findsOneWidget);
    expect(app.state.settings['reminder'], isNull);
    app.phone.allows = true;
    await app.tap('Reminder');
    await app.tap('OK');
    expect(app.state.settings['reminder'], '19:00');
    await tester.pump(const Duration(seconds: 2));
    expect(app.phone.reminders, hasLength(reminderDays));
    await app.tap(find.descendant(of: find.widgetWithText(LineRow, 'Reminder'), matching: find.byType(Switch)));
    await tester.pump(const Duration(seconds: 2));
    expect(app.phone.reminders, isEmpty);
  });

  test('a reminder skips a day that is already done, comes at the same time each day, and counts the words', () {
    final busy = learnerOfAWeek(content, const {'reminder': '19:30'});
    final plan = remindersFor(busy, day, english);
    expect(plan, hasLength(reminderDays - 1), reason: 'today has minutes already');
    expect(plan.first.at, DateTime(day.year, day.month, day.day + 1, 19, 30));
    expect(plan.every((r) => r.at.hour == 19 && r.at.minute == 30), isTrue);
    expect(plan.first.body, english.wordsToReview(busy.due(plan.first.at).length));
    expect(remindersFor(LearnerState(settings: const {'reminder': '8:00'}), day, english).first.at.day, day.day + 1, reason: 'eight has passed');
    expect(remindersFor(LearnerState(settings: const {'reminder': ''}), day, english), isEmpty);
  });

  test('no reminder can come after nine in the evening, even an hour late', () {
    expect([for (final (h, m) in [(5, 59), (6, 0), (19, 0), (20, 0), (20, 1), (21, 0), (0, 0)]) mayRemindAt(h, m)], [false, true, true, true, false, false, false]);
  });

  test('the widget has a word for each day of a month, the same one as Learn shows', () {
    final given = widgetContent(content, learnerOfAWeek(content, const {'language': 'om', 'reading': 'hidden'}), day, english);
    final days = given['days']! as List<Map<String, Object?>>;
    expect({for (final d in days) d['day']}, hasLength(widgetDays));
    expect(days.first['day'], dayKey(day));
    expect(days.first['ethiopic'], content.wordOf(day)!.ethiopic);
    expect(days.first['latin'], '');
    expect(given['note'], english.sampleLetters);
  });
}
