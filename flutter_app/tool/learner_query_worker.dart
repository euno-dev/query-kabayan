import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:query_kabayan/storage/sqlite_helpers.dart';
import 'package:sqlite3/wasm.dart';
import 'package:typed_data/typed_buffers.dart';
import 'package:web/web.dart' as web;

Future<void> main() async {
  final scope = globalContext as web.DedicatedWorkerGlobalScope;
  try {
    final sqlite = await WasmSqlite3.loadFromUrlString('sqlite3.wasm');
    final response = await scope
        .fetch('assets/assets/database/practice.sqlite'.toJS)
        .toDart;
    if (!response.ok) throw StateError('The practice database is unavailable.');
    final data = (await response.arrayBuffer().toDart).toDart;
    const path = '/practice.sqlite';
    final files = InMemoryFileSystem();
    files.fileData[path] = Uint8Buffer()..addAll(data.asUint8List());
    sqlite.registerVirtualFileSystem(files, makeDefault: true);
    final db = sqlite.open(path, mode: OpenMode.readOnly);

    scope.onmessage = ((web.MessageEvent event) {
      final sql = (event.data as JSString).toDart;
      try {
        scope.postMessage(jsonEncode(evaluateLearnerQuery(db, sql)).toJS);
      } catch (_) {
        scope.postMessage('unavailable'.toJS);
      } finally {
        db.close();
      }
    }).toJS;
    scope.postMessage('ready'.toJS);
  } catch (_) {
    scope.postMessage('unavailable'.toJS);
  }
}
