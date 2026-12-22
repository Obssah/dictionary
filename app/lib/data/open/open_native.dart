import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<QueryExecutor> openUserDatabase() async => NativeDatabase.createInBackground(File(p.join((await getApplicationSupportDirectory()).path, 'learner.sqlite')));

/// SQLite needs a real file, so the pack is copied out of the app each time it opens.
/// It is small, and this way an app update always brings its own pack.
Future<QueryExecutor> openPack(String asset) async {
  final bytes = await rootBundle.load(asset);
  final file = File(p.join((await getApplicationSupportDirectory()).path, 'content.sqlite'));
  await file.writeAsBytes(bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes), flush: true);
  return NativeDatabase.createInBackground(file, enableMigrations: false);
}

Future<String> voiceFile() async => p.join((await getTemporaryDirectory()).path, 'my-voice.m4a');
Future<void> deleteVoice(String file) async {
  if (await File(file).exists()) await File(file).delete();
}
Future<int> sizeOfVoice(String file) async => await File(file).exists() ? await File(file).length() : 0;
