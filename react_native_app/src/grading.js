const blocked = /\b(INSERT|UPDATE|DELETE|DROP|CREATE|ALTER|TRUNCATE|RENAME|GRANT|REVOKE|CALL|EXECUTE|PREPARE|DEALLOCATE|LOAD|LOAD_FILE|INTO|OUTFILE|DUMPFILE|SLEEP|BENCHMARK|GET_LOCK|RELEASE_LOCK|LOCK|SHUTDOWN|KILL|SET|USE|SHOW|DESCRIBE|EXPLAIN|PRAGMA|ATTACH|DETACH|VACUUM|REINDEX|ANALYZE|INFORMATION_SCHEMA|PERFORMANCE_SCHEMA|MYSQL|SYS|SQL_GAME_APP|SQLITE_MASTER|SQLITE_SCHEMA|SQLITE_TEMP_MASTER|SQLITE_SEQUENCE|LOAD_EXTENSION|RANDOMBLOB|ZEROBLOB|GROUP_CONCAT|JSON_GROUP_ARRAY|USER|CURRENT_USER|SESSION_USER|SYSTEM_USER|VERSION|DATABASE|SCHEMA|CONNECTION_ID|RECURSIVE)\b/i;

export function validate(input) {
  const sql = input.trim();
  if (!sql) throw Error('Your query is empty. Type SELECT first.');
  if (sql.length > 1000) throw Error('Your query is too long (max 1000 characters).');
  const masked = sql.replace(/'(?:[^']|'')*'|"(?:[^"]|"")*"/g, value => ' '.repeat(value.length));
  if (/['"]/.test(masked)) throw Error('A SQL quote was opened but never closed.');
  if (/[‘’“”]/.test(masked)) throw Error('Use straight quotation marks, not curly quotes.');
  if (/--|\/\*|#/.test(masked)) throw Error('SQL comments are not allowed in this game.');
  if (!/^SELECT\b/i.test(masked)) throw Error('Only SELECT statements are allowed.');
  const statement = masked.replace(/;\s*$/, '');
  if (statement.includes(';') || /\x00/.test(statement)) throw Error('Only one SELECT statement is allowed.');
  if (statement.includes('@')) throw Error('SQL variables are not allowed.');
  const keyword = statement.match(blocked);
  if (keyword) throw Error(`The word "${keyword[0].toUpperCase()}" is not allowed in this game.`);
  return sql.replace(/;\s*$/, '');
}

export function grade(columns, rows, expected) {
  const normalized = names => JSON.stringify(names.map(name => String(name).toLowerCase()));
  if (normalized(columns) !== normalized(expected.columns)) return {
    title: 'Your query ran, but the columns are different',
    message: `Expected columns: ${expected.columns.join(', ')}. Your query returned: ${columns.join(', ')}. Pick the requested columns in order.`,
  };
  if (rows.length !== expected.rows.length) return {
    title: 'Your query ran, but the number of rows is different',
    message: `Expected ${expected.rows.length} row(s), got ${rows.length}. Check WHERE and JOIN.`,
  };
  const keys = data => data.map(row => JSON.stringify(row.map(value => value == null ? null : String(value))));
  const actualKeys = keys(rows);
  const expectedKeys = keys(expected.rows);
  if (JSON.stringify([...actualKeys].sort()) !== JSON.stringify([...expectedKeys].sort())) return {
    title: 'Your query ran, but the rows differ',
    message: 'Check the mission conditions and compare the returned records.',
  };
  if (expected.ordered && JSON.stringify(actualKeys) !== JSON.stringify(expectedKeys)) return {
    title: 'Right rows, wrong order', message: 'Try adding or correcting ORDER BY.',
  };
  return null;
}
