'use strict';
// Static deployment contracts; no database, Flutter SDK, or network needed.
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const base = path.join(__dirname, '../..');
const read = (p) => fs.readFileSync(path.join(base, p), 'utf8');

test('public mode issues unpredictable, hashed guest tokens and validates sessions', () => {
  const source = read('backend/server.js');
  assert.match(source, /crypto\.randomBytes\(32\)/);
  assert.match(source, /createHash\('sha256'\)/);
  assert.match(source, /INSERT INTO player_sessions/);
  assert.match(source, /expires_at > UTC_TIMESTAMP\(\)/);
  assert.match(source, /requireGuest/);
  assert.match(source, /isOwnPlayer\(req, res, playerId\)/);
});

test('all player-specific API routes compare player identity and require a session', () => {
  const source = read('backend/server.js');
  const segment = source.slice(source.indexOf("app.get('/api/progress/:playerId'"), source.indexOf('if (process.env.WEB_DIST_DIR)'));
  assert.equal((segment.match(/if \(!isOwnPlayer\(req, res, playerId\)\) return;/g) || []).length, 6);
  assert.match(source, /app\.use\(\['\/api\/progress', '\/api\/players', '\/api\/challenges'\], requireGuest\)/);
});

test('Flutter stores individual guest credentials and has a same-origin public build', () => {
  const api = read('flutter_app/lib/api_service.dart');
  const main = read('flutter_app/lib/main.dart');
  const script = read('scripts/prepare_online_web.ps1');
  assert.match(api, /SharedPreferences\.getInstance\(\)/);
  assert.match(api, /Authorization/);
  assert.match(api, /getString\(_guestTokenKey\)/);
  assert.match(main, /playerId = await _api\.ensureGuest\(\)/);
  assert.match(script, /flutter build web --release --dart-define=PUBLIC_MODE=true/);
  assert.match(script, /backendDir 'public'/);
});

test('MySQL session table is in both fresh and upgrade scripts, and secrets remain excluded', () => {
  for (const p of ['database/01_app_schema.sql','database/08_online_guest_sessions.sql']) {
    assert.match(read(p), /CREATE TABLE(?: IF NOT EXISTS)? player_sessions/);
  }
  assert.match(read('.gitignore'), /backend\/\.env/);
  assert.match(read('.gitignore'), /database\/\*\.local\.sql/);
  assert.match(read('backend/.env.production.example'), /CHANGE_ME_LONG_RANDOM_PASSWORD/);
});
