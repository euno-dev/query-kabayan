'use strict';
// Beginner-friendly feedback messages.

function explainMysqlError(err) {
  const detail = String(err.sqlMessage || err.message || '').slice(0, 300);
  switch (err.errno) {
    case 1064:
      return { title: 'Syntax error', message: 'MySQL could not read your query. Check spelling, commas between columns, quotes, and the order SELECT ... FROM ... WHERE ...', detail };
    case 1054:
      return { title: 'Unknown column', message: 'One of the column names does not exist. Open the schema viewer and check the spelling.', detail };
    case 1146:
      return { title: 'Unknown table', message: 'That table does not exist in the practice database. Check the schema viewer for table names.', detail };
    case 1052:
      return { title: 'Ambiguous column', message: 'A column name exists in more than one table. Put the table name in front, like students.city.', detail };
    case 1142: case 1143: case 1044: case 1045:
      return { title: 'Not allowed', message: 'You can only read the practice tables with SELECT.', detail: '' };
    case 3024: case 1317:
      return { title: 'Query took too long', message: 'Your query ran longer than the time limit. Simplify it.', detail: '' };
    default:
      return { title: 'Database error', message: 'MySQL could not run your query. Read the message below for clues.', detail };
  }
}

function describeMismatch(reason, expected, actual) {
  switch (reason) {
    case 'COLUMNS':
      return {
        title: 'Your query ran, but the columns are different',
        message: `Expected columns: ${expected.columns.join(', ')}. Your query returned: ${actual.columns.join(', ') || '(none)'}. Pick exactly the requested columns, in that order.`,
      };
    case 'ROW_COUNT':
      return {
        title: 'Your query ran, but the number of rows is different',
        message: `Expected ${expected.rows.length} row(s) but got ${actual.rows.length}. Re-read the objective: which records should be included? A condition may be missing, too strict, or too loose.`,
      };
    case 'ORDER':
      return {
        title: 'Right rows, wrong order',
        message: 'You found the correct rows, but this mission needs them sorted. Check your ORDER BY.',
      };
    default:
      return {
        title: 'Your query ran, but the rows are not the ones we need',
        message: 'The columns look right, but some rows differ. Re-read the objective and check your condition or pattern.',
      };
  }
}

module.exports = { explainMysqlError, describeMismatch };
