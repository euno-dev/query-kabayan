'use strict';
const {test} = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const ROOT = path.resolve(__dirname, '../..');
const text = p => fs.readFileSync(path.join(ROOT,p),'utf8');

test('stage portraits are exported as real image files and registered for Flutter', () => {
  const pubspec = text('flutter_app/pubspec.yaml');
  const stage = text('flutter_app/lib/widgets/staged_portrait.dart');
  assert.match(pubspec,/assets\/art\/staged\//);
  assert.match(stage,/BoxFit\.contain/);
  assert.match(stage,/Alignment\.bottomCenter/);
  for(const name of ['gabo_happy', 'jodi_happy', 'gabo_neutral', 'jodi_neutral',
                     'liza_neutral', 'liza_worried', 'miguel_neutral']) {
    const full=path.join(ROOT,`flutter_app/assets/art/staged/${name}.png`);
    assert.ok(fs.existsSync(full),`Missing ${name}`);
    assert.ok(fs.statSync(full).size>1000,`Empty ${name}`);
  }
});

test('story uses a smaller centered dialogue panel and full-height portrait stage', () => {
  const story = text('flutter_app/lib/screens/story_screen.dart');
  assert.match(story,/height: 600, width: 510/);
  assert.match(story,/panelHeight = beat\.choices\.isNotEmpty \? 252\.0 : 176\.0/);
  assert.match(story,/bottom: 14, left: 182, right: 182/);
  assert.match(story,/fontSize: 19, height: 1\.3/);
  assert.match(story,/fontWeight: FontWeight\.w400/);
  assert.match(story,/GameTrack get _sceneTrack/);
  assert.match(story,/if \(widget\.recap \|\| _beat\.memory\)/);
});

test('selection panel has enough space for long text', () => {
  const setup = text('flutter_app/lib/screens/setup_screen.dart');
  assert.match(setup,/height: 152/);
  assert.match(setup,/fontSize: 14, height: 1\.15/);
});

test('teaching examples are separate from solution scripts and can be refreshed without deleting progress', () => {
  const sql=text('database/07_refresh_teaching_examples.sql');
  assert.equal((sql.match(/^UPDATE lessons SET/gm)||[]).length,20);
  assert.doesNotMatch(sql,/\bDELETE\b|\bTRUNCATE\b|\bDROP\b/i);
  assert.match(sql,/START TRANSACTION/);
  assert.match(sql,/COMMIT/);
  assert.match(sql,/WHERE city = ''Imus''/);
  assert.match(sql,/WHERE a\.last_name = ''Mendoza''/);
  assert.doesNotMatch(sql,/WHERE a\.first_name = ''Eli''/);
  const seed=text('database/03_seed_app.sql');
  assert.match(seed,/A WHERE filter changes which rows/);
  assert.match(seed,/a multi-condition investigation combines JOIN/i);
});

test('one-click Windows setup and launch do not reinstall packages each time', () => {
  const setup=text('PREPARE_ONCE.cmd');
  const launch=text('PLAY_QUERY_KABAYAN.cmd');
  assert.match(setup,/npm\.cmd ci/);
  assert.match(setup,/flutter pub get/);
  assert.match(launch,/node server\.js/);
  assert.match(launch,/flutter run -d chrome/);
  assert.doesNotMatch(launch,/npm\.cmd ci|flutter pub get/);
});

test('asking for help does not trigger invalid HintResponse.outcome or a failure shake', () => {
  const source=text('flutter_app/lib/screens/mission_screen.dart');
  const hintMethod=source.split('Future<void> _useHint() async {')[1]
    .split('void _showCaseFile()')[0];
  assert.ok(hintMethod,'Missing hint method');
  assert.doesNotMatch(hintMethod,/res\.outcome/);
  assert.doesNotMatch(hintMethod,/_shake\.forward/);
  assert.match(hintMethod,/res\.hintText/);
});

test('individual story beats can trigger original suspense and emotional tracks', () => {
  const controller=text('flutter_app/lib/audio_controller.dart');
  const story=text('flutter_app/lib/screens/story_screen.dart');
  const main=text('flutter_app/lib/main.dart');
  assert.match(controller,/GameTrack\.suspense: 'suspense\.mp3'/);
  assert.match(story,/GameTrack get _sceneTrack/);
  assert.match(story,/GameAudio\.instance\.playTrack\(_sceneTrack\)/);
  assert.match(main,/GameStage\.mission => _index >= 12 \? GameTrack\.suspense/);
  assert.ok(fs.statSync(path.join(ROOT,'flutter_app/assets/audio/suspense.mp3')).size>50000);
});
