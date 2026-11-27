/// Native-only, entirely offline replacement for the previous HTTP ApiService.
/// The existing Flutter screens keep their method signatures unchanged.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import 'models.dart';
import 'offline_sql_safety.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}

enum ServerHealth { ok, databaseProblem, offline }

const _maxAttempts = 5;
const _maxHints = 2;
const _maxVisibleRows = 200;
const _maxReadRows = 501;
const _scoreRule =
    'Start at 100. -10 per wrong attempt, -15 per hint. '
    'After 5 failed attempts the solution is shown and you earn 10 points.';

int _number(dynamic value) => (value as num).toInt();
String _asText(dynamic value) => (value ?? '').toString();

/// Grading matches the legacy Node.js compare.js contract, including duplicate
/// rows, exact projected columns and optional ORDER BY-sensitive comparison.
String? _mismatch(
  List<String> columns,
  List<List<dynamic>> rows,
  Map<String, dynamic> expected,
) {
  final targetCols = (expected['columns'] as List)
      .map((e) => e.toString().toLowerCase())
      .toList();
  final actualCols = columns.map((e) => e.toLowerCase()).toList();
  if (targetCols.length != actualCols.length) return 'COLUMNS';
  for (var i = 0; i < targetCols.length; i++) {
    if (targetCols[i] != actualCols[i]) return 'COLUMNS';
  }
  final expectedRows = (expected['rows'] as List).cast<List<dynamic>>();
  if (rows.length != expectedRows.length) return 'ROW_COUNT';
  String key(List<dynamic> row) =>
      jsonEncode(row.map((v) => v?.toString()).toList());
  final actualKeys = rows.map(key).toList();
  final expectedKeys = expectedRows.map(key).toList();
  final sortedActual = actualKeys.toList()..sort();
  final sortedExpected = expectedKeys.toList()..sort();
  for (var i = 0; i < sortedActual.length; i++) {
    if (sortedActual[i] != sortedExpected[i]) return 'ROWS';
  }
  if (expected['ordered'] == true) {
    for (var i = 0; i < actualKeys.length; i++) {
      if (actualKeys[i] != expectedKeys[i]) return 'ORDER';
    }
  }
  return null;
}

Map<String, dynamic> _comparisonFeedback(
  String? reason,
  Map<String, dynamic> expected,
  List<String> columns,
  int rowCount,
) {
  switch (reason) {
    case 'COLUMNS':
      return {
        'title': 'Your query ran, but the columns are different',
        'message':
            'Expected columns: ${(expected['columns'] as List).join(', ')}. '
            'Your query returned: ${columns.join(', ')}. Pick the requested columns in order.',
        'detail': '',
      };
    case 'ROW_COUNT':
      return {
        'title': 'Your query ran, but the number of rows is different',
        'message':
            'Expected ${(expected['rows'] as List).length} row(s), got $rowCount. Check WHERE and JOIN.',
        'detail': '',
      };
    case 'ORDER':
      return {
        'title': 'Right rows, wrong order',
        'message': 'Try adding or correcting ORDER BY.',
        'detail': '',
      };
    default:
      return {
        'title': 'Your query ran, but the rows differ',
        'message':
            'Check the mission conditions and compare the returned records.',
        'detail': '',
      };
  }
}

Map<String, dynamic> _sqlError(String message) {
  final lower = message.toLowerCase();
  if (lower.contains('no such column')) {
    return {
      'title': 'Unknown column',
      'message': 'Check the schema viewer for the correct column name.',
      'detail': message,
    };
  }
  if (lower.contains('no such table')) {
    return {
      'title': 'Unknown table',
      'message': 'Open the schema viewer and check the table name.',
      'detail': message,
    };
  }
  if (lower.contains('ambiguous')) {
    return {
      'title': 'Ambiguous column',
      'message': 'Prefix the column with its table name.',
      'detail': message,
    };
  }
  if (lower.contains('syntax') || lower.contains('incomplete input')) {
    return {
      'title': 'Syntax error',
      'message': 'Review SELECT, FROM, WHERE, commas and quotes.',
      'detail': message,
    };
  }
  return {
    'title': 'SQL error',
    'message': 'SQLite could not execute this query. Check the details.',
    'detail': message,
  };
}

