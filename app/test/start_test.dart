import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:harari_dictionary/core/parts.dart';
import 'package:harari_dictionary/data/open/open_native.dart' as phone;
import 'package:harari_dictionary/data/start.dart';
import 'package:harari_dictionary/data/user_database.dart';

import 'kit.dart';

/// What happens when a file on the phone is damaged, half written, or does not fit any more.
void main() {
  late Directory folder;
  late Content content;
  final pack = File('assets/content/content.sqlite').readAsBytesSync();
  setUpAll(() async {
    content = await loadPack();
    await loadFonts();
  });
  setUp(() => folder = Directory.systemTemp.createTempSync('harari'));
  tearDown(() => folder.deleteSync(recursive: true));

  group('the content', () {
    late File file;
    setUp(() => file = File('${folder.path}/content.sqlite'));
    Uint8List changed() => Uint8List.fromList(pack)..[pack.length - 1] ^= 1;

    test('is put in place, and left alone when it is already right', () async {
      await phone.placePack(pack, file);
      expect(file.readAsBytesSync(), pack);
      file.setLastModifiedSync(DateTime(2020));
      await phone.placePack(pack, file);
      expect(file.lastModifiedSync(), DateTime(2020));
      expect((await loadPack(file.path)).words, isNotEmpty);
    });

    for (final (name, damage) in [('empty', Uint8List(0)), ('half written', Uint8List.sublistView(pack, 0, pack.length ~/ 2)), ('not a database', Uint8List.fromList(utf8.encode('nonsense' * 99))), ('changed in one place', changed())]) {
      test('a copy that is $name is replaced', () async {
        file.writeAsBytesSync(damage);
        await phone.placePack(pack, file);
        expect(file.readAsBytesSync(), pack);
        expect(folder.listSync(), hasLength(1));
      });
    }

    test('on a full phone the old one stays in use, but never a broken one', () async {
      // A folder in the way: nothing can be written there.
      Directory('${file.path}.new/x').createSync(recursive: true);
      final old = changed();
      file.writeAsBytesSync(old);
      await phone.placePack(pack, file);
      expect(file.readAsBytesSync(), old);
      file.writeAsBytesSync(Uint8List.sublistView(old, 0, old.length ~/ 2));
      await expectLater(phone.placePack(pack, file), throwsA(isA<FileSystemException>()));
    });
  });

  group('the progress', () {
    late File file;
    setUp(() => file = File('${folder.path}/learner.sqlite'));
    Future<Start> open({bool Function(String)? exists}) => openLearner(() => phone.openUserDatabase(folder), () => phone.putProgressAside(folder), exists: exists ?? content.items.containsKey);

    Future<void> learn(UserDatabase db, LearnerState first) async {
      final container = ProviderContainer(overrides: [userDatabaseProvider.overrideWithValue(db), firstStateProvider.overrideWithValue(first), clockProvider.overrideWithValue(() => day)]);
      await container.read(learnerProvider.notifier).set('onboarded', '1');
      await container.read(learnerProvider.notifier).finishLesson('U01-1', {'W0001': true, 'W0002': false}, const Duration(minutes: 3));
      await container.read(learnerProvider.notifier).toggleSaved('W0002');
      container.dispose();
    }

    // test/progress holds a file from each version that people have used. When a table changes, raise
    // schemaVersion, write the upgrade, and add a new file: flutter test test/start_test.dart --dart-define=KEEP=true
    test('progress from every earlier version still opens', () async {
      final old = Directory('test/progress');
      if (const bool.fromEnvironment('KEEP')) {
        final now = await open();
        await learn(now.db, now.state);
        final version = now.db.schemaVersion;
        await now.db.close();
        file.copySync('${old.path}/$version.sqlite');
      }
      final files = old.listSync().whereType<File>().toList();
      final latest = UserDatabase(await phone.openUserDatabase(folder));
      expect(files.map((f) => f.uri.pathSegments.last), contains('${latest.schemaVersion}.sqlite'), reason: 'this version has no file yet');
      await latest.close();
      for (final kept in files) {
        kept.copySync(file.path);
        final opened = await open();
        expect([opened.damaged, opened.state.cards.keys.toSet(), opened.state.finished, opened.state.saved, opened.state.onboarded, opened.state.days.length], [false, {('W0001', 'read'), ('W0002', 'read')}, {'U01-1'}, {'W0002'}, true, 1], reason: kept.path);
        // It can go on from there.
        await learn(opened.db, opened.state);
        await opened.db.close();
      }
    });

    test('is there again after closing', () async {
      final first = await open();
      expect(first.damaged, isFalse);
      await learn(first.db, first.state);
      await first.db.close();
      final again = await open();
      expect([again.damaged, again.state.cards.length, again.state.finished, again.state.saved], [false, 2, {'U01-1'}, {'W0002'}]);
      await again.db.close();
    });

    for (final (name, damage) in <(String, void Function(File))>[
      ('overwritten', (f) => f.writeAsStringSync('nonsense' * 999)),
      ('cut off', (f) => f.writeAsBytesSync(Uint8List.sublistView(f.readAsBytesSync(), 0, 5000))),
      ('damaged inside', (f) => f.writeAsBytesSync(f.readAsBytesSync()..fillRange(4096, f.lengthSync(), 0x5A))),
    ]) {
      test('a file that is $name is kept aside, and the app opens', () async {
        final first = await open();
        await learn(first.db, first.state);
        await first.db.close();
        damage(file);
        final broken = file.readAsBytesSync(), again = await open();
        expect((again.damaged, again.state.cards.length), (true, 0));
        // The new file works like any other.
        await learn(again.db, again.state);
        await again.db.close();
        final third = await open();
        expect((third.damaged, third.state.cards.length), (false, 2));
        await third.db.close();
        final aside = folder.listSync().whereType<File>().where((f) => f.path.contains('damaged') && f.path.endsWith('.sqlite'));
        expect(aside.single.readAsBytesSync(), broken);
      });
    }

    test('any other problem does not touch it', () async {
      var aside = false;
      await expectLater(
        openLearner(() async => throw const FileSystemException('No space left on device'), () async => aside = true, exists: (_) => true),
        throwsA(isA<FileSystemException>()),
      );
      Directory(file.path).createSync(); // SQLite cannot open a folder. That is not a damaged file.
      await expectLater(openLearner(() => phone.openUserDatabase(folder), () async => aside = true, exists: (_) => true), throwsA(anything));
      expect(aside, isFalse);
    });

    test('one row that cannot be read is skipped', () async {
      final first = await open();
      await learn(first.db, first.state);
      await (first.db.update(first.db.cards)..where((c) => c.item.equals('W0001'))).write(const CardsCompanion(state: Value('{')));
      await first.db.close();
      final again = await open();
      expect([again.damaged, for (final k in again.state.cards.keys) k.$1], [false, 'W0002']);
      await again.db.close();
    });

    test('a withdrawn word is not asked or counted, and comes back with the word', () async {
      final first = await open();
      await learn(first.db, first.state);
      await first.db.close();
      final without = await open(exists: (id) => id != 'W0002');
      expect([without.state.due(DateTime(2030)).length, without.state.wordCount, without.state.saved], [1, 1, isEmpty]);
      // The copy of the progress still has it.
      final container = ProviderContainer(overrides: [userDatabaseProvider.overrideWithValue(without.db), firstStateProvider.overrideWithValue(without.state)]);
      final copy = jsonDecode(await container.read(learnerProvider.notifier).export()) as Map<String, dynamic>;
      expect([copy['cards'], copy['saved']], [hasLength(2), ['W0002']]);
      container.dispose();
      await without.db.close();
      final back = await open();
      expect([back.state.cards.length, back.state.saved], [2, {'W0002'}]);
      await back.db.close();
    });
  });

  testWidgets('the learner is told once, in their language, and goes on', (tester) async {
    final app = TestApp(tester, content, size: const Size(320, 568), textScale: 2, settings: const {'language': 'om'}, startedFresh: true);
    await app.open();
    expect(find.text('Guddinni kee dubbifamuu hin dandeenye'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await app.tap('Tole');
    expect(find.byType(AlertDialog), findsNothing);
  });
}
