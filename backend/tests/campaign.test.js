'use strict';
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { validateSql } = require('../lib/sqlSafety');
const ROOT = path.join(__dirname, '..', '..');
const read = (p) => fs.readFileSync(path.join(ROOT, p), 'utf8');
const campaign = JSON.parse(read('tools/campaign_reference.json'));

test('campaign contains twenty distinct missions, each with an allowed SELECT solution', () => {
  assert.equal(campaign.length, 20);
  assert.equal(new Set(campaign.map((c) => c.title)).size, 20);
  for (const [i, mission] of campaign.entries()) {
    assert.ok(mission.title && mission.objective && mission.brief && mission.lesson);
    assert.ok(mission.h1 && mission.h2);
    assert.ok(validateSql(mission.solution).ok, `unsafe solution ${i + 1}: ${mission.solution}`);
  }
});

test('the SQL seed includes exactly twenty challenges and five chapters', () => {
  const seed = read('database/03_seed_app.sql');
  assert.equal([...seed.matchAll(/\(\d+,\s*\d+,\s*'Mission \d\d:/g)].length, 20);
  assert.match(seed, /INSERT INTO chapters/);
  assert.match(seed, /Mission 20: The Proposal Left Behind/);
});

test('story scenes 0..20 exist and contain no skip-story control', () => {
  const data = read('flutter_app/lib/story_data.dart');
  assert.equal([...data.matchAll(/^\s+\d+: \[/gm)].length, 21);
  for (let i = 0; i <= 20; i++) assert.ok(data.includes(`  ${i}: [`), `missing scene ${i}`);
  assert.ok(!read('flutter_app/lib/screens/story_screen.dart').includes('Skip story'));
});

test('support applications and notes are separate from the personal letter', () => {
  const schema = read('database/02_practice_schema.sql');
  assert.match(schema, /CREATE TABLE support_requests/);
  assert.match(schema, /CREATE TABLE case_notes/);
  assert.ok(!/CREATE TABLE (?:personal_letters|eli_letter)/.test(schema));
  const server = read('backend/server.js');
  assert.match(server, /dateStrings: true/);
});

test('profile API enforces Gabo and Jodi names, and home only shows retry for errors', () => {
  const server = read('backend/server.js');
  assert.match(server, /const name = avatar === 'girl' \? 'Jodi' : 'Gabo'/);
  const setup = read('flutter_app/lib/screens/setup_screen.dart');
  assert.ok(!setup.includes('TextField('), 'custom-name field must not reappear');
  const home = read('flutter_app/lib/screens/home_screen.dart');
  assert.match(home, /if \(_health == ServerHealth.offline \|\| _health == ServerHealth.databaseProblem\)/);
});
