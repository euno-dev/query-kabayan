'use strict';
// Static regression guards for setup/demo-critical configuration. No MySQL, no network.
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { listTestFiles } = require('../scripts/run-unit-tests');

const ROOT = path.join(__dirname, '..', '..');
const read = (...p) => fs.readFileSync(path.join(ROOT, ...p), 'utf8');
const pkg = JSON.parse(read('backend', 'package.json'));

test('npm test runs only the unit-test runner; smoke test is a separate script', () => {
  assert.equal(pkg.scripts.test, 'node scripts/run-unit-tests.js');
  assert.equal(pkg.scripts['test:e2e'], 'node scripts/smoke_test.js');
  assert.ok(!/smoke/i.test(pkg.scripts.test), 'npm test must not reference the smoke test');
});

test('unit-test runner finds backend/tests/*.test.js and never the smoke test', () => {
  const files = listTestFiles().map((f) => path.basename(f));
  for (const expected of ['compare.test.js', 'score.test.js', 'sqlSafety.test.js', 'projectConfig.test.js', 'serverBinding.test.js']) {
    assert.ok(files.includes(expected), `runner should include ${expected}, got ${files.join(', ')}`);
  }
  assert.ok(files.every((f) => f.endsWith('.test.js')));
  assert.ok(!files.some((f) => /smoke/i.test(f)));
  assert.ok(fs.existsSync(path.join(ROOT, 'backend', 'scripts', 'smoke_test.js')), 'smoke_test.js must still exist for test:e2e');
});

test('unit tests are independent of MySQL (no test file loads the mysql2 driver)', () => {
  for (const f of listTestFiles()) {
    const src = fs.readFileSync(f, 'utf8');
    assert.ok(!/require\(['"]mysql2/.test(src), `${path.basename(f)} must not require mysql2`);
  }
});

test('reset script disables safe-updates before its first DELETE (Workbench default would reject it)', () => {
  const sql = read('database', '05_reset_demo.sql');
  const safe = sql.search(/SET\s+SQL_SAFE_UPDATES\s*=\s*0\s*;/i);
  const firstDelete = sql.search(/DELETE\s+FROM/i);
  assert.ok(safe >= 0, 'SET SQL_SAFE_UPDATES = 0 is missing');
  assert.ok(firstDelete > safe, 'SET SQL_SAFE_UPDATES = 0 must come before the first DELETE');
});

test('API address defaults agree: smoke test and Flutter client use 127.0.0.1:3000 (server binds loopback)', () => {
  assert.match(read('backend', 'scripts', 'smoke_test.js'), /API_BASE_URL \|\| 'http:\/\/127\.0\.0\.1:3000'/);
  assert.match(read('flutter_app', 'lib', 'api_service.dart'), /defaultValue: 'http:\/\/127\.0\.0\.1:3000'/);
});

test('schema scripts 01 and 02 drop every table they create, so they can be re-run', () => {
  for (const file of ['01_app_schema.sql', '02_practice_schema.sql']) {
    const sql = read('database', file);
    const created = [...sql.matchAll(/CREATE TABLE\s+(\w+)/gi)].map((m) => m[1]);
    const dropLine = (sql.match(/DROP TABLE IF EXISTS\s+([^;]+);/i) || [])[1] || '';
    const dropped = dropLine.split(',').map((s) => s.trim());
    assert.ok(created.length > 0, `${file}: no CREATE TABLE found`);
    for (const t of created) assert.ok(dropped.includes(t), `${file}: ${t} is created but not dropped first`);
    assert.ok(sql.search(/DROP TABLE IF EXISTS/i) < sql.search(/CREATE TABLE/i), `${file}: DROP must come before the first CREATE`);
  }
});

test('long cells are cut only in the response; grading receives the uncut rows', () => {
  const src = read('backend', 'server.js');
  assert.match(src, /compareResults\(actual, expected\)/, 'grading must use the uncut result');
  assert.match(src, /actual\.rows\.slice\(0, MAX_ROWS\)\.map\(\(r\) => r\.map\(capCell\)\)/, 'response rows must go through capCell');
});

test('Flutter blocks a second HINT request while one is in flight', () => {
  const src = read('flutter_app', 'lib', 'screens', 'mission_screen.dart');
  assert.match(src, /if \(_hinting\) return;/);
  assert.match(src, /finally \{\s*_hinting = false;/);
});

test('server loads .env from its own folder, not from whatever folder it is started in', () => {
  assert.match(read('backend', 'server.js'), /dotenv'\)\.config\(\{ path: require\('path'\)\.join\(__dirname, '\.env'\) \}\)/);
});

test('the SQL editor stays focusable while a query runs (readOnly, not disabled)', () => {
  const src = read('flutter_app', 'lib', 'screens', 'mission_screen.dart');
  assert.match(src, /enabled: !done,/);
  assert.match(src, /readOnly: _running/);
});

test('git ignores locally edited password scripts', () => {
  assert.match(read('.gitignore'), /^database\/\*\.local\.sql$/m);
});

test('the Flutter client check tool exists and refuses to run over existing progress', () => {
  const src = read('flutter_app', 'tool', 'api_check.dart');
  assert.match(src, /package:query_kabayan\/api_service\.dart/);
  assert.match(src, /already has saved progress/);
  assert.match(src, /05_reset_demo\.sql/);
});
