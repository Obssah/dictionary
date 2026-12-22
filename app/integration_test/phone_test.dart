/// Runs on a real phone or an emulator, with content that has recordings:
/// flutter test integration_test/phone_test.dart -d DEVICE
/// Checks what no other test can: the parts of the app that belong to the phone.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harari_dictionary/core/phone.dart';
import 'package:harari_dictionary/data/open/open.dart';
import 'package:harari_dictionary/main.dart' as app;
import 'package:integration_test/integration_test.dart';
import 'package:just_audio/just_audio.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final phone = Phone();

  testWidgets('the app opens', (tester) async {
    app.main();
    for (var i = 0; i < 50 && find.text('Start learning').evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Start learning'), findsOneWidget);
  });

  testWidgets('a recording of the content plays to its end', (tester) async {
    final player = AudioPlayer();
    final length = await player.setAsset('assets/content/audio/W0001_f.opus');
    await player.play().timeout(const Duration(seconds: 20));
    expect((player.processingState, length! > Duration.zero), (ProcessingState.completed, true));
    await player.dispose();
  });

  testWidgets('the learner records and hears it, and the file is gone afterwards', (tester) async {
    final voice = Voice();
    expect(await voice.allowed(), isTrue);
    await voice.start();
    await Future<void>.delayed(const Duration(seconds: 2));
    expect(await voice.stop(), isTrue);
    final file = await voiceFile();
    expect(await sizeOfVoice(file), greaterThan(500));
    await voice.play().timeout(const Duration(seconds: 20));
    await voice.dispose();
    expect(await sizeOfVoice(file), 0);
  });

  testWidgets('reminders are planned and taken back', (tester) async {
    if (phone.isApple) await phone.allowQuietReminders();
    final from = DateTime.now().add(const Duration(days: 1));
    await phone.plan([for (var i = 0; i < 14; i++) (at: from.add(Duration(days: i)), title: 'ሀ', body: 'ሁ')], 'ሂ');
    expect(await phone.planned(), 14);
    await phone.plan(const [], 'ሂ');
    expect(await phone.planned(), 0);
  });

  testWidgets('the widget takes its words, and a picture is saved', (tester) async {
    await phone.fillWidget({'title': '', 'note': '', 'days': <Object>[]});
    final picture = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');
    expect(await phone.savePicture(Uint8List.fromList(picture), 'harari-test'), isTrue);
  });

  testWidgets('the icon changes and changes back', (tester) async {
    if (phone.isApple) {
      // The answer waits for a tap on the message that iOS shows. The change does not.
      unawaited(phone.setIcon('night'));
      for (var i = 0; i < 20 && await phone.icon() != 'Gate-night'; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
      expect(await phone.icon(), 'Gate-night');
      return;
    }
    expect(await phone.setIcon('night'), isTrue);
    expect(await phone.setIcon('teal'), isTrue);
  });
}
