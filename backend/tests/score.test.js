'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const s = require('../lib/score');

test('perfect run earns full score', () => assert.equal(s.calculateScore({ wrongAttempts: 0, hintsUsed: 0 }), 100));
test('wrong attempts and hints reduce score', () => {
  assert.equal(s.calculateScore({ wrongAttempts: 2, hintsUsed: 0 }), 80);
  assert.equal(s.calculateScore({ wrongAttempts: 0, hintsUsed: 2 }), 70);
  assert.equal(s.calculateScore({ wrongAttempts: 3, hintsUsed: 1 }), 55);
});
test('score never becomes negative', () => assert.equal(s.calculateScore({ wrongAttempts: 50, hintsUsed: 50 }), 0));
test('revealed solution gives the reduced fixed score', () => {
  assert.equal(s.calculateScore({ wrongAttempts: 5, hintsUsed: 2, solutionRevealed: true }), s.REVEALED_SCORE);
});
test('attempt limit triggers on the 5th failed attempt', () => {
  assert.equal(s.shouldRevealSolution(4), false);
  assert.equal(s.shouldRevealSolution(5), true);
});
