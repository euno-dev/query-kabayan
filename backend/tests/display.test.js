'use strict';
const { test } = require('node:test');
const assert = require('node:assert/strict');
const { capCell, MAX_CELL_CHARS } = require('../lib/display');

test('short text, numbers and null pass through unchanged', () => {
  assert.equal(capCell('Maria'), 'Maria');
  assert.equal(capCell(3), 3);
  assert.equal(capCell(null), null);
  assert.equal(capCell(''), '');
});

test('text of exactly the limit is not cut; one more character is', () => {
  assert.equal(capCell('a'.repeat(MAX_CELL_CHARS)), 'a'.repeat(MAX_CELL_CHARS));
  const cut = capCell('a'.repeat(MAX_CELL_CHARS + 1));
  assert.ok(cut.startsWith('a'.repeat(MAX_CELL_CHARS)));
  assert.match(cut, /\[cut: 501 characters in total\]$/);
});

test('a 3 MB cell becomes a short message that states the real size', () => {
  const cut = capCell('x'.repeat(3000000));
  assert.ok(cut.length < MAX_CELL_CHARS + 60);
  assert.match(cut, /3000000 characters in total/);
});
