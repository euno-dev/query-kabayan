'use strict';
// Compares the learner's actual result with the expected result.
// expected = { columns: [...], rows: [[...]], ordered: boolean }

function norm(cell) {
  if (cell === null || cell === undefined) return null;
  if (cell instanceof Date) return cell.toISOString();
  return String(cell);
}
function normRows(rows) { return rows.map((r) => r.map(norm)); }
function key(row) { return JSON.stringify(row); }

/** Returns { match, reason } where reason is null | 'COLUMNS' | 'ROW_COUNT' | 'ROWS' | 'ORDER'. */
function compareResults(actual, expected) {
  const aCols = actual.columns.map((c) => String(c).toLowerCase());
  const eCols = expected.columns.map((c) => String(c).toLowerCase());
  if (aCols.length !== eCols.length || aCols.some((c, i) => c !== eCols[i])) {
    return { match: false, reason: 'COLUMNS' };
  }
  const aRows = normRows(actual.rows);
  const eRows = normRows(expected.rows);
  if (aRows.length !== eRows.length) return { match: false, reason: 'ROW_COUNT' };

  const aSorted = aRows.map(key).sort();
  const eSorted = eRows.map(key).sort();
  const sameSet = aSorted.every((k, i) => k === eSorted[i]);
  if (!sameSet) return { match: false, reason: 'ROWS' };

  if (expected.ordered) {
    const sameOrder = aRows.every((r, i) => key(r) === key(eRows[i]));
    if (!sameOrder) return { match: false, reason: 'ORDER' };
  }
  return { match: true, reason: null };
}

module.exports = { compareResults };
