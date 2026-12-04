import 'dart:typed_data';

import 'package:sqlite3/common.dart';

void prepareProgress(CommonDatabase db, String schema) {
  db.execute('PRAGMA foreign_keys = ON');
  final columns = db.select('PRAGMA table_info(players)');
  if (columns.isEmpty) {
    db.execute(schema);
  } else if (!columns.any((row) => row['name'] == 'photo_face_up')) {
    db.execute(
      'ALTER TABLE players ADD COLUMN photo_face_up INTEGER CHECK(photo_face_up IN (0, 1))',
    );
  }
}

Map<String, dynamic> evaluateLearnerQuery(CommonDatabase db, String sql) {
  try {
    db.config.doubleQuotedStringLiterals = true;
    db.execute('PRAGMA query_only = ON');
    final result = db.select(
      'SELECT * FROM ($sql) AS learner_result LIMIT 501',
    );
    final rows = result.rows.map((row) {
      return row.map((value) {
        if (value == null || value is num) return value;
        if (value is Uint8List) return '[binary data]';
        final text = value.toString();
        return text.length > 300 ? '${text.substring(0, 300)}…' : text;
      }).toList();
    }).toList();
    return {'columns': result.columnNames, 'rows': rows};
  } on SqliteException catch (error) {
    return {'error': error.message};
  }
}

const queryTimeoutMessage =
    'Query time limit exceeded (3 seconds). Simplify your SELECT.';
