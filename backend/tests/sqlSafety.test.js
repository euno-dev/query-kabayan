'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const { validateSql, MAX_SQL_LENGTH } = require('../lib/sqlSafety');

test('empty SQL is rejected', () => {
  for (const s of ['', '   ', '\n\t', null, undefined, 42]) assert.equal(validateSql(s).code, 'EMPTY');
});
test('valid SELECT passes; one trailing semicolon is removed', () => {
  assert.deepEqual(validateSql('SELECT * FROM students;'), { ok: true, sql: 'SELECT * FROM students' });
  assert.equal(validateSql('  select first_name\nfrom students  ').ok, true);
});
test('non-SELECT statements are rejected', () => {
  for (const s of ['DROP TABLE students', 'INSERT INTO students VALUES (1)', 'UPDATE students SET city=\'x\'',
    'DELETE FROM students', 'CREATE TABLE t (a INT)', 'SHOW TABLES', 'USE sql_game_app', 'SET @a = 1']) {
    assert.equal(validateSql(s).ok, false, s);
  }
});
test('multiple statements are rejected', () => {
  assert.equal(validateSql('SELECT 1; SELECT 2').code, 'MULTIPLE_STATEMENTS');
  assert.equal(validateSql('SELECT 1;; ').code, 'MULTIPLE_STATEMENTS');
  assert.equal(validateSql('SELECT 1; DROP TABLE students;').code, 'MULTIPLE_STATEMENTS');
});
test('semicolon inside a string is fine', () => {
  assert.equal(validateSql("SELECT * FROM students WHERE city = 'a;b'").ok, true);
});
test('dangerous functions and files are rejected', () => {
  for (const s of ['SELECT SLEEP(10)', 'SELECT BENCHMARK(1000000, MD5(1))', "SELECT LOAD_FILE('/etc/passwd')",
    "SELECT * FROM students INTO OUTFILE 'x.txt'", 'SELECT GET_LOCK(\'a\', 5)', 'SELECT * FROM students FOR UPDATE',
    'SELECT @@version', 'SELECT * FROM information_schema.tables', 'SELECT * FROM mysql.user',
    'SELECT * FROM sql_game_app.players', 'SELECT * FROM `sql_game_app`.`players`']) {
    assert.equal(validateSql(s).ok, false, s);
  }
});
test('forbidden words inside string literals are allowed', () => {
  assert.equal(validateSql("SELECT * FROM students WHERE last_name LIKE '%drop%'").ok, true);
  assert.equal(validateSql("SELECT first_name FROM students WHERE city = 'update'").ok, true);
});
test('REPLACE() string function is allowed', () => {
  assert.equal(validateSql("SELECT REPLACE(city, 'a', 'b') FROM students").ok, true);
});
test('comments are rejected', () => {
  for (const s of ['SELECT 1 -- hi', 'SELECT 1 # hi', 'SELECT /* x */ 1', 'SELECT /*! SLEEP(5) */ 1']) {
    assert.equal(validateSql(s).code, 'COMMENT', s);
  }
});
test('unterminated quote is rejected', () => {
  assert.equal(validateSql("SELECT * FROM students WHERE city = 'Imus").ok, false);
});
test('query length limit is enforced', () => {
  const long = 'SELECT ' + 'a,'.repeat(MAX_SQL_LENGTH) + 'b FROM students';
  assert.equal(validateSql(long).code, 'TOO_LONG');
});
