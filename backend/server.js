'use strict';
require('dotenv').config({ path: require('path').join(__dirname, '.env') }); // find .env next to server.js, whatever folder you start from
const express = require('express');
const cors = require('cors');
const mysql = require('mysql2/promise');
const crypto = require('node:crypto');
const path = require('node:path');

const { validateSql } = require('./lib/sqlSafety');
const { compareResults } = require('./lib/compare');
const { capCell } = require('./lib/display');
const { calculateScore, shouldRevealSolution, MAX_ATTEMPTS, MAX_HINTS, SCORE_RULE } = require('./lib/score');
const { explainMysqlError, describeMismatch } = require('./lib/feedback');

const PORT = Number(process.env.PORT) || 3000;
// Listen on loopback only: other devices on the same Wi-Fi cannot reach the API.
// (Set API_HOST=0.0.0.0 in .env only if you deliberately need LAN access.)
const HOST = process.env.API_HOST || (process.env.PUBLIC_MODE === 'true' ? '0.0.0.0' : '127.0.0.1');
const GUEST_PLAYER_ID = 1;       // Retained only for the offline classroom demo
const PUBLIC_MODE = process.env.PUBLIC_MODE === 'true';
const MAX_ROWS = 200;
const QUERY_TIMEOUT_MS = 3000;

// ---- Two separate connection pools --------------------------------------
const baseConfig = {
  host: process.env.DB_HOST || '127.0.0.1',
  port: Number(process.env.DB_PORT) || 3306,
  waitForConnections: true,
  multipleStatements: false, // learner SQL can never contain a second statement
};
const appPool = mysql.createPool({
  ...baseConfig,
  user: process.env.APP_DB_USER,
  password: process.env.APP_DB_PASSWORD,
  database: process.env.APP_DB_NAME || 'sql_game_app',
  connectionLimit: 5,
});
const practicePool = mysql.createPool({
  ...baseConfig,
  dateStrings: true, // DATE columns must compare as YYYY-MM-DD, not midnight timestamps
  user: process.env.PRACTICE_DB_USER,
  password: process.env.PRACTICE_DB_PASSWORD,
  database: process.env.PRACTICE_DB_NAME || 'sql_game_practice',
  connectionLimit: 3,
});

// ---- Express setup -------------------------------------------------------
const app = express();
if (PUBLIC_MODE) app.set('trust proxy', 1); // one trusted hosting reverse proxy
if (process.env.NODE_ENV === 'production' && !PUBLIC_MODE) {
  throw new Error('Production hosting requires PUBLIC_MODE=true (isolated authenticated guest profiles).');
}
const extraOrigins = (process.env.CORS_ORIGINS || '').split(',').map((s) => s.trim()).filter(Boolean);
app.use(cors({
  origin(origin, cb) {
    const local = !origin || /^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(origin);
    cb(null, local || extraOrigins.includes(origin));
  },
}));
app.use(express.json({ limit: '20kb' }));
app.use('/api', (req, res, next) => { res.set('Cache-Control', 'no-store'); next(); });

