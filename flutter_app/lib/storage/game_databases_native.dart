import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;
import 'package:sqlite3/sqlite3.dart';

import 'sqlite_helpers.dart';

class GameDatabases {
  GameDatabases._(this.content, this._practicePath, this._progress);

  final Database content;
  final String _practicePath;
  final Database _progress;

  static Future<GameDatabases> open() async {
    final directory = await getApplicationSupportDirectory();
    await directory.create(recursive: true);

    Future<String> install(String filename) async {
      final asset = await rootBundle.load('assets/database/$filename');
      final data = asset.buffer.asUint8List(
        asset.offsetInBytes,
        asset.lengthInBytes,
      );
      final target = File(
        '${directory.path}${Platform.pathSeparator}$filename',
      );
      var replace = !await target.exists();
      if (!replace) {
        final current = await target.readAsBytes();
        if (current.length != data.length) {
          replace = true;
        } else {
          for (var i = 0; i < current.length; i++) {
            if (current[i] != data[i]) {
              replace = true;
              break;
            }
          }
        }
      }
      if (replace) await target.writeAsBytes(data, flush: true);
      return target.path;
    }

    final contentPath = await install('content.sqlite');
    final practicePath = await install('practice.sqlite');
    final schema = await rootBundle.loadString(
      'assets/database/progress_schema.sql',
    );
    final save = File(
      '${directory.path}${Platform.pathSeparator}progress.sqlite',
    );
    final isNew = !await save.exists();
    final content = sqlite3.open(contentPath, mode: OpenMode.readOnly);
    Database? progress;
    try {
      progress = sqlite3.open(save.path);
      prepareProgress(progress, schema);
      return GameDatabases._(content, practicePath, progress);
    } catch (_) {
      content.close();
      progress?.close();
      if (isNew && await save.exists()) await save.delete();
      rethrow;
    }
  }

  Database openPractice() =>
      sqlite3.open(_practicePath, mode: OpenMode.readOnly);

  Future<T> withProgress<T>(
    T Function(CommonDatabase) action, {
    bool write = false,
  }) async => action(_progress);

  Future<Map<String, dynamic>> evaluate(String sql) async {
    final receiver = ReceivePort();
    Isolate? isolate;
    try {
      isolate = await Isolate.spawn(_queryWorker, (
        _practicePath,
        sql,
        receiver.sendPort,
      ));
      final reply = await receiver.first.timeout(const Duration(seconds: 3));
      return Map<String, dynamic>.from(reply as Map);
    } on TimeoutException {
      return {'error': queryTimeoutMessage};
    } finally {
      isolate?.kill(priority: Isolate.immediate);
      receiver.close();
    }
  }
}

void _queryWorker((String, String, SendPort) args) {
  final (path, sql, port) = args;
  Database? db;
  try {
    db = sqlite3.open(path, mode: OpenMode.readOnly);
    port.send(evaluateLearnerQuery(db, sql));
  } on SqliteException catch (error) {
    port.send({'error': error.message});
  } catch (error) {
    port.send({'error': 'Unable to evaluate SQL: $error'});
  } finally {
    db?.close();
  }
}