/// The only SQL executed in this isolate is learner SQL on practice.sqlite.
/// A separate, read-only connection prevents write access to game progress or
/// answers. A worker can be terminated after a bounded execution time.
void _queryWorker(List<dynamic> args) {
  final path = args[0] as String;
  final sql = args[1] as String;
  final port = args[2] as SendPort;
  Database? db;
  try {
    db = sqlite3.open(path, mode: OpenMode.readOnly);
    db.config.doubleQuotedStringLiterals = true;
    db.execute('PRAGMA query_only = ON');
    // The outer LIMIT caps the number of materialized rows even for bad joins.
    final result = db.select(
      'SELECT * FROM ($sql) AS learner_result LIMIT $_maxReadRows',
    );
    final rowData = <List<dynamic>>[];
    for (final raw in result.rows) {
      rowData.add(
        raw.map((v) {
          if (v == null || v is num) return v;
          if (v is Uint8List) return '[binary data]';
          final text = v.toString();
          return text.length > 300 ? '${text.substring(0, 300)}…' : text;
        }).toList(),
      );
    }
    port.send({'columns': result.columnNames, 'rows': rowData});
  } on SqliteException catch (e) {
    port.send({'error': e.message});
  } catch (e) {
    port.send({'error': 'Unable to evaluate SQL: $e'});
  } finally {
    db?.close();
  }
}

Future<Map<String, dynamic>> _evaluate(String practicePath, String sql) async {
  final receiver = ReceivePort();
  Isolate? isolate;
  try {
    isolate = await Isolate.spawn<List<dynamic>>(_queryWorker, [
      practicePath,
      sql,
      receiver.sendPort,
    ]);
    final reply = await receiver.first.timeout(const Duration(seconds: 3));
    return Map<String, dynamic>.from(reply as Map);
  } on TimeoutException {
    return {
      'error': 'Query time limit exceeded (3 seconds). Simplify your SELECT.',
    };
  } finally {
    isolate?.kill(priority: Isolate.immediate);
    receiver.close();
  }
}

/// Offline service. Method names and return models intentionally match the
/// original API so story screens, portraits, hints, scoring UI survive the port.
class ApiService {
  static const bool publicMode = false;
  ApiService({String? baseUrl}); // Retains the original constructor API.

  Database? _content;
  Database? _progress;
  String? _practicePath;
  Future<void>? _initialization;

  Future<void> _ready() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    final support = await getApplicationSupportDirectory();
    await support.create(recursive: true);
    Future<String> install(String filename) async {
      final bytes = await rootBundle.load('assets/database/$filename');
      final data = bytes.buffer.asUint8List(
        bytes.offsetInBytes,
        bytes.lengthInBytes,
      );
      final target = File('${support.path}${Platform.pathSeparator}$filename');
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
    _practicePath = await install('practice.sqlite');
    _content = sqlite3.open(contentPath, mode: OpenMode.readOnly);
    final savePath = '${support.path}${Platform.pathSeparator}progress.sqlite';
    final isNew = !await File(savePath).exists();
    _progress = sqlite3.open(savePath);
    _progress!.execute('PRAGMA foreign_keys = ON');
    if (isNew) {
      try {
        final schema = await rootBundle.loadString(
          'assets/database/progress_schema.sql',
        );
        for (final statement in schema.split(';')) {
          if (statement.trim().isNotEmpty) _progress!.execute(statement);
        }
      } catch (_) {
        _progress!.close();
        _progress = null;
        await File(savePath).delete();
        rethrow;
      }
    }
    // Earlier local saves predate the photograph choice.
    if (!_progress!
        .select('PRAGMA table_info(players)')
        .any((row) => row['name'] == 'photo_face_up')) {
      _progress!.execute(
        'ALTER TABLE players ADD COLUMN photo_face_up INTEGER CHECK(photo_face_up IN (0, 1))',
      );
    }
  }

  Future<bool?> getPhotoChoice(int playerId) async {
    await _ready();
    final value = _progress!.select(
      'SELECT photo_face_up FROM players WHERE player_id = ?',
      [playerId],
    ).first['photo_face_up'];
    return value == null ? null : value == 1;
  }

  Future<void> savePhotoChoice(int playerId, bool faceUp) async {
    await _ready();
    _progress!.execute(
      'UPDATE players SET photo_face_up = ? WHERE player_id = ?',
      [faceUp ? 1 : 0, playerId],
    );
  }

