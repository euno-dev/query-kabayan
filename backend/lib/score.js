'use strict';
// Scoring is calculated ONLY on the backend.

const MAX_ATTEMPTS = 5;          // submissions that reach MySQL, per challenge
const MAX_HINTS = 2;
const WRONG_ATTEMPT_PENALTY = 10; // per wrong submission before the correct one
const HINT_PENALTY = 15;          // per hint used
const REVEALED_SCORE = 10;        // awarded when all attempts fail and the solution is shown

const SCORE_RULE =
  `Start at 100. -${WRONG_ATTEMPT_PENALTY} per wrong attempt, -${HINT_PENALTY} per hint. ` +
  `After ${MAX_ATTEMPTS} failed attempts the solution is shown and you earn ${REVEALED_SCORE} points.`;

function calculateScore({ wrongAttempts, hintsUsed, solutionRevealed = false, maxScore = 100 }) {
  if (solutionRevealed) return Math.min(REVEALED_SCORE, maxScore);
  const raw = maxScore - WRONG_ATTEMPT_PENALTY * wrongAttempts - HINT_PENALTY * hintsUsed;
  return Math.max(0, raw);
}

/** True when this (1-based) failed attempt is the last allowed one. */
function shouldRevealSolution(attemptNumber) {
  return attemptNumber >= MAX_ATTEMPTS;
}

module.exports = {
  MAX_ATTEMPTS, MAX_HINTS, WRONG_ATTEMPT_PENALTY, HINT_PENALTY, REVEALED_SCORE,
  SCORE_RULE, calculateScore, shouldRevealSolution,
};
