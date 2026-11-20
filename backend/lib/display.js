'use strict';
// Limits what is SENT to the browser. Grading (compare.js) always uses the full, uncut values.
const MAX_CELL_CHARS = 500;

function capCell(v) {
  if (typeof v === 'string' && v.length > MAX_CELL_CHARS) {
    return `${v.slice(0, MAX_CELL_CHARS)}... [cut: ${v.length} characters in total]`;
  }
  return v;
}

module.exports = { capCell, MAX_CELL_CHARS };
