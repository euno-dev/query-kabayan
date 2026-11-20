/// A first-line, learner-friendly single-SELECT gate.
/// It is *not* a substitute for SQLite's read-only database handle.
class SqlCheck {
  const SqlCheck(this.ok, this.sql, this.message);
  final bool ok;
  final String sql;
  final String message;
}

const _forbidden = <String>[
  'INSERT', 'UPDATE', 'DELETE', 'DROP', 'CREATE', 'ALTER', 'TRUNCATE',
  'RENAME', 'GRANT', 'REVOKE', 'CALL', 'EXECUTE', 'PREPARE', 'DEALLOCATE',
  'LOAD', 'LOAD_FILE', 'INTO', 'OUTFILE', 'DUMPFILE', 'SLEEP', 'BENCHMARK',
  'GET_LOCK', 'RELEASE_LOCK', 'LOCK', 'SHUTDOWN', 'KILL', 'SET', 'USE',
  'SHOW', 'DESCRIBE', 'EXPLAIN', 'PRAGMA', 'ATTACH', 'DETACH', 'VACUUM',
  'REINDEX', 'ANALYZE', 'INFORMATION_SCHEMA', 'PERFORMANCE_SCHEMA',
  'MYSQL', 'SYS', 'SQL_GAME_APP', 'SQLITE_MASTER', 'SQLITE_SCHEMA',
  'SQLITE_TEMP_MASTER', 'SQLITE_SEQUENCE', 'LOAD_EXTENSION',
  'RANDOMBLOB', 'ZEROBLOB', 'GROUP_CONCAT', 'JSON_GROUP_ARRAY',
  'USER', 'CURRENT_USER', 'SESSION_USER', 'SYSTEM_USER', 'VERSION',
  'DATABASE', 'SCHEMA', 'CONNECTION_ID', 'RECURSIVE',
];
final _forbiddenPattern = RegExp('\\b(${_forbidden.join('|')})\\b', caseSensitive: false);

/// Quotes are blanked while inspecting control characters and SQL keywords.
SqlCheck validateLearnerSql(String input) {
  final original = input.trim();
  if (original.isEmpty) {
    return const SqlCheck(false, '', 'Your query is empty. Type SELECT first.');
  }
  if (original.length > 1000) {
    return const SqlCheck(false, '', 'Your query is too long (max 1000 characters).');
  }
  final out = StringBuffer();
  final semicolons = <int>[];
  var hasComment = false;
  var pos = 0;
  while (pos < original.length) {
    final ch = original[pos];
    if (ch == "'" || ch == '"' || ch == '`') {
      final quote = ch;
      out.write(ch);
      pos++;
      var closed = false;
      while (pos < original.length) {
        if (quote != '`' && original[pos].codeUnitAt(0) == 92 && pos + 1 < original.length) {
          out.write('  ');
          pos += 2;
          continue;
        }
        if (original[pos] == quote) {
          if (pos + 1 < original.length && original[pos + 1] == quote) {
            out.write('  ');
            pos += 2;
            continue;
          }
          closed = true;
          break;
        }
        out.write(' ');
        pos++;
      }
      if (!closed) {
        return const SqlCheck(false, '', 'A SQL quote was opened but never closed.');
      }
      out.write(quote);
      pos++;
      continue;
    }
    if (ch == '#' || (ch == '-' && pos + 1 < original.length && original[pos + 1] == '-') ||
        (ch == '/' && pos + 1 < original.length && original[pos + 1] == '*')) {
      hasComment = true;
    }
    if (ch == ';') semicolons.add(out.length);
    out.write(ch);
    pos++;
  }
  if (hasComment) {
    return const SqlCheck(false, '', 'SQL comments are not allowed in this game.');
  }
  var blanked = out.toString();
  if (RegExp('[\u2018\u2019\u201C\u201D]').hasMatch(blanked)) {
    return const SqlCheck(false, '', 'Use straight quotation marks, not curly quotes.');
  }
  var cleaned = original;
  if (semicolons.isNotEmpty) {
    if (semicolons.length != 1 || semicolons.single != blanked.trimRight().length - 1) {
      return const SqlCheck(false, '', 'Only one SELECT statement is allowed.');
    }
    cleaned = original.substring(0, original.lastIndexOf(';')).trimRight();
    blanked = blanked.substring(0, blanked.lastIndexOf(';'));
  }
  if (!RegExp(r'^\s*SELECT\b', caseSensitive: false).hasMatch(blanked)) {
    return const SqlCheck(false, '', 'Only SELECT statements are allowed.');
  }
  if (blanked.contains('@')) {
    return const SqlCheck(false, '', 'SQL variables are not allowed.');
  }
  final bad = _forbiddenPattern.firstMatch(blanked);
  if (bad != null) {
    return SqlCheck(false, '', 'The word "${bad.group(1)!.toUpperCase()}" is not allowed in this game.');
  }
  return SqlCheck(true, cleaned, '');
}
