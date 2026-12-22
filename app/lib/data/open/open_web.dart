import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:flutter/services.dart';
import 'package:sqlite3/wasm.dart';
import 'package:typed_data/typed_buffers.dart';
import 'package:web/web.dart' show URL;

final _sqlite = Uri.parse('sqlite3.wasm');

Future<QueryExecutor> openUserDatabase() async => (await WasmDatabase.open(databaseName: 'learner', sqlite3Uri: _sqlite, driftWorkerUri: Uri.parse('drift_worker.js'))).resolvedExecutor;

/// A browser does not let us rename its storage.
Future<bool> putProgressAside() async => false;

/// The pack is only read, so it stays in memory.
Future<QueryExecutor> openPack(String asset) async {
  final bytes = await rootBundle.load(asset);
  final sqlite = await WasmSqlite3.loadFromUrl(_sqlite);
  final files = InMemoryFileSystem();
  files.fileData['/content.sqlite'] = Uint8Buffer()..addAll(bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes));
  sqlite.registerVirtualFileSystem(files, makeDefault: true);
  return WasmDatabase(sqlite3: sqlite, path: '/content.sqlite', enableMigrations: false);
}

/// A browser keeps the recording in memory and names it itself.
Future<String> voiceFile() async => '';
Future<void> deleteVoice(String file) async => URL.revokeObjectURL(file);
Future<int> sizeOfVoice(String file) async => 0;
