import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

// Tests give their own [folder].
Future<QueryExecutor> openUserDatabase([Directory? folder]) async => NativeDatabase.createInBackground(File(p.join((folder ?? await getApplicationSupportDirectory()).path, 'learner.sqlite')));

/// Renames a damaged progress file, and what SQLite keeps next to it, so that a new one can start.
Future<bool> putProgressAside([Directory? folder]) async {
  final name = p.join((folder ?? await getApplicationSupportDirectory()).path, 'learner'), when = DateTime.now().millisecondsSinceEpoch;
  for (final end in ['', '-wal', '-shm', '-journal']) {
    final file = File('$name.sqlite$end');
    if (await file.exists()) await file.rename('$name-damaged-$when.sqlite$end');
  }
  return true;
}

/// SQLite needs a real file, so the pack is copied out of the app. It is compared each time the app
/// opens: an app update brings its own pack, and a damaged copy is replaced.
Future<QueryExecutor> openPack(String asset) async {
  final bytes = await rootBundle.load(asset);
  final file = File(p.join((await getApplicationSupportDirectory()).path, 'content.sqlite'));
  await placePack(bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes), file);
  return NativeDatabase.createInBackground(file, enableMigrations: false);
}

/// Writes next to the old copy and swaps in one step, so there is always a whole one.
/// When the phone is full, the old one stays in use.
Future<void> placePack(Uint8List pack, File file) async {
  final old = await file.exists() ? await file.readAsBytes() : null;
  if (old != null && listEquals(old, pack)) return;
  final fresh = File('${file.path}.new');
  try {
    await fresh.writeAsBytes(pack, flush: true);
    await fresh.rename(file.path);
  } on FileSystemException {
    if (await fresh.exists()) await fresh.delete();
    if (old == null || !_isWhole(old)) rethrow;
  }
}

/// A half-written file is shorter than its first page says it is.
bool _isWhole(Uint8List pack) {
  if (pack.length < 100) return false;
  final head = ByteData.sublistView(pack), page = head.getUint16(16);
  return (page == 1 ? 65536 : page) * head.getUint32(28) == pack.length;
}

Future<String> voiceFile() async => p.join((await getTemporaryDirectory()).path, 'my-voice.m4a');
Future<void> deleteVoice(String file) async {
  if (await File(file).exists()) await File(file).delete();
}
Future<int> sizeOfVoice(String file) async => await File(file).exists() ? await File(file).length() : 0;
