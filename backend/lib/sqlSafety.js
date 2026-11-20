'use strict';
// Backend validation of learner SQL. This is a first line of defence; the real
// protection is the SELECT-only practice MySQL user (see database/00_*.sql).

const MAX_SQL_LENGTH = 1000;

const FORBIDDEN_WORDS = [
  'INSERT', 'UPDATE', 'DELETE', 'DROP', 'CREATE', 'ALTER', 'TRUNCATE', 'RENAME',
  'GRANT', 'REVOKE', 'CALL', 'EXECUTE', 'PREPARE', 'DEALLOCATE', 'HANDLER',
  'LOAD', 'LOAD_FILE', 'INTO', 'OUTFILE', 'DUMPFILE',
  'SLEEP', 'BENCHMARK', 'GET_LOCK', 'RELEASE_LOCK', 'LOCK',
  'SHUTDOWN', 'KILL', 'SET', 'USE', 'SHOW', 'DESCRIBE', 'EXPLAIN',
  'INFORMATION_SCHEMA', 'PERFORMANCE_SCHEMA', 'MYSQL', 'SYS', 'SQL_GAME_APP',
  // Server/account details are not needed for any mission.
  'USER', 'CURRENT_USER', 'SESSION_USER', 'SYSTEM_USER', 'VERSION', 'DATABASE', 'SCHEMA', 'CONNECTION_ID',
];
const FORBIDDEN_RE = new RegExp('\\b(' + FORBIDDEN_WORDS.join('|') + ')\\b', 'i');

/**
 * Walk the SQL once. String literals ('..' and "..") are blanked out so words
 * inside them are not mistaken for keywords. Returns the blanked text, the
 * positions of ';' outside strings, and whether a comment was seen.
 */
function scan(sql) {
  let out = '';
  const semicolons = [];
  let hasComment = false;
  let i = 0;
  while (i < sql.length) {
    const ch = sql[i];
    if (ch === "'" || ch === '"') {
      const quote = ch;
      out += quote;
      i += 1;
      let closed = false;
      while (i < sql.length) {
        if (sql[i] === '\\') { out += '  '; i += 2; continue; }
        if (sql[i] === quote) {
          if (sql[i + 1] === quote) { out += '  '; i += 2; continue; }
          closed = true;
          break;
        }
        out += ' ';
        i += 1;
      }
      if (!closed) return { unterminated: true };
      out += quote;
      i += 1;
      continue;
    }
    if (ch === '`') {
      // Backtick identifiers are kept visible so `sql_game_app` is still caught.
      const end = sql.indexOf('`', i + 1);
      if (end === -1) return { unterminated: true };
      out += sql.slice(i, end + 1);
      i = end + 1;
      continue;
    }
    if (ch === '#' || (ch === '-' && sql[i + 1] === '-') || (ch === '/' && sql[i + 1] === '*')) {
      hasComment = true;
    }
    if (ch === ';') semicolons.push(out.length);
    out += ch;
    i += 1;
  }
  return { blanked: out, semicolons, hasComment };
}

/** Returns { ok: true, sql } or { ok: false, code, message }. */
function validateSql(input) {
  if (typeof input !== 'string' || input.trim() === '') {
    return { ok: false, code: 'EMPTY', message: 'Your query is empty. Type a SELECT statement first.' };
  }
  const trimmed = input.trim();
  if (trimmed.length > MAX_SQL_LENGTH) {
    return { ok: false, code: 'TOO_LONG', message: `Your query is too long (max ${MAX_SQL_LENGTH} characters).` };
  }
  const scanned = scan(trimmed);
  if (scanned.unterminated) {
    return { ok: false, code: 'SYNTAX_QUOTE', message: 'A quote (\' " or `) was opened but never closed.' };
  }
  if (scanned.hasComment) {
    return { ok: false, code: 'COMMENT', message: 'Comments (--, #, /* */) are not allowed in this game. Remove them and try again.' };
  }

  // Curly quotes (from Word, Docs, chat apps, slides) look like quotes but MySQL reads them as text/identifiers.
  // Checked outside string literals only, so a name like 'O’Brien' inside normal quotes still works.
  if (/[\u2018\u2019\u201A\u201B\u201C\u201D\u201E\u201F]/.test(scanned.blanked)) {
    return { ok: false, code: 'CURLY_QUOTES', message: 'Your query has curly quotes (‘ ’ “ ”), usually from pasting out of Word or a web page. Retype them as plain straight quotes: \' or ". This did not use up an attempt.' };
  }

  let blanked = scanned.blanked;
  let cleaned = trimmed;
  const semis = scanned.semicolons;
  if (semis.length > 0) {
    const onlyTrailing = semis.length === 1 && blanked.trimEnd().length - 1 === semis[0];
    if (!onlyTrailing) {
      return { ok: false, code: 'MULTIPLE_STATEMENTS', message: 'Only one statement at a time. Remove the extra semicolon(s) and extra statements.' };
    }
    cleaned = trimmed.slice(0, trimmed.lastIndexOf(';')).trimEnd();
    blanked = blanked.slice(0, blanked.lastIndexOf(';'));
  }

  if (!/^\s*SELECT\b/i.test(blanked)) {
    return { ok: false, code: 'NOT_SELECT', message: 'Only SELECT statements are allowed in this game. Start your query with SELECT.' };
  }
  if (blanked.includes('@')) {
    return { ok: false, code: 'FORBIDDEN', message: 'Variables (@) are not allowed in this game.' };
  }
  const bad = blanked.match(FORBIDDEN_RE);
  if (bad) {
    return { ok: false, code: 'FORBIDDEN', message: `The word "${bad[1].toUpperCase()}" is not allowed in this game. Use a plain SELECT on the practice tables.` };
  }
  return { ok: true, sql: cleaned };
}

module.exports = { validateSql, MAX_SQL_LENGTH };
