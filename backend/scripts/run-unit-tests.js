'use strict';
// Runs ONLY the unit tests in backend/tests/. It needs no MySQL and no running backend.
// (A bare `node --test` also auto-discovers scripts/smoke_test.js, which is why this runner exists.
//  Passing a directory to `node --test` fails on Node 22, so we list the files explicitly.)
const fs = require('node:fs');
const path = require('node:path');
const { spawnSync } = require('node:child_process');

const TESTS_DIR = path.join(__dirname, '..', 'tests');

function listTestFiles(dir = TESTS_DIR) {
  return fs.readdirSync(dir).filter((f) => f.endsWith('.test.js')).sort().map((f) => path.join(dir, f));
}

if (require.main === module) {
  const files = listTestFiles();
  if (files.length === 0) {
    console.error('No unit test files found in', TESTS_DIR);
    process.exit(1);
  }
  const result = spawnSync(process.execPath, ['--test', ...files], { stdio: 'inherit' });
  process.exit(result.status === null ? 1 : result.status);
}

module.exports = { listTestFiles };
