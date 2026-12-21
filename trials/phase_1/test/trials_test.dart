import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:fsrs/fsrs.dart' as fsrs;
import 'package:harari_trials/oromo.dart';
import 'package:harari_trials/scripts_page.dart';
import 'package:harari_trials/search.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  group('three scripts', () {
    setUpAll(() async {
      for (final (family, file) in [('Onest', 'Onest'), ('Noto Sans', 'NotoSans'), ('Noto Sans Ethiopic', 'NotoSansEthiopic'), ('Noto Naskh Arabic', 'NotoNaskhArabic')]) {
        await (FontLoader(family)..addFont(rootBundle.load('fonts/$file.ttf'))).load();
      }
    });
    for (final scale in [1.0, 2.0]) {
      testWidgets('look right at ${(scale * 100).round()}% text size', (tester) async {
        tester.view
          ..physicalSize = const Size(780, 1688)
          ..devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(MaterialApp(
          debugShowCheckedModeBanner: false,
          home: MediaQuery(data: MediaQueryData(size: const Size(390, 844), textScaler: TextScaler.linear(scale)), child: const ScriptsPage()),
        ));
        expect(tester.takeException(), isNull);
        await expectLater(find.byType(ScriptsPage), matchesGoldenFile('pictures/scripts_${(scale * 100).round()}.png'));
      });
    }
  });

  group('app languages', () {
    test('Flutter has Amharic but not Afaan Oromo', () {
      expect(GlobalMaterialLocalizations.delegate.isSupported(const Locale('am')), isTrue);
      expect(GlobalMaterialLocalizations.delegate.isSupported(const Locale('om')), isFalse);
    });
    for (final (code, ok) in [('om', 'Tole'), ('am', 'እሺ')]) {
      testWidgets('$code works in a date picker', (tester) async {
        await tester.pumpWidget(MaterialApp(
          locale: Locale(code),
          supportedLocales: const [Locale('en'), Locale('am'), Locale('om')],
          localizationsDelegates: const [OromoDelegate(), OromoWidgetsDelegate(), OromoCupertinoDelegate(), GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
          home: Builder(builder: (context) => TextButton(onPressed: () => showDatePicker(context: context, firstDate: DateTime(2026), lastDate: DateTime(2028), initialDate: DateTime(2027)), child: const Text('open'))),
        ));
        await tester.pumpAndSettle();
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(find.text(ok), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('search', () {
    test('accepts any script and forgives small slips', () {
      final search = Search(sqlite3.openInMemory())
        ..addAll([('W1', 'ሀሁሂ'), ('W1', 'hahuhi'), ('W1', 'water'), ('W1', 'ውሃ'), ('W1', 'bishaan'), ('W2', 'to water plants'), ('W3', "har'a"), ('W4', 'ሠላም')]);
      expect(search.find('water').first.id, 'W1');
      expect(search.find('WAT').map((h) => h.id), ['W1', 'W2']);
      expect(search.find('ሐሁ').first.id, 'W1');
      expect(search.find('ሰላ').first.id, 'W4');
      expect(search.find('hara').first.id, 'W3');
      expect(search.find('ḥahū').first.id, 'W1');
      expect(search.find('watre').single.guess, isTrue);
      expect(search.find('ውሀ').length, 0, reason: 'two letters are too short to guess');
      expect(search.find('"; DROP').isEmpty, isTrue);
      expect(search.find('   ').isEmpty, isTrue);
    });
    test('is fast with 5,000 entries', () {
      final result = timeSearch(sqlite3.openInMemory());
      // ignore: avoid_print
      print(result);
    });
  });

  test('FSRS spreads reviews out, and brings a forgotten word back soon', () async {
    final scheduler = fsrs.Scheduler(enableFuzzing: false);
    var card = await fsrs.Card.create();
    var now = DateTime.utc(2027);
    final gaps = <int>[];
    for (var i = 0; i < 6; i++) {
      card = scheduler.reviewCard(card, fsrs.Rating.good, reviewDateTime: now).card;
      gaps.add(card.due.difference(now).inDays);
      now = card.due;
    }
    // ignore: avoid_print
    print('Days between reviews when every answer is Good: $gaps');
    for (var i = 2; i < gaps.length; i++) {
      expect(gaps[i], greaterThan(gaps[i - 1]));
    }
    final again = scheduler.reviewCard(card, fsrs.Rating.again, reviewDateTime: now).card;
    expect(again.due.difference(now).inHours, lessThan(24));
    expect(fsrs.Card.fromMap(again.toMap()).toMap(), again.toMap());
  });
}
