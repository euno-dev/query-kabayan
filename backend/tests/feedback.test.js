'use strict';
const { test } = require('node:test');
const assert = require('node:assert/strict');
const { describeMismatch } = require('../lib/feedback');

const expected = { columns: ['first_name'], rows: [['A'], ['B'], ['C']] };

test('row-count feedback states both counts and no longer assumes the mission uses WHERE', () => {
  const f = describeMismatch('ROW_COUNT', expected, { columns: ['first_name'], rows: [['A']] });
  assert.match(f.message, /Expected 3 row\(s\) but got 1/);
  assert.doesNotMatch(f.message, /WHERE/);
});

test('other mismatch reasons keep their own titles', () => {
  assert.match(describeMismatch('COLUMNS', expected, { columns: ['x'], rows: [] }).title, /columns/);
  assert.match(describeMismatch('ORDER', expected, { columns: ['first_name'], rows: [] }).title, /order/i);
});