// Lightweight, per-instance abuse protection. For a larger deployment use a shared rate limiter.
function limitRequests(max, windowMs, keyFn) {
  const buckets = new Map();
  let calls = 0;
  return (req, res, next) => {
    if (!PUBLIC_MODE) return next();
    const now = Date.now();
    if (++calls % 1000 === 0) for (const [key, b] of buckets) if (b.until <= now) buckets.delete(key);
    const key = keyFn(req);
    let bucket = buckets.get(key);
    if (!bucket || bucket.until <= now) {
      bucket = { count: 0, until: now + windowMs };
      buckets.set(key, bucket);
    }
    if (++bucket.count > max) {
      res.set('Retry-After', String(Math.ceil((bucket.until - now) / 1000)));
      return res.status(429).json({ error: 'RATE_LIMITED', message: 'Too many requests. Please try again later.' });
    }
    next();
  };
}
const guestLimiter = limitRequests(12, 60 * 60 * 1000, (req) => req.ip);
const sqlLimiter = limitRequests(60, 60 * 1000, (req) => req.authPlayerId || req.ip);
function hashToken(token) { return crypto.createHash('sha256').update(token).digest(); }
async function requireGuest(req, res, next) {
  if (!PUBLIC_MODE) return next();
  const match = /^Bearer ([A-Za-z0-9_-]{43})$/.exec(req.get('authorization') || '');
  if (!match) return res.status(401).json({ error: 'AUTH_REQUIRED', message: 'This player session is missing. Refresh to create a new guest.' });
  try {
    const [rows] = await appPool.query(
      'SELECT player_id FROM player_sessions WHERE token_hash = ? AND expires_at > UTC_TIMESTAMP()',
      [hashToken(match[1])]);
    if (!rows[0]) return res.status(401).json({ error: 'SESSION_EXPIRED', message: 'Your guest session has expired. Start a new guest session.' });
    req.authPlayerId = Number(rows[0].player_id);
    next();
  } catch (err) { next(err); }
}
function isOwnPlayer(req, res, playerId) {
  if (!PUBLIC_MODE || req.authPlayerId === playerId) return true;
  res.status(403).json({ error: 'FORBIDDEN', message: 'You can only access your own game progress.' });
  return false;
}
const wrap = (fn) => (req, res, next) => fn(req, res).catch(next);
const parseId = (v) => { const n = Number(v); return Number.isInteger(n) && n > 0 ? n : null; };
const bad = (res, status, error, message) => res.status(status).json({ error, message });
const asJson = (v) => (typeof v === 'string' ? JSON.parse(v) : v);

async function withTransaction(fn) {
  const conn = await appPool.getConnection();
  try {
    await conn.beginTransaction();
    const out = await fn(conn);
    await conn.commit();
    return out;
  } catch (e) {
    try { await conn.rollback(); } catch (_) { /* ignore */ }
    throw e;
  } finally {
    conn.release();
  }
}

function statusJson(row, maxScore) {
  const attemptsUsed = row ? row.attempts_used : 0;
  return {
    attemptsUsed,
    attemptsRemaining: Math.max(0, MAX_ATTEMPTS - attemptsUsed),
    maxAttempts: MAX_ATTEMPTS,
    hintsUsed: row ? row.hints_used : 0,
    maxHints: MAX_HINTS,
    isCompleted: row ? !!row.is_completed : false,
    solutionRevealed: row ? !!row.solution_revealed : false,
    score: row ? row.score : 0,
    maxScore,
  };
}

async function getStatusRow(playerId, challengeId, conn = appPool) {
  const [rows] = await conn.query(
    'SELECT attempts_used, hints_used, is_completed, solution_revealed, score FROM player_challenge_status WHERE player_id = ? AND challenge_id = ?',
    [playerId, challengeId]);
  return rows[0] || null;
}
async function playerExists(playerId) {
  const [rows] = await appPool.query('SELECT 1 FROM players WHERE player_id = ?', [playerId]);
  return rows.length > 0;
}
async function loadChallenge(challengeId) {
  const [rows] = await appPool.query(
    `SELECT c.challenge_id, c.title, c.briefing, c.objective, c.starter_sql, c.max_score, c.sort_order,
            c.hint_1, c.hint_2, c.expected_result_json, c.solution_sql, c.solution_explanation,
            l.title AS lesson_title, l.concept, l.lesson_text, l.example_sql, l.chapter_id
       FROM challenges c JOIN lessons l ON l.lesson_id = c.lesson_id
      WHERE c.challenge_id = ?`, [challengeId]);
  return rows[0] || null;
}

// ---- Practice query execution (restricted connection) ---------------------
function displayCell(v) {
  if (v === null || v === undefined) return null;
  if (Buffer.isBuffer(v)) return '[binary]';
  if (v instanceof Date) return v.toISOString().slice(0, 19).replace('T', ' ');
  if (typeof v === 'bigint') return v.toString();
  return v;
}
async function runPracticeQuery(sql) {
  const conn = await practicePool.getConnection();
  try {
    try { await conn.query(`SET SESSION MAX_EXECUTION_TIME = ${QUERY_TIMEOUT_MS}`); } catch (_) { /* not supported on some servers */ }
    const [rows, fields] = await conn.query({ sql, rowsAsArray: true, timeout: QUERY_TIMEOUT_MS + 1000 });
    return { columns: fields.map((f) => f.name), rows: rows.map((r) => r.map(displayCell)) };
  } finally {
    conn.release();
  }
}
function isLearnerSqlError(err) {
  return !!(err && (err.sqlState || err.code === 'PROTOCOL_SEQUENCE_TIMEOUT'));
}