  Future<ServerHealth> health() async {
    try {
      await _ready();
      return ServerHealth.ok;
    } catch (_) {
      return ServerHealth.databaseProblem;
    }
  }

  Future<int> ensureGuest() async {
    await _ready();
    return 1;
  }

  Future<Progress?> getProgress(int playerId) async {
    await _ready();
    final ps = _progress!;
    final players = ps.select(
      'SELECT display_name,avatar_choice FROM players WHERE player_id = ?',
      [playerId],
    );
    if (players.isEmpty) return null;
    final list = ps.select(
      'SELECT challenge_id,is_completed,solution_revealed,score '
      'FROM player_challenge_status WHERE player_id = ? ORDER BY challenge_id',
      [playerId],
    );
    return Progress(
      displayName: _asText(players.first['display_name']),
      avatarChoice: _asText(players.first['avatar_choice']),
      challenges: list
          .map(
            (row) => ChallengeProgress(
              challengeId: _number(row['challenge_id']),
              isCompleted: row['is_completed'] == 1,
              solutionRevealed: row['solution_revealed'] == 1,
              score: _number(row['score']),
            ),
          )
          .toList(),
    );
  }

  Future<void> restartCase(int playerId) async {
    await _ready();
    final db = _progress!;
    db.execute('BEGIN IMMEDIATE');
    try {
      db.execute(
        'UPDATE players SET photo_face_up = NULL WHERE player_id = ?',
        [playerId],
      );
      db.execute('DELETE FROM challenge_attempts WHERE player_id = ?', [
        playerId,
      ]);
      db.execute('DELETE FROM player_challenge_status WHERE player_id = ?', [
        playerId,
      ]);
      db.execute('DELETE FROM player_progress WHERE player_id = ?', [playerId]);
      db.execute('COMMIT');
    } catch (_) {
      db.execute('ROLLBACK');
      rethrow;
    }
  }

  Future<void> saveProfile(int playerId, String name, String avatar) async {
    await _ready();
    if (playerId != 1 || (avatar != 'boy' && avatar != 'girl')) {
      throw ApiException('Choose Gabo or Jodi.');
    }
    _progress!.execute(
      'UPDATE players SET display_name = ?, avatar_choice = ? WHERE player_id = 1',
      [avatar == 'girl' ? 'Jodi' : 'Gabo', avatar],
    );
  }

  Future<List<CourseChallenge>> getCourse() async {
    await _ready();
    final rows = _content!.select(
      'SELECT c.challenge_id,c.title,l.concept FROM challenges c '
      'JOIN lessons l ON c.lesson_id = l.lesson_id JOIN chapters h ON l.chapter_id = h.chapter_id '
      'WHERE h.is_published = 1 ORDER BY h.sort_order, l.sort_order, c.sort_order',
    );
    return rows
        .map(
          (r) => CourseChallenge(
            challengeId: _number(r['challenge_id']),
            title: _asText(r['title']),
            concept: _asText(r['concept']),
          ),
        )
        .toList();
  }

  Future<List<SchemaTable>> getSchema() async {
    await _ready();
    final db = sqlite3.open(_practicePath!, mode: OpenMode.readOnly);
    try {
      final tables = db.select(
        "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%' ORDER BY name",
      );
      final result = <SchemaTable>[];
      for (final row in tables) {
        final name = row['name'] as String;
        final columns = db.select('PRAGMA table_info("$name")');
        final keys = db.select('PRAGMA foreign_key_list("$name")');
        final refs = <String, String>{};
        for (final fk in keys) {
          refs[_asText(fk['from'])] = '${fk['table']}.${fk['to']}';
        }
        result.add(
          SchemaTable(
            name: name,
            columns: columns
                .map(
                  (col) => SchemaColumn(
                    name: _asText(col['name']),
                    type: _asText(col['type']),
                    isPrimaryKey: col['pk'] != 0,
                    references: refs[_asText(col['name'])],
                  ),
                )
                .toList(),
          ),
        );
      }
      return result;
    } finally {
      db.close();
    }
  }

  Map<String, dynamic> _challengeRow(int id) {
    final rows = _content!.select(
      'SELECT c.*,l.chapter_id,l.title AS lesson_title,l.concept,l.lesson_text,l.example_sql '
      'FROM challenges c JOIN lessons l ON c.lesson_id = l.lesson_id WHERE c.challenge_id = ?',
      [id],
    );
    if (rows.isEmpty) throw ApiException('Mission not found.', statusCode: 404);
    return Map<String, dynamic>.from(rows.first);
  }

