'use strict';
const { test } = require('node:test');
const assert = require('node:assert/strict');
const { validateSql } = require('../lib/sqlSafety');

test('curly quotes outside a string are rejected with a clear code and message', () => {
  for (const q of ["SELECT * FROM students WHERE city = \u2018Imus\u2019", "SELECT * FROM students WHERE city = \u201CImus\u201D"]) {
    const r = validateSql(q);
    assert.equal(r.ok, false);
    assert.equal(r.code, 'CURLY_QUOTES');
    assert.match(r.message, /straight quotes/);
    assert.match(r.message, /did not use up an attempt/);
  }
});

test('a curly apostrophe INSIDE a normal string is still allowed', () => {
  assert.equal(validateSql("SELECT * FROM students WHERE last_name = 'O\u2019Brien'").ok, true);
});

test('server/account information functions are rejected', () => {
  for (const f of ['USER()', 'CURRENT_USER()', 'SESSION_USER()', 'SYSTEM_USER()', 'VERSION()', 'DATABASE()', 'SCHEMA()', 'CONNECTION_ID()']) {
    const r = validateSql(`SELECT ${f}`);
    assert.equal(r.ok, false, f);
    assert.equal(r.code, 'FORBIDDEN', f);
  }
});

test('those words are still fine inside string literals and as part of longer names', () => {
  assert.equal(validateSql("SELECT * FROM students WHERE city = 'user'").ok, true);
  assert.equal(validateSql('SELECT student_id AS user_number FROM students').ok, true);
});

test('the three mission solutions and normal learner queries still pass', () => {
  for (const q of [
    'SELECT first_name, last_name, city FROM students',
    'SELECT first_name, last_name, year_level FROM students WHERE year_level = 3',
    "SELECT student_id, first_name, last_name FROM students WHERE last_name LIKE 'S%' ORDER BY last_name",
    'SELECT s.first_name, p.program_code FROM students s JOIN programs p ON p.program_id = s.program_id',
  ]) assert.equal(validateSql(q).ok, true, q);
});
