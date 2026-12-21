import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/wasm.dart';

import 'scripts_page.dart';
import 'search.dart';

/// Web trial: draws the three scripts and times search inside the browser.
Future<void> main() async {
  String result;
  try {
    final sqlite = await WasmSqlite3.loadFromUrlString('sqlite3.wasm');
    sqlite.registerVirtualFileSystem(InMemoryFileSystem(), makeDefault: true);
    result = timeSearch(sqlite.openInMemory());
  } catch (error) {
    result = 'Search failed: $error';
  }
  debugPrint('TRIAL $result');
  runApp(MaterialApp(debugShowCheckedModeBanner: false, home: ScriptsPage(footer: result)));
}