  Map<String, dynamic> _status(int id, int maxScore) {
    final rows = _progress!.select(
      'SELECT * FROM player_challenge_status WHERE player_id = 1 AND challenge_id = ?',
      [id],
    );
    final row = rows.isNotEmpty ? rows.first : null;
    final attempts = row == null ? 0 : _number(row['attempts_used']);
    return {
      'attemptsUsed': attempts,
      'attemptsRemaining': _maxAttempts - attempts,
      'maxAttempts': _maxAttempts,
      'hintsUsed': row == null ? 0 : _number(row['hints_used']),
      'maxHints': _maxHints,
      'isCompleted': row != null && row['is_completed'] == 1,
      'solutionRevealed': row != null && row['solution_revealed'] == 1,
      'score': row == null ? 0 : _number(row['score']),
      'maxScore': maxScore,
    };
  }

  Future<ChallengeBundle> getChallenge(int challengeId, int playerId) async {
    await _ready();
    if (playerId != 1) throw ApiException('Unknown player.', statusCode: 404);
    final c = _challengeRow(challengeId);
    final st = _status(challengeId, _number(c['max_score']));
    return ChallengeBundle.fromJson({
      'challenge': {
        'challengeId': challengeId,
        'title': c['title'],
        'briefing': c['briefing'],
        'objective': c['objective'],
        'starterSql': c['starter_sql'],
        'lessonTitle': c['lesson_title'],
        'concept': c['concept'],
        'lessonText': c['lesson_text'],
        'exampleSql': c['example_sql'],
      },
      'status': st,
      'unlockedHints': [
        c['hint_1'],
        c['hint_2'],
      ].take(_number(st['hintsUsed'])).toList(),
      'scoreRule': _scoreRule,
    });
  }

  Future<HintResponse> useHint(int challengeId, int playerId) async {
    await _ready();
    if (playerId != 1) throw ApiException('Unknown player.', statusCode: 404);
    final c = _challengeRow(challengeId);
    final before = _status(challengeId, _number(c['max_score']));
    if (before['isCompleted'] == true)
      throw ApiException('Mission already completed.', statusCode: 409);
    if (_number(before['hintsUsed']) >= _maxHints)
      throw ApiException('No more hints.', statusCode: 400);
    _progress!.execute(
      'INSERT OR IGNORE INTO player_challenge_status (player_id,challenge_id) VALUES (1,?)',
      [challengeId],
    );
    _progress!.execute(
      'UPDATE player_challenge_status SET hints_used = hints_used + 1, '
      'updated_at = CURRENT_TIMESTAMP WHERE player_id = 1 AND challenge_id = ?',
      [challengeId],
    );
    final status = _status(challengeId, _number(c['max_score']));
    return HintResponse.fromJson({
      'hintText': _number(status['hintsUsed']) == 1 ? c['hint_1'] : c['hint_2'],
      'status': status,
    });
  }

  void _refreshChapter(int chapterId) {
    final rows = _content!.select(
      'SELECT c.challenge_id FROM challenges c JOIN lessons l '
      'ON l.lesson_id = c.lesson_id WHERE l.chapter_id = ?',
      [chapterId],
    );
    final ids = rows.map((r) => _number(r['challenge_id'])).toList();
    final saves = _progress!.select(
      'SELECT challenge_id, is_completed, score '
      'FROM player_challenge_status WHERE player_id = 1',
    );
    final relevant = saves
        .where((s) => ids.contains(_number(s['challenge_id'])))
        .toList();
    final done = relevant.where((r) => r['is_completed'] == 1).length;
    final points = relevant.fold<int>(0, (sum, r) => sum + _number(r['score']));
    final completed = done >= ids.length;
    _progress!.execute(
      'INSERT INTO player_progress '
      '(player_id,chapter_id,status,completed_challenges,total_score,completed_at) '
      'VALUES (1,?,?,?,?,?) ON CONFLICT(player_id,chapter_id) DO UPDATE SET '
      'status = excluded.status,completed_challenges = excluded.completed_challenges,'
      'total_score = excluded.total_score,completed_at = excluded.completed_at',
      [
        chapterId,
        completed ? 'completed' : 'in_progress',
        done,
        points,
        completed ? DateTime.now().toIso8601String() : null,
      ],
    );
  }

