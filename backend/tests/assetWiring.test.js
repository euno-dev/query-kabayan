'use strict';
// Guards the "all art goes through the manifest" rule. Static checks; no Flutter SDK needed.
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');

const ROOT = path.join(__dirname, '..', '..');
const read = (...p) => fs.readFileSync(path.join(ROOT, ...p), 'utf8');
const manifest = JSON.parse(read('art', 'asset_manifest.json'));
const screens = fs.readdirSync(path.join(ROOT, 'flutter_app', 'lib', 'screens')).filter((f) => f.endsWith('.dart'));

test('no screen draws a placeholder directly: art goes through GameBackground / GamePortrait', () => {
  assert.ok(screens.length >= 5);
  for (const f of screens) {
    const src = read('flutter_app', 'lib', 'screens', f);
    assert.ok(!/PixelScene\(/.test(src), `${f} still calls PixelScene directly`);
    assert.ok(!/PixelPortrait\(/.test(src), `${f} still calls PixelPortrait directly`);
  }
});

test('every background key used by a screen exists in the manifest', () => {
  const used = new Set();
  for (const f of screens) for (const m of read('flutter_app', 'lib', 'screens', f).matchAll(/GameBackground\('([a-z0-9_]+)'\)/g)) used.add(m[1]);
  for (const required of ['memorial', 'setup', 'title']) assert.ok(used.has(required), `missing required screen background ${required}`);
  // Story scenes now choose a background dynamically according to the current act.
  const story = read('flutter_app', 'lib', 'screens', 'story_screen.dart');
  assert.match(story, /GameBackground\(_background(?:,\s*key:\s*ValueKey\(_background\))?\)/);
  for (const key of ['story_lab', 'rainy_courtyard', 'memorial']) {
    assert.ok(story.includes(`'${key}'`), `story scene must use ${key}`);
    used.add(key);
  }
  for (const k of used) assert.ok(k in manifest.backgrounds, `manifest.backgrounds is missing "${k}"`);
});

test('every portrait character used by the story and setup screens exists in the manifest', () => {
  const story = read('flutter_app', 'lib', 'screens', 'story_screen.dart');
  for (const k of ['ms_liza_reyes', 'miguel_santos', 'gabo', 'jodi']) {
    assert.ok(story.includes(`'${k}'`), `story_screen.dart does not use "${k}"`);
    assert.ok(k in manifest.portraits, `manifest.portraits is missing "${k}"`);
    assert.ok('neutral' in manifest.portraits[k], `${k} needs a neutral portrait key`);
  }
  assert.match(read('flutter_app', 'lib', 'screens', 'setup_screen.dart'), /value == 'boy' \? 'gabo' : 'jodi'/);
});

test('game_art.dart exists, reads AssetPaths, and falls back to the built-in placeholders on error', () => {
  const src = read('flutter_app', 'lib', 'widgets', 'game_art.dart');
  assert.match(src, /import '\.\.\/asset_paths\.dart';/);
  assert.match(src, /AssetPaths\.background\(assetKey\)/);
  assert.match(src, /AssetPaths\.portrait\(character, expression\)/);
  assert.equal((src.match(/errorBuilder/g) || []).length, 2);
  assert.match(src, /FilterQuality\.none/);
});

test('the generated asset_paths.dart is up to date with the manifest (re-running the generator changes nothing)', () => {
  const gen = require('../../tools/gen_assets');
  assert.equal(read('flutter_app', 'lib', 'asset_paths.dart'), gen.dartSource(manifest));
});
