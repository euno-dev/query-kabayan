import { DatabaseSync } from 'node:sqlite';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import assert from 'node:assert/strict';
import { grade, validate } from '../src/grading.js';
import { stageStory } from '../src/storyStage.js';

const asset = name => fileURLToPath(new URL('../assets/database/' + name, import.meta.url));
const content = new DatabaseSync(asset('content.sqlite'), {readOnly: true});
const practice = new DatabaseSync(asset('practice.sqlite'), {readOnly: true});
practice.exec('PRAGMA trusted_schema=OFF');
const missions = content.prepare('SELECT challenge_id, solution_sql, expected_result_json FROM challenges').all();
assert.equal(missions.length, 20);
for (const mission of missions) {
  const sql = validate(mission.solution_sql);
  const statement = practice.prepare('SELECT * FROM (' + sql + ') LIMIT 501');
  const columns = statement.columns().map(column => column.name);
  const rows = statement.all().map(row => columns.map(column => row[column]));
  assert.equal(grade(columns, rows, JSON.parse(mission.expected_result_json)), null,
    'Solution for mission ' + mission.challenge_id);
}
const story = JSON.parse(readFileSync(new URL('../src/story.json', import.meta.url)));
assert.equal(Object.keys(story.chapters).length, 21);
assert.equal(story.evidence.length, 20);
assert.ok(Object.values(story.chapters).every(chapter => chapter.length > 0));
for (const avatar of ['boy', 'girl']) {
  for (const [chapter, beats] of Object.entries(story.chapters)) {
    beats.forEach((beat, index) => {
      const stage = stageStory(beats, index, avatar, Number(chapter), false);
      const popups = stage.slots.filter(Boolean);
      assert.ok(popups.length <= 2 && (!stage.art || !popups.length));
      if (stage.active) assert.ok(popups.includes(stage.active) || stage.illustrated[stage.active],
        `Missing active speaker in chapter ${chapter}, beat ${index}, avatar ${avatar}`);
      if (beat.who === 'e') assert.equal(stage.art, 'eli_reflection');
    });
  }
}
assert.equal(validate('SELECT "two;three";'), 'SELECT "two;three"');
assert.throws(() => validate('SELECT 1; SELECT 2'));
assert.throws(() => validate('SELECT name FROM sqlite_schema'));
console.log('All 20 bundled SQL solutions, campaign chapters and evidence entries verified.');