async function refreshProgress(conn, playerId, chapterId) {
  const [[agg]] = await conn.query(
    `SELECT COUNT(*) AS total, COALESCE(SUM(s.is_completed), 0) AS done, COALESCE(SUM(s.score), 0) AS points
       FROM challenges c
       JOIN lessons l ON l.lesson_id = c.lesson_id
       LEFT JOIN player_challenge_status s ON s.challenge_id = c.challenge_id AND s.player_id = ?
      WHERE l.chapter_id = ?`, [playerId, chapterId]);
  const done = Number(agg.done);
  const complete = done >= Number(agg.total);
  await conn.query(
    `INSERT INTO player_progress (player_id, chapter_id, status, completed_challenges, total_score, completed_at)
     VALUES (?, ?, ?, ?, ?, ?)
     ON DUPLICATE KEY UPDATE status = VALUES(status), completed_challenges = VALUES(completed_challenges),
       total_score = VALUES(total_score), completed_at = VALUES(completed_at)`,
    [playerId, chapterId, complete ? 'completed' : 'in_progress', done, Number(agg.points), complete ? new Date() : null]);
}

// ---- Routes ---------------------------------------------------------------
// One anonymous session per browser/device. The bearer token is shown only once to its owner.
app.post('/api/guests', guestLimiter, wrap(async (req, res) => {
  if (!PUBLIC_MODE) return bad(res, 404, 'NOT_FOUND', 'Anonymous sessions are only available in public mode.');
  const token = crypto.randomBytes(32).toString('base64url');
  const playerId = await withTransaction(async (conn) => {
    const [p] = await conn.query("INSERT INTO players (display_name, avatar_choice) VALUES ('Gabo', 'boy')");
    await conn.query(
      'INSERT INTO player_sessions (player_id, token_hash, expires_at) VALUES (?, ?, DATE_ADD(UTC_TIMESTAMP(), INTERVAL 180 DAY))',
      [p.insertId, hashToken(token)]);
    return p.insertId;
  });
  res.status(201).json({ playerId: Number(playerId), token });
}));
app.get('/api/guests/me', requireGuest, (req, res) => {
  if (!PUBLIC_MODE) return bad(res, 404, 'NOT_FOUND', 'Not available in the local demo.');
  res.json({ playerId: req.authPlayerId });
});

// All routes that read or write a player's state require a valid session online.
app.use(['/api/progress', '/api/players', '/api/challenges'], requireGuest);
app.get('/api/health', wrap(async (req, res) => {
  const out = { api: 'ok', appDatabase: 'down', practiceDatabase: 'down' };
  try { await appPool.query('SELECT 1'); out.appDatabase = 'ok'; } catch (e) { out.appDatabaseError = e.code || 'ERROR'; }
  try { await practicePool.query('SELECT 1'); out.practiceDatabase = 'ok'; } catch (e) { out.practiceDatabaseError = e.code || 'ERROR'; }
  const healthy = out.appDatabase === 'ok' && out.practiceDatabase === 'ok';
  res.status(healthy ? 200 : 503).json(out);
}));

app.get('/api/schema', wrap(async (req, res) => {
  const [cols] = await practicePool.query(
    `SELECT table_name AS tableName, column_name AS columnName, column_type AS columnType, column_key AS columnKey
       FROM information_schema.columns WHERE table_schema = DATABASE() ORDER BY table_name, ordinal_position`);
  const [fks] = await practicePool.query(
    `SELECT table_name AS tableName, column_name AS columnName,
            referenced_table_name AS refTable, referenced_column_name AS refColumn
       FROM information_schema.key_column_usage
      WHERE table_schema = DATABASE() AND referenced_table_name IS NOT NULL`);
  const tables = {};
  for (const c of cols) {
    const fk = fks.find((f) => f.tableName === c.tableName && f.columnName === c.columnName);
    (tables[c.tableName] ||= []).push({
      name: c.columnName, type: c.columnType, isPrimaryKey: c.columnKey === 'PRI',
      references: fk ? `${fk.refTable}.${fk.refColumn}` : null,
    });
  }
  res.json({ tables: Object.entries(tables).map(([name, columns]) => ({ name, columns })) });
}));