  Future<ExecuteResponse> execute(
    int challengeId,
    int playerId,
    String sql,
  ) async {
    await _ready();
    if (playerId != 1) throw ApiException('Unknown player.', statusCode: 404);
    final c = _challengeRow(challengeId);
    final maxScore = _number(c['max_score']);
    final before = _status(challengeId, maxScore);
    if (before['isCompleted'] == true)
      throw ApiException('Mission already finished.', statusCode: 409);
    final check = validateLearnerSql(sql);
    if (!check.ok) {
      return ExecuteResponse.fromJson({
        'outcome': 'rejected',
        'feedback': {
          'title': 'Not allowed',
          'message': check.message,
          'detail': '',
        },
        'result': null,
        'status': before,
        'solution': null,
      });
    }
    final evaluated = await _evaluate(_practicePath!, check.sql);
    final expected = Map<String, dynamic>.from(
      jsonDecode(c['expected_result_json'] as String) as Map,
    );
    var outcome = 'sql_error';
    Map<String, dynamic> feedback;
    Map<String, dynamic>? display;
    if (evaluated.containsKey('error')) {
      feedback = _sqlError(_asText(evaluated['error']));
    } else {
      final columns = (evaluated['columns'] as List).cast<String>();
      final rows = (evaluated['rows'] as List)
          .map((row) => List<dynamic>.from(row as List))
          .toList();
      final reason = _mismatch(columns, rows, expected);
      outcome = reason == null ? 'correct' : 'wrong_result';
      feedback = reason == null
          ? {
              'title': 'Tama! Mission accomplished',
              'message': 'Your query returned exactly the records we needed.',
              'detail': '',
            }
          : _comparisonFeedback(reason, expected, columns, rows.length);
      display = {
        'columns': columns,
        'rows': rows.take(_maxVisibleRows).toList(),
        'rowCount': rows.length,
        'truncated': rows.length > _maxVisibleRows,
      };
    }
    final progress = _progress!;
    progress.execute('BEGIN IMMEDIATE');
    try {
      progress.execute(
        'INSERT OR IGNORE INTO player_challenge_status (player_id,challenge_id) VALUES (1,?)',
        [challengeId],
      );
      final st = _status(challengeId, maxScore);
      if (st['isCompleted'] == true)
        throw ApiException('Mission already finished.', statusCode: 409);
      final wrongBefore = _number(st['attemptsUsed']);
      final attempts = wrongBefore + 1;
      final correct = outcome == 'correct';
      final revealed = !correct && attempts >= _maxAttempts;
      final completed = correct || revealed;
      final score = revealed
          ? (10 < maxScore ? 10 : maxScore)
          : (correct
                ? (maxScore - wrongBefore * 10 - _number(st['hintsUsed']) * 15)
                      .clamp(0, maxScore)
                      .toInt()
                : 0);
      progress.execute(
        'INSERT INTO challenge_attempts '
        '(player_id,challenge_id,submitted_sql,is_correct,attempt_number,hints_used,score_awarded) '
        'VALUES (1,?,?,?,?,?,?)',
        [
          challengeId,
          check.sql,
          correct ? 1 : 0,
          attempts,
          st['hintsUsed'],
          score,
        ],
      );
      progress.execute(
        'UPDATE player_challenge_status SET '
        'attempts_used = ?, is_completed = ?, solution_revealed = ?, score = ?, '
        'updated_at = CURRENT_TIMESTAMP WHERE player_id = 1 AND challenge_id = ?',
        [attempts, completed ? 1 : 0, revealed ? 1 : 0, score, challengeId],
      );
      _refreshChapter(_number(c['chapter_id']));
      progress.execute('COMMIT');
      if (revealed) {
        feedback = {
          'title': 'Out of attempts - here is the worked solution',
          'message':
              'You used all $_maxAttempts attempts. Read the solution and continue. You earn 10 points.',
          'detail': '',
        };
      }
      return ExecuteResponse.fromJson({
        'outcome': outcome,
        'feedback': feedback,
        'result': display,
        'status': _status(challengeId, maxScore),
        'solution': revealed
            ? {
                'sql': c['solution_sql'],
                'explanation': c['solution_explanation'],
              }
            : null,
      });
    } catch (_) {
      progress.execute('ROLLBACK');
      rethrow;
    }
  }
}
