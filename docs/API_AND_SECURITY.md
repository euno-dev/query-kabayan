# API and Security Notes

| Method and path | Purpose |
|---|---|
| GET `/api/health` | API + both DB connections (200 or 503) |
| GET `/api/schema` | Practice tables/columns/keys for the schema viewer (read from MySQL) |
| GET `/api/chapters` | Chapters with their ordered challenges |
| GET `/api/progress/:playerId` | Profile, per-mission status, chapter progress |
| PUT `/api/players/:playerId/profile` | Save name and boy/girl (guest player 1 only) |
| GET `/api/challenges/:id?playerId=` | Mission text, status, hints already unlocked |
| POST `/api/challenges/:id/hint` | Unlock next hint (max 2) |
| POST `/api/challenges/:id/execute` | Run learner SQL; returns outcome, feedback, rows, status |
| GET `/api/challenges/:id/solution?playerId=` | Only after the mission is finished |

`execute` outcomes: `rejected` (blocked before MySQL, no attempt used), `sql_error` (MySQL error, attempt used), `wrong_result` (ran, different columns/rows/order, attempt used), `correct`.

**Defence in depth**
1. Validator (`backend/lib/sqlSafety.js`): one statement, must start with SELECT, no comments, no `@`, forbidden words (INSERT/UPDATE/DELETE/DROP/CREATE/INTO/OUTFILE/SLEEP/BENCHMARK/LOCK/information_schema/sql_game_app ...), 1000-character limit. Words inside string literals are ignored.
2. Driver: `multipleStatements: false`; MySQL session `MAX_EXECUTION_TIME` 3 s plus a driver timeout; at most 200 rows returned.
3. **The real wall:** learner SQL runs only through `sql_game_practice_ro`, which has `SELECT` on `sql_game_practice` and nothing else. Verified: it cannot read `sql_game_app` or INSERT/UPDATE/DELETE/CREATE/DROP.
4. The application account `sql_game_api` has only SELECT/INSERT/UPDATE on `sql_game_app` and is never used for learner SQL.
5. Expected results and solutions are never in the normal challenge payload. Scores are computed server-side. No credentials exist in Flutter code; `.env` is git-ignored; the ZIP ships `.env.example` only.
6. CORS allows only localhost/127.0.0.1 origins (plus optional `CORS_ORIGINS`).
7. The API listens on `127.0.0.1` only (`API_HOST` in `.env` can change this), so other devices on the same network cannot call it. There is no authentication, by design for the local guest prototype; do not expose it to a network.
8. Text cells longer than 500 characters are cut in the response (the real length is shown). Grading always uses the full values.
9. Account/server information functions (`USER()`, `CURRENT_USER()`, `VERSION()`, `DATABASE()`, `CONNECTION_ID()` and similar) are rejected. Curly quotes outside strings are rejected with a friendly message and use no attempt. Malformed JSON returns HTTP 400 and an oversized body HTTP 413.

**Scoring:** start 100, -10 per wrong attempt, -15 per hint, floor 0. After 5 failed attempts the worked solution is shown and the mission scores 10. The rule text is displayed in the game.


## Online mode (PUBLIC_MODE=true)

The local demo guest remains ID 1, but public mode uses randomly generated
browser guest sessions. `POST /api/guests` creates a player and returns a bearer
token once; `GET /api/guests/me` checks a stored token. Server stores only a
SHA-256 hash of that token in `player_sessions`. Other player routes require
`Authorization: Bearer ...` and reject access to other players' IDs. Anonymous
session creation and SQL submissions have per-instance rate limits. The
180-day session is stored locally on the player's device (no recovery yet).
See `docs/ONLINE_DEPLOYMENT.md` and `database/08_online_guest_sessions.sql`.