app.get('/api/chapters', wrap(async (req, res) => {
  const [chapters] = await appPool.query(
    'SELECT chapter_id, title, description FROM chapters WHERE is_published = TRUE ORDER BY sort_order');
  const [challenges] = await appPool.query(
    `SELECT c.challenge_id, c.title, l.chapter_id, l.concept
       FROM challenges c JOIN lessons l ON l.lesson_id = c.lesson_id JOIN chapters ch ON ch.chapter_id = l.chapter_id ORDER BY ch.sort_order, l.sort_order, c.sort_order`);
  res.json({
    chapters: chapters.map((ch) => ({
      chapterId: ch.chapter_id, title: ch.title, description: ch.description,
      challenges: challenges.filter((c) => c.chapter_id === ch.chapter_id)
        .map((c) => ({ challengeId: c.challenge_id, title: c.title, concept: c.concept })),
    })),
  });
}));

app.get('/api/progress/:playerId', wrap(async (req, res) => {
  const playerId = parseId(req.params.playerId);
  if (!playerId) return bad(res, 400, 'BAD_REQUEST', 'Invalid player id.');
  if (!isOwnPlayer(req, res, playerId)) return;
  const [players] = await appPool.query('SELECT player_id, display_name, avatar_choice FROM players WHERE player_id = ?', [playerId]);
  if (!players[0]) return bad(res, 404, 'NOT_FOUND', 'Player not found.');
  const [statuses] = await appPool.query(
    'SELECT challenge_id, attempts_used, hints_used, is_completed, solution_revealed, score FROM player_challenge_status WHERE player_id = ?', [playerId]);
  const [chapters] = await appPool.query(
    'SELECT chapter_id, status, completed_challenges, total_score, completed_at FROM player_progress WHERE player_id = ?', [playerId]);
  res.json({
    player: { playerId, displayName: players[0].display_name, avatarChoice: players[0].avatar_choice },
    challenges: statuses.map((s) => ({
      challengeId: s.challenge_id, attemptsUsed: s.attempts_used, hintsUsed: s.hints_used,
      isCompleted: !!s.is_completed, solutionRevealed: !!s.solution_revealed, score: s.score,
    })),
    chapters: chapters.map((c) => ({
      chapterId: c.chapter_id, status: c.status, completedChallenges: c.completed_challenges,
      totalScore: c.total_score, completedAt: c.completed_at,
    })),
    scoreRule: SCORE_RULE,
  });
}));

app.put('/api/players/:playerId/profile', wrap(async (req, res) => {
  const playerId = parseId(req.params.playerId);
  if (!isOwnPlayer(req, res, playerId)) return;
  if (!PUBLIC_MODE && playerId !== GUEST_PLAYER_ID) return bad(res, 404, 'NOT_FOUND', 'Only the local guest profile exists in this version.');
  const avatar = req.body.avatarChoice;
  const name = avatar === 'girl' ? 'Jodi' : 'Gabo';
  if (avatar !== 'boy' && avatar !== 'girl') return bad(res, 400, 'BAD_REQUEST', 'avatarChoice must be "boy" or "girl".');
  if (PUBLIC_MODE) {
    await appPool.query('UPDATE players SET display_name = ?, avatar_choice = ? WHERE player_id = ?', [name, avatar, playerId]);
  } else {
    await appPool.query(
      `INSERT INTO players (player_id, display_name, avatar_choice) VALUES (?, ?, ?)
       ON DUPLICATE KEY UPDATE display_name = VALUES(display_name), avatar_choice = VALUES(avatar_choice)`,
      [playerId, name, avatar]);
  }
  res.json({ playerId, displayName: name, avatarChoice: avatar });
}));

app.get('/api/challenges/:id', wrap(async (req, res) => {
  const challengeId = parseId(req.params.id);
  const playerId = parseId(req.query.playerId);
  if (!challengeId || !playerId) return bad(res, 400, 'BAD_REQUEST', 'challenge id and playerId are required.');
  if (!isOwnPlayer(req, res, playerId)) return;
  const c = await loadChallenge(challengeId);
  if (!c) return bad(res, 404, 'NOT_FOUND', 'Challenge not found.');
  const st = await getStatusRow(playerId, challengeId);
  const hintsUsed = st ? st.hints_used : 0;
  res.json({
    challenge: {
      challengeId: c.challenge_id, chapterId: c.chapter_id, title: c.title, briefing: c.briefing,
      objective: c.objective, starterSql: c.starter_sql, maxScore: c.max_score,
      lessonTitle: c.lesson_title, concept: c.concept, lessonText: c.lesson_text, exampleSql: c.example_sql,
    },
    status: statusJson(st, c.max_score),
    unlockedHints: [c.hint_1, c.hint_2].slice(0, hintsUsed),
    scoreRule: SCORE_RULE,
  });
}));

