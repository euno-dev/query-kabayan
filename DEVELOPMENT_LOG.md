# Development Log

## Current milestone
Friday local prototype - 13 November 2026

## Implemented (code written)
- [x] Flutter Web app source (title, character setup, story, mission, completion screens)
- [x] Local Node API (Express + mysql2)
- [x] MySQL application database scripts
- [x] MySQL practice database scripts
- [x] API health check
- [x] Protagonist selection and briefing
- [x] Three SQL challenges execute real MySQL queries
- [x] Results and error feedback (4 outcomes: rejected / sql_error / wrong_result / correct)
- [x] Hints, limited attempts (5), scoring, progress
- [x] ERD written from the final SQL (Mermaid; see docs/ERD_AND_DATA_DICTIONARY.md)

## v0.5 - real Dart check
- A Dart 3.14 SDK became available in the sandbox (from conda-forge). `lib/models.dart` and `lib/api_service.dart` are now analyzed (strict, no issues) and EXECUTED against the live backend: 18/18 checks via `tool/api_check.dart`, including the new `ServerHealth` states. Only the `http` package was substituted (a tiny `dart:io` stand-in).
- STILL not verified: all Flutter widget code (screens, theme, pixel art), because the Flutter SDK cannot be installed here. That includes the `switch` expression in `home_screen.dart`, the hint guard, and `readOnly`.

## v0.4 - remaining fixable audit items
- Curly-quote rejection, account-info functions blocked, 400/413 for bad request bodies, neutral row-count feedback, `.env` found relative to `server.js`, editor keeps focus while a query runs, unused import removed, `*.local.sql` git-ignored. 12 new unit tests (49 total). Dart edits are NOT compiled.

## v0.3 - medium audit items
- HINT double-click guard (Dart), accurate title-screen status for database problems (Dart), re-runnable setup scripts 01/02, long text cells cut in the response. 6 new unit tests (37 total). The Dart edits are NOT compiled.

## v0.2 - audit fixes (see CHANGELOG.md for every changed file)
- Critical/high audit findings fixed: reset script under Workbench safe-updates, `npm test` vs smoke test, demo-script order, API bound to loopback, setup guide clarified.
- `npm test` now runs only `backend/tests/`; `npm run test:e2e` runs the smoke test.
- 8 new unit tests (31 total). Each was mutation-checked: re-breaking the fix makes the matching test fail.
- Still NOT verified: anything Flutter, Chrome, Workbench or Windows (see "NOT verified").

## Verified in Claude's Linux sandbox (MySQL 8.0.46, Node 22)
- `database/00-05` scripts run without errors in order; seed counts correct (20 students, 3 challenges).
- `npm test`: 50 backend unit tests pass with MySQL stopped (SQL validation, result comparison, scoring, config guards, loopback binding). With backend and MySQL running, `npm test` leaves the data unchanged.
- Backend started against real MySQL; `npm run test:e2e` (`scripts/smoke_test.js`) passed all 21 checks: health, profile, schema, hidden answers, valid-but-wrong, syntax error, unknown column, rejected DROP / app-DB access / multi-statement, hint, equivalent-query acceptance (lowercase, backticks, newlines), replay returns 409, solution locked then unlocked, 5 failures reveal solution with score 10, ordered vs unordered comparison, chapter progress totals.
- MySQL privileges: `sql_game_practice_ro` cannot read `sql_game_app` and cannot INSERT/UPDATE/DELETE/CREATE/DROP; `sql_game_api` cannot DELETE or read the practice DB.
- CORS preflight allowed for `http://localhost:<any port>` and 127.0.0.1, not for a foreign origin.
- API listens on 127.0.0.1 only; a connection via the machine's LAN address is refused.
- `05_reset_demo.sql` works under `mysql --safe-updates` (the mode Workbench enables by default).
- Query timeout: queries running longer than 3 s are stopped with a friendly message and the server stays healthy.
- Every API response matches what the Dart models cast (checked with a script that mimics those casts; real Dart not run).
- Both Mermaid ERD blocks parse with the Mermaid 11 parser; ERD columns and primary keys match the live schema (11 tables).
- All 12 Dart files parse with a Dart grammar (syntax only).

## NOT verified (needs your Windows machine)
- `flutter pub get`, `flutter analyze`, `flutter run -d chrome`, `flutter test` - the Flutter SDK could not be run in the sandbox. The Dart code has NOT been compiled or type-checked. Expect to paste back any compiler error for a small patch.
- How the screens actually look and lay out in Chrome (landscape, results table, schema viewer, Ctrl+Enter shortcut).
- Running the SQL scripts in MySQL Workbench on your MySQL version (tested on MySQL 8.0 via the CLI).
- Windows-only behavior: whether `localhost`/`127.0.0.1` and the loopback bind behave as expected, and whether any firewall prompt appears.
- MySQL Workbench's own "Safe Updates" default (the fix was tested with the CLI flag, the same server mode).
- What `flutter create . --platforms=web` writes into this project (a stray `test/widget_test.dart` is possible; delete it).
- Mermaid ERDs rendering visually (they parse; not rendered here).

## Known limitations / design choices
- Mission order is enforced by the UI only, not by the server.
- Validator rejections do not consume an attempt (nothing reaches MySQL).
- Validator is deliberately conservative (e.g. rejects `--`, `#` and `/* */` comments).
- Row cap (200) is applied after fetching; fine for the tiny practice tables.
- Only guest player id 1 exists; there is no login.
- Completion screen assumes a maximum of 100 points per mission when showing "/ total".
- `flutter create . --platforms=web` must be run once to generate the `web/` folder.
- Still open: the Ctrl+Enter shortcut is untested. Deliberately not changed: results are graded by output, so a learner could type the answer as literal values (O4); all rows are fetched before the 200-row cut (O5, fine for this dataset); the completion screen assumes 100 points per mission (O8); a finished mission's solution is not redisplayed after a reload (O9).
- v0.3 Dart changes (hint guard, `ServerHealth` enum and title-screen text) have only been syntax-parsed, never compiled or run.

## Next smallest task
1. On Windows: run the setup guide through step 5 and send back the first error text, if any.
2. Capture screenshots (see docs/TEST_EVIDENCE.md).
