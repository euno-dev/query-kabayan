'use strict';
const {test} = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const root = path.join(__dirname, '../..');
const read = (name) => fs.readFileSync(path.join(root, name), 'utf8');

test('all 20 missions have an aftermath scene and a real SQL evidence entry', () => {
  const story = read('flutter_app/lib/story_data.dart');
  const cases = read('flutter_app/lib/case_file_data.dart');
  const scenes = [...story.matchAll(/^  (\d+): \[$/gm)].map(x => Number(x[1]));
  assert.deepEqual(scenes, Array.from({length:21},(_,i)=>i));
  assert.equal((cases.match(/CaseEvidence\('/g)||[]).length,20);
  assert.ok((story.match(/StoryBeat\("/g)||[]).length >= 285);
  assert.ok((story.match(/StoryChoice\("/g)||[]).length >= 10);
  assert.match(story,/final administrative entry|draft proposal/i);
  assert.match(story,/pumanaw na si Eli/);
});

test('the Flutter story player uses fixed names, expressions, recaps, and readable choices', () => {
  const ui = read('flutter_app/lib/screens/story_screen.dart');
  const main = read('flutter_app/lib/main.dart');
  assert.match(ui,/StagedPortrait\(/);
  assert.match(ui,/expression: active \? _beat\.mood/);
  assert.match(ui,/StoryChoice/);
  assert.match(ui,/_startTyping/);
  assert.match(ui,/widget\.recap/);
  assert.match(main,/recap: _resumeRecap/);
  assert.doesNotMatch(ui,/SKIP STORY|Skip Story|skipStory/);
  assert.match(ui,/speakerName/);
});

test('all evidence acknowledges the limitations of database findings', () => {
  const cases = read('flutter_app/lib/case_file_data.dart');
  assert.equal((cases.match(/CaseEvidence\('/g)||[]).length,20);
  assert.match(cases,/The private letter and news of Eli’s death are revealed by people, not SQL/);
  const mission = read('flutter_app/lib/screens/mission_screen.dart');
  assert.match(mission,/WHAT THIS DOES NOT PROVE/);
  assert.match(mission,/CASE EVIDENCE UNLOCKED/);
});