app.post('/api/challenges/:id/hint', wrap(async (req, res) => {
  const challengeId = parseId(req.params.id);
  const playerId = parseId(req.body.playerId);
  if (!challengeId || !playerId) return bad(res, 400, 'BAD_REQUEST', 'challenge id and playerId are required.');
  if (!isOwnPlayer(req, res, playerId)) return;
  const c = await loadChallenge(challengeId);
  if (!c) return bad(res, 404, 'NOT_FOUND', 'Challenge not found.');
  if (!(await playerExists(playerId))) return bad(res, 404, 'NOT_FOUND', 'Player not found.');

  const out = await withTransaction(async (conn) => {
    await conn.query('INSERT IGNORE INTO player_challenge_status (player_id, challenge_id) VALUES (?, ?)', [playerId, challengeId]);
    const [[st]] = await conn.query(
      'SELECT hints_used, is_completed FROM player_challenge_status WHERE player_id = ? AND challenge_id = ? FOR UPDATE', [playerId, challengeId]);
    if (st.is_completed) return { error: [409, 'ALREADY_COMPLETED', 'This mission is already finished.'] };
    if (st.hints_used >= MAX_HINTS) return { error: [400, 'NO_MORE_HINTS', 'You already used all hints for this mission.'] };
    await conn.query('UPDATE player_challenge_status SET hints_used = hints_used + 1 WHERE player_id = ? AND challenge_id = ?', [playerId, challengeId]);
    const row = await getStatusRow(playerId, challengeId, conn);
    return { row };
  });
  if (out.error) return bad(res, ...out.error);
  res.json({
    hintNumber: out.row.hints_used,
    hintText: out.row.hints_used === 1 ? c.hint_1 : c.hint_2,
    status: statusJson(out.row, c.max_score),
  });
}));

app.get('/api/challenges/:id/solution', wrap(async (req, res) => {
  const challengeId = parseId(req.params.id);
  const playerId = parseId(req.query.playerId);
  if (!challengeId || !playerId) return bad(res, 400, 'BAD_REQUEST', 'challenge id and playerId are required.');
  if (!isOwnPlayer(req, res, playerId)) return;
  const c = await loadChallenge(challengeId);
  const st = await getStatusRow(playerId, challengeId);
  if (!c) return bad(res, 404, 'NOT_FOUND', 'Challenge not found.');
  if (!st || !st.is_completed) return bad(res, 403, 'SOLUTION_LOCKED', 'Finish the mission (or use all attempts) to see the solution.');
  res.json({ solution: { sql: c.solution_sql, explanation: c.solution_explanation } });
}));

