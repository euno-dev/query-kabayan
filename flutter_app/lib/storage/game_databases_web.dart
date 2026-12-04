import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:sqlite3/wasm.dart';
import 'package:typed_data/typed_buffers.dart';
import 'package:web/web.dart' as web;

import 'sqlite_helpers.dart';

class GameDatabases {
  GameDatabases._(this.content, this._sqlite, this._saves, this._schema);

  static const _contentPath = '/content.sqlite';
  static const _practicePath = '/practice.sqlite';
  static const _progressPath = '/progress.sqlite';
  static const _saveStore = 'saves';
  static const _saveKey = 'progress';

  final CommonDatabase content;
  final WasmSqlite3 _sqlite;
  final web.IDBDatabase _saves;
  final String _schema;

  static Future<GameDatabases> open() async {
    final sqlite = await WasmSqlite3.loadFromUrlString('sqlite3.wasm');
    final files = InMemoryFileSystem();
    sqlite.registerVirtualFileSystem(files, makeDefault: true);

    Future<void> load(String path) async {
      final asset = await rootBundle.load('assets/database$path');
      files.fileData[path] = Uint8Buffer()
        ..addAll(
          asset.buffer.asUint8List(asset.offsetInBytes, asset.lengthInBytes),
        );
    }

    await Future.wait([load(_contentPath), load(_practicePath)]);
    final schema = await rootBundle.loadString(
      'assets/database/progress_schema.sql',
    );
    final saves = await _openSaves();
    final content = sqlite.open(_contentPath, mode: OpenMode.readOnly);
    return GameDatabases._(content, sqlite, saves, schema);
  }

  static Future<web.IDBDatabase> _openSaves() {
    final ready = Completer<web.IDBDatabase>();
    final request = web.window.indexedDB.open('query-kabayan', 1);
    request.onupgradeneeded = ((web.Event _) {
      (request.result as web.IDBDatabase).createObjectStore(_saveStore);
    }).toJS;
    request.onsuccess = ((web.Event _) {
      final database = request.result as web.IDBDatabase;
      database.onversionchange = ((web.Event _) => database.close()).toJS;
      ready.complete(database);
    }).toJS;
    request.onerror = ((web.Event _) {
      ready.completeError(StateError('Browser storage could not be opened.'));
    }).toJS;
    return ready.future;
  }

  CommonDatabase openPractice() =>
      _sqlite.open(_practicePath, mode: OpenMode.readOnly);

  Future<T> withProgress<T>(
    T Function(CommonDatabase) action, {
    bool write = false,
  }) {
    final result = Completer<T>();
    final tx = _saves.transaction(
      _saveStore.toJS,
      write ? 'readwrite' : 'readonly',
    );
    final store = tx.objectStore(_saveStore);
    late T value;
    tx.oncomplete = ((web.Event _) => result.complete(value)).toJS;
    tx.onabort = ((web.Event _) {
      if (!result.isCompleted) {
        result.completeError(
          StateError('Browser storage could not save your progress.'),
        );
      }
    }).toJS;

    final request = store.get(_saveKey.toJS);
    request.onsuccess = ((web.Event _) {
      // The IndexedDB read and write share a transaction. Simultaneous tabs
      // therefore modify the latest save instead of overwriting each other.
      final files = InMemoryFileSystem(name: 'progress');
      CommonDatabase? db;
      try {
        final saved = request.result;
        if (!saved.isUndefinedOrNull) {
          files.fileData[_progressPath] = Uint8Buffer()
            ..addAll((saved as JSUint8Array).toDart);
        }
        _sqlite.registerVirtualFileSystem(files);
        db = _sqlite.open(_progressPath, vfs: files.name);
        prepareProgress(db, _schema);
        value = action(db);
        if (write) {
          store.put(
            Uint8List.fromList(files.fileData[_progressPath]!).toJS,
            _saveKey.toJS,
          );
        }
      } catch (error, stackTrace) {
        result.completeError(error, stackTrace);
        tx.abort();
      } finally {
        db?.close();
        _sqlite.unregisterVirtualFileSystem(files);
      }
    }).toJS;
    return result.future;
  }

  Future<Map<String, dynamic>> evaluate(String sql) async {
    final worker = web.Worker('learner_query_worker.js'.toJS);
    final ready = Completer<void>();
    final result = Completer<Map<String, dynamic>>();

    void fail() {
      final error = StateError('The browser SQL engine could not start.');
      if (!ready.isCompleted) {
        ready.completeError(error);
      } else if (!result.isCompleted) {
        result.completeError(error);
      }
    }

    worker.onmessage = ((web.MessageEvent event) {
      final message = (event.data as JSString).toDart;
      if (message == 'ready') {
        ready.complete();
      } else if (message == 'unavailable') {
        fail();
      } else {
        result.complete(Map<String, dynamic>.from(jsonDecode(message) as Map));
      }
    }).toJS;
    worker.onerror = ((web.Event _) => fail()).toJS;
    try {
      await ready.future.timeout(const Duration(seconds: 20));
      worker.postMessage(sql.toJS);
      return await result.future.timeout(
        const Duration(seconds: 3),
        onTimeout: () => {'error': queryTimeoutMessage},
      );
    } finally {
      worker.terminate();
    }
  }
}
