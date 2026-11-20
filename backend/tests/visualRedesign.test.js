'use strict';
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const ROOT = path.join(__dirname, '..', '..');
const read = (f) => fs.readFileSync(path.join(ROOT, f), 'utf8');
const exists = (f) => fs.existsSync(path.join(ROOT, f));

test('fixed 16:9 landscape canvas is shared across all game stages', () => {
  const viewport = read('flutter_app/lib/widgets/game_viewport.dart');
  const app = read('flutter_app/lib/main.dart');
  assert.match(viewport, /logicalWidth = 1280/);
  assert.match(viewport, /logicalHeight = 720/);
  assert.match(viewport, /BoxFit.contain/);
  assert.match(viewport, /ROTATE TO LANDSCAPE/);
  assert.match(app, /GameViewport\(child: GameRoot\(\)\)/);
  assert.match(app, /DeviceOrientation.landscapeLeft/);
  assert.match(app, /AnimatedSwitcher\(/);
});

test('designed title screen never overlays portraits on centered menu', () => {
  const s = read('flutter_app/lib/screens/home_screen.dart');
  assert.match(s, /left: -10, bottom: 0, width: 450, height: 535/);
  assert.match(s, /right: -10, bottom: 0, width: 450, height: 535/);
  assert.match(s, /left: 475, width: 330/);
  assert.match(s, /if \(_health == ServerHealth.offline \|\| _health == ServerHealth.databaseProblem\)/);
  assert.ok(!s.includes("if (_health == ServerHealth.ok) TextButton(onPressed: _check"));
});

test('dialogue keeps persistent scenes, large bottom portraits and cinematic photos', () => {
  const s = read('flutter_app/lib/screens/story_screen.dart');
  assert.match(s, /for \(var i = _index; i >= 0; i--\)/);
  assert.match(s, /Positioned\(left: -8, bottom: 0, height: 600/);
  assert.match(s, /Positioned\(right: -8, bottom: 0, height: 600/);
  assert.match(s, /StagedPortrait\(/);
  assert.match(s, /top: 59, bottom: panelHeight \+ 24/);
  assert.match(s, /bottom: 14, left: 182, right: 182/);
  assert.match(s, /_speakerName\(beat.who\)/);
  assert.ok(!s.includes('SKIP STORY'));
});

test('SQL investigation includes tutor expressions and gentle failure feedback', () => {
  const s = read('flutter_app/lib/screens/mission_screen.dart');
  assert.match(s, /_mentorMood/);
  assert.match(s, /ms_liza_reyes/);
  assert.match(s, /GameAudio.instance.failure/);
  assert.match(s, /GameAudio.instance.success/);
  assert.match(s, /GameAudio.instance.reducedMotion/);
  assert.match(s, /_shake.forward\(from: 0\)/);
  assert.match(s, /_showSchemaDialog/);
});

test('licensed user-supplied audio is packaged and declared', () => {
  const pubspec = read('flutter_app/pubspec.yaml');
  assert.match(pubspec, /audioplayers:/);
  assert.match(pubspec, /google_fonts:/);
  assert.match(pubspec, /assets\/audio\//);
  for (const name of ['menu', 'gameplay', 'emotional', 'result', 'resolution', 'click', 'correct', 'incorrect']) {
    assert.ok(exists(`flutter_app/assets/audio/${name}.mp3`), `missing audio ${name}`);
    assert.ok(fs.statSync(path.join(ROOT, 'flutter_app', 'assets', 'audio', `${name}.mp3`)).size > 500,
      `invalid audio: ${name}`);
  }
});

test('mentor portrait expressions map to six distinct asset paths', () => {
  const manifest = JSON.parse(read('art/asset_manifest.json'));
  const portrait = manifest.portraits.ms_liza_reyes;
  for (const emotion of ['neutral', 'happy', 'thinking', 'worried', 'disappointed', 'celebrating']) {
    assert.ok(portrait[emotion], `missing ${emotion}`);
    assert.ok(exists(`art/${portrait[emotion]}`), `missing source art ${emotion}`);
    assert.ok(exists(`flutter_app/assets/art/${portrait[emotion]}`), `missing flutter art ${emotion}`);
  }
});
