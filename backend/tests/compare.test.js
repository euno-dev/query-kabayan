'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const { compareResults } = require('../lib/compare');

const expectedUnordered = { columns: ['a', 'b'], ordered: false, rows: [[1, 'x'], [2, 'y'], [3, 'z']] };
const expectedOrdered = { ...expectedUnordered, ordered: true };

test('exact match', () => {
  assert.equal(compareResults({ columns: ['a', 'b'], rows: [[1, 'x'], [2, 'y'], [3, 'z']] }, expectedUnordered).match, true);
});
test('column names compare case-insensitively', () => {
  assert.equal(compareResults({ columns: ['A', 'B'], rows: [[1, 'x'], [2, 'y'], [3, 'z']] }, expectedUnordered).match, true);
});
test('valid but incorrect result does not match', () => {
  const r = compareResults({ columns: ['a', 'b'], rows: [[1, 'x'], [2, 'y'], [3, 'WRONG']] }, expectedUnordered);
  assert.deepEqual(r, { match: false, reason: 'ROWS' });
});
test('wrong columns / row count are reported', () => {
  assert.equal(compareResults({ columns: ['a'], rows: [[1]] }, expectedUnordered).reason, 'COLUMNS');
  assert.equal(compareResults({ columns: ['a', 'b'], rows: [[1, 'x']] }, expectedUnordered).reason, 'ROW_COUNT');
});
test('unordered comparison accepts any row order', () => {
  assert.equal(compareResults({ columns: ['a', 'b'], rows: [[3, 'z'], [1, 'x'], [2, 'y']] }, expectedUnordered).match, true);
});
test('ordered comparison respects row order', () => {
  const shuffled = { columns: ['a', 'b'], rows: [[3, 'z'], [1, 'x'], [2, 'y']] };
  assert.deepEqual(compareResults(shuffled, expectedOrdered), { match: false, reason: 'ORDER' });
  assert.equal(compareResults({ columns: ['a', 'b'], rows: [[1, 'x'], [2, 'y'], [3, 'z']] }, expectedOrdered).match, true);
});
test('numbers and numeric strings are treated alike; null stays null', () => {
  const exp = { columns: ['a'], ordered: false, rows: [[1], [null]] };
  assert.equal(compareResults({ columns: ['a'], rows: [['1'], [null]] }, exp).match, true);
});