app.post('/api/challenges/:id/execute', sqlLimiter, wrap(async (req, res) => {
  const challengeId = parseId(req.params.id);
  const playerId = parseId(req.body.playerId);
  const sql = req.body.sql;
  if (!challengeId || !playerId || typeof sql !== 'string') return bad(res, 400, 'BAD_REQUEST', 'challenge id, playerId and sql are required.');
  if (!isOwnPlayer(req, res, playerId)) return;
  const c = await loadChallenge(challengeId);
  if (!c) return bad(res, 404, 'NOT_FOUND', 'Challenge not found.');
  if (!(await playerExists(playerId))) return bad(res, 404, 'NOT_FOUND', 'Player not found.');
  const expected = asJson(c.expected_result_json);

  const before = await getStatusRow(playerId, challengeId);
  if (before && before.is_completed) return bad(res, 409, 'ALREADY_COMPLETED', 'This mission is already finished.');

  // 1) Safety validation. Rejected statements never reach MySQL and use no attempt.
  const check = validateSql(sql);
  if (!check.ok) {
    return res.json({
      outcome: 'rejected', feedback: { title: 'Not allowed', message: check.message, detail: '' },
      result: null, status: statusJson(before, c.max_score), solution: null,
    });
  }

  // 2) Run on the restricted practice connection and classify the outcome.
  let outcome; let feedback; let result = null;
  try {
    const actual = await runPracticeQuery(check.sql);
    const cmp = compareResults(actual, expected);
    result = {
      columns: actual.columns, rowCount: actual.rows.length,
      rows: actual.rows.slice(0, MAX_ROWS).map((r) => r.map(capCell)), truncated: actual.rows.length > MAX_ROWS,
    };
    if (cmp.match) {
      outcome = 'correct';
      feedback = { title: 'Tama! Mission accomplished', message: 'Your query returned exactly the records we needed.', detail: '' };
    } else {
      outcome = 'wrong_result';
      feedback = { ...describeMismatch(cmp.reason, expected, actual), detail: '' };
    }
  } catch (err) {
    if (!isLearnerSqlError(err)) throw err; // real server problem -> 500
    outcome = 'sql_error';
    feedback = explainMysqlError(err);
  }

  // 3) Store attempt, update score/progress atomically (backend decides the score).
  const saved = await withTransaction(async (conn) => {
    await conn.query('INSERT IGNORE INTO player_challenge_status (player_id, challenge_id) VALUES (?, ?)', [playerId, challengeId]);
    const [[st]] = await conn.query(
      'SELECT attempts_used, hints_used, is_completed FROM player_challenge_status WHERE player_id = ? AND challenge_id = ? FOR UPDATE', [playerId, challengeId]);
    if (st.is_completed) return null;
    const attemptNumber = st.attempts_used + 1;
    const correct = outcome === 'correct';
    const revealed = !correct && shouldRevealSolution(attemptNumber);
    const done = correct || revealed;
    const score = done
      ? calculateScore({ wrongAttempts: st.attempts_used, hintsUsed: st.hints_used, solutionRevealed: revealed, maxScore: c.max_score })
      : 0;
    await conn.query(
      `INSERT INTO challenge_attempts (player_id, challenge_id, submitted_sql, is_correct, attempt_number, hints_used, score_awarded)
       VALUES (?, ?, ?, ?, ?, ?, ?)`, [playerId, challengeId, check.sql, correct ? 1 : 0, attemptNumber, st.hints_used, score]);
    await conn.query(
      `UPDATE player_challenge_status SET attempts_used = ?, is_completed = ?, solution_revealed = ?, score = ?
        WHERE player_id = ? AND challenge_id = ?`, [attemptNumber, done ? 1 : 0, revealed ? 1 : 0, score, playerId, challengeId]);
    await refreshProgress(conn, playerId, c.chapter_id);
    return { row: await getStatusRow(playerId, challengeId, conn), revealed };
  });
  if (!saved) return bad(res, 409, 'ALREADY_COMPLETED', 'This mission is already finished.');

  if (saved.revealed) {
    feedback = {
      title: 'Out of attempts - here is the worked solution',
      message: `You used all ${MAX_ATTEMPTS} attempts. Read the solution below, then continue. You earn a reduced score for this mission.`,
      detail: '',
    };
  }
  res.json({
    outcome, feedback, result, status: statusJson(saved.row, c.max_score),
    solution: saved.revealed ? { sql: c.solution_sql, explanation: c.solution_explanation } : null,
  });
}));

if (process.env.WEB_DIST_DIR) {
  const webDir = path.resolve(process.env.WEB_DIST_DIR);
  app.use(express.static(webDir));
  app.get('*', (req, res, next) => {
    if (req.path.startsWith('/api/')) return next();
    res.sendFile(path.join(webDir, 'index.html'));
  });
}
app.use((req, res) => bad(res, 404, 'NOT_FOUND', 'Unknown API route.'));
app.use((err, req, res, next) => { // eslint-disable-line no-unused-vars
  if (err && err.type === 'entity.parse.failed') return bad(res, 400, 'BAD_REQUEST', 'The request body is not valid JSON.');
  if (err && err.type === 'entity.too.large') return bad(res, 413, 'TOO_LARGE', 'The request is too large.');
  console.error('[server error]', err.code || '', err.message);
  bad(res, 500, 'SERVER_ERROR', 'Something went wrong on the server. Check the backend terminal and /api/health.');
});

app.listen(PORT, HOST, () => console.log(`Query, Kabayan! API listening on http://${HOST}:${PORT}`));
