# Changelog

## v1.0.3

- Added hosted Flutter Web and React Native Web editions of the full 20-mission game.
- Added standalone web builds with local SQLite grading and browser-specific saves.
- Packaged both Android editions and both browser bundles from the same release revision.

## In-game settings

- Added Back to Title to story and SQL settings, and Quit Game on Android and Flutter for Windows.

## Illustration touch-ups

- Matched Cara in the classroom, Jodi in the folder handoff, and Ms. Liza in the roster lab to their current character portraits.

- Reworked the classroom clipboard scene to match the official character portraits and the cast's ages.

- Removed Eli's remaining ID and lanyard from the printed group photo.
- Restored the original title-screen illustration at its native 1672 × 941 resolution.

- Removed Eli and Gabo's IDs and lanyards in the campus flashback.
- Kept Eli inside the group photo border and removed visible beauty marks from the reviewed scenes and reference artwork.
- Made the textbook larger and separated it from the tape, and redrew the first-year student's resting arm and hand.

## Story artwork and dialogue update

- Standardized story illustrations on the 1312 × 738 pixel canvas used by Eli’s letter scene. Matched scene grading across Flutter and React Native and removed the blanket story-background dimming.
- Restored the supplied Archive Ledger composition and the two Chapter 17 library pairings. The paired portraits and room share one pixel grid.
- Matched Miguel’s portrait lighting to Jodi’s across existing expressions and restored his longer chestnut curls in the canteen scene.
- Moved the rainy courtyard table under cover, clarified the lounge desk edge and floor, and enlarged the purple textbook beside the keyboard.
- Refined Jodi’s First Visitor artwork, restored Eli’s memorial portrait, and synchronized the corrected group-photo and story artwork across both clients.
- Anchored narration to the bottom of the story stage and kept regular speech aligned with its top edge.

## v0.5 - the Flutter client code, actually run

No behavior changes. A Dart SDK turned out to be obtainable in the sandbox, so the non-widget Dart code could finally be verified for real.

| File | Change | Reason |
|---|---|---|
| `flutter_app/tool/api_check.dart` (new) | Plain-Dart script that runs the app's real `ApiService` and `models.dart` through the whole game against your running backend (18 checks) and refuses to run on top of existing progress | One command on Windows to prove the client talks to the backend correctly before you open Chrome |
| `docs/SETUP_WINDOWS.md`, `README.md`, `docs/TEST_EVIDENCE.md`, `DEVELOPMENT_LOG.md` | Describe the tool and what is now verified | Keep documents truthful |

Executed (Dart 3.14, Node 22, MySQL 8.0.46, Linux): real Dart analyzer in strict mode on `models.dart`, `api_service.dart` and the tool: **no issues**. The tool: **18/18 PASS** against the live backend (hint flow, wrong/syntax/rejected outcomes, 409 on a finished mission, solution reveal after 5 failures, curly-quote rejection, scores 65/100/10). The project's own `test/models_test.dart` also passes (1/1) when run with a `test`/`expect` stand-in for `flutter_test`. `health()` returned `ok`, `databaseProblem` (wrong DB password) and `offline` (backend stopped) exactly as intended. The guard stopped a second run, and a missing backend was refused clearly. Substitution: the `http` package was replaced by a ~25-line `dart:io` stand-in because pub.dev is unreachable, so the real package on your machine is the one remaining difference.

### Still NOT verified (needs your Windows computer)
1. **All Flutter widget code**: screens, theme, pixel art, layout. This includes the v0.3/v0.4 widget edits (`switch` expression in `home_screen.dart`, hint guard, `readOnly` editor). Do: `flutter create . --platforms=web`, delete `test/widget_test.dart` if created, `flutter pub get`, `dart run tool/api_check.dart`, `flutter analyze`, `flutter run -d chrome`. Send me the first error.
2. In Chrome: stop MySQL and reload (expect "a database is not ready"); stop the backend ("Server offline"); double-click HINT (one hint); run a query and keep typing (editor keeps focus); Ctrl+Enter (untested; if it fails, delete "(Ctrl+Enter to run)" from the editor label).
3. No Windows firewall prompt; `05_reset_demo.sql` in Workbench itself; `npm test` on your Node version (tested on Node 22).

---

## v0.4 - remaining fixable audit items

Built on v0.3. No redesign, no new features. SQL safety was only tightened, never loosened.

| File | Change | Reason |
|---|---|---|
| `backend/lib/sqlSafety.js` | Rejects curly quotes outside strings (`CURLY_QUOTES`, clear message, no attempt used); adds `USER`, `CURRENT_USER`, `SESSION_USER`, `SYSTEM_USER`, `VERSION`, `DATABASE`, `SCHEMA`, `CONNECTION_ID` to the forbidden words | Pasted curly quotes gave a confusing "unknown column" error and cost an attempt (M7); learners could read the DB account name and server version (O3) |
| `backend/lib/feedback.js` | Row-count feedback no longer says "Check your WHERE condition" | Misleading on Mission 1, which has no WHERE (O6) |
| `backend/server.js` | Malformed JSON -> 400, oversized body -> 413; `.env` loaded from the folder of `server.js` | Both were wrong/fragile before: 500 errors (O2); `node backend/server.js` from another folder ignored `.env` (O7) |
| `flutter_app/lib/screens/mission_screen.dart` | Editor uses `readOnly` while a query runs instead of `enabled: false` | The editor lost keyboard focus after every run (O10). NOT compiled |
| `flutter_app/lib/screens/story_screen.dart` | Removed unused `../theme.dart` import | Analyzer warning (O12) |
| `.gitignore`, `docs/SETUP_WINDOWS.md` | `database/*.local.sql` ignored; guide says to Save As a local copy of script 00 before putting passwords in it | Passwords could be committed by accident (O13) |
| `backend/tests/sqlSafetyExtra.test.js` (new), `backend/tests/feedback.test.js` (new), `backend/tests/serverBinding.test.js`, `backend/tests/projectConfig.test.js` | 12 new tests; the two default-binding tests now pass `API_HOST: ''` so a real `.env` cannot change them | Regression guards. Each fails when its fix is reverted (8 reversions checked) |
| `docs/API_AND_SECURITY.md`, `docs/TEST_EVIDENCE.md`, `DEVELOPMENT_LOG.md` | Updated | Keep documents truthful |

Executed for v0.4 (Node 22, MySQL 8.0.46, Linux): 49/49 unit tests with MySQL stopped; live API checks (curly quotes and `USER()`/`VERSION()`/`DATABASE()` rejected with 0 attempts used, HTTP 400/413, `.env` found from another folder, all three missions graded correct); `npm run test:e2e` 21/21; earlier 60-query adversarial list re-run with no regression; Dart imports clean and files parse (syntax only).

### Deliberately NOT changed
- O4: grading is by output, so a learner could type the answer as literal values. That is the price of accepting any equivalent query.
- O5, O8, O9: fine for this dataset and documented.
- Ctrl+Enter and everything Flutter: cannot be tested without a Flutter SDK.

### Remaining known issues to test on your Windows computer (v0.4)
1. **Flutter has still never been compiled or run.** Dart edits since v0.1 (hint guard, `ServerHealth` and a `switch` expression, `readOnly`, removed import) are only syntax-parsed. Run `flutter create . --platforms=web`, delete `test/widget_test.dart` if created, `flutter pub get`, `flutter analyze`, `flutter run -d chrome`, and send me the first error.
2. In Chrome: stop MySQL and reload (expect "a database is not ready"); stop the backend (expect "Server offline"); double-click HINT (one hint only); click away and run a query (editor keeps focus); paste a query with curly quotes (expect the friendly rejection).
3. Test the Ctrl+Enter shortcut; if it fails, delete "(Ctrl+Enter to run)" from the editor label.
4. Confirm no Windows firewall prompt appears; run `05_reset_demo.sql` in Workbench itself.
5. Run `npm test` on your Node version; expect `# fail 0` (tested on Node 22 only).

---

## v0.3 - the four medium audit items

Built on v0.2. Same rules: no redesign, no new features, SQL safety checks and database permissions unchanged.

| File | Change | Reason |
|---|---|---|
| `flutter_app/lib/screens/mission_screen.dart` | `_hinting` flag: a second HINT request is ignored while one is in flight | Double-click spent both hints (-30 points). Server behavior confirmed in the audit; Dart NOT compiled |
| `flutter_app/lib/api_service.dart` | `health()` returns `ServerHealth` (ok / databaseProblem / offline) instead of a bool | Title screen said "Server offline" even when only MySQL was the problem. NOT compiled |
| `flutter_app/lib/screens/home_screen.dart` | Uses `ServerHealth`; separate message for a database problem that points to `/api/health` | Same. NOT compiled |
| `database/01_app_schema.sql`, `database/02_practice_schema.sql` | `DROP TABLE IF EXISTS` for every table they create, before the CREATEs | Scripts failed with error 1050 on a second run. Re-running erases progress (documented in the file) |
| `backend/lib/display.js` (new) | `capCell`: text cells over 500 characters are cut in the response, with the real length shown | A 3 MB cell was sent to the browser. Grading still uses the full values |
| `backend/server.js` | Applies `capCell` to the rows sent back | Same |
| `backend/tests/display.test.js` (new), `backend/tests/projectConfig.test.js` | 3 + 3 new tests (cap behavior; scripts drop what they create; grading uncut / response capped; hint guard present) | Regression guards. Each fails when its fix is reverted |
| `docs/SETUP_WINDOWS.md`, `docs/API_AND_SECURITY.md`, `docs/TEST_EVIDENCE.md`, `DEVELOPMENT_LOG.md` | Start-over instructions, two title-screen messages, cell cap, evidence rows | Keep documents truthful |

Executed for v0.3 (Node 22, MySQL 8.0.46, Linux): 37/37 unit tests with MySQL stopped; scripts 00-04 re-run twice over a populated database give an identical schema hash and counts with FKs enforced; 3 MB cell response 1,030 bytes and Missions 1 and 3 still graded correct; wrong practice-DB password gives HTTP 503 naming the database; `npm run test:e2e` 21/21; reset under `--safe-updates` works; Dart files parse (syntax only).

### Remaining known issues to test on your Windows computer (v0.3)
1. **Flutter has still never been compiled or run.** v0.3 adds Dart changes (a `switch` expression on a nullable enum in `home_screen.dart`, a `finally` block in `mission_screen.dart`). Run `flutter create . --platforms=web`, delete `test/widget_test.dart` if created, `flutter pub get`, `flutter analyze`, `flutter run -d chrome`, and send me the first error.
2. In Chrome: stop MySQL and reload to see the "database is not ready" wording; stop the backend to see "Server offline"; double-click HINT and confirm only one hint opens.
3. Play all three missions; check the results table and the Ctrl+Enter shortcut (untested).
4. Confirm no Windows firewall prompt appears, and run `05_reset_demo.sql` in Workbench itself.
5. Run `npm test` on your Node version; expect `# fail 0` (tested on Node 22 only).
6. Not fixed (documented): curly quotes pasted from Word give an "unknown column" error; minor items O2-O13 in the audit report.

---

## v0.2 - audit fixes (critical and high priority only)

Scope: only the confirmed critical/high findings of the pre-demo audit, plus the `npm test` fix. No redesign, no new game features, no change to the SQL safety checks or to the database permissions.

### Modified files
| File | Change | Reason |
|---|---|---|
| `backend/package.json` | `test` now runs `scripts/run-unit-tests.js`; new `test:e2e` runs `scripts/smoke_test.js` | A bare `node --test` also ran the smoke test: `npm test` failed without a backend, and with a backend it replayed the whole game and overwrote demo progress (audit H1) |
| `backend/server.js` | API listens on `API_HOST` (default `127.0.0.1`) instead of all interfaces | Other devices on the network could call the API (audit H3) |
| `backend/.env.example` | Documented optional `API_HOST` | Explains the new setting |
| `backend/scripts/smoke_test.js` | Default URL `http://127.0.0.1:3000`; header text says use `npm run test:e2e` and that it changes progress | Matches loopback bind; avoids accidental runs |
| `database/05_reset_demo.sql` | Added `SET SQL_SAFE_UPDATES = 0;` before the DELETEs | Workbench's default safe-updates mode rejected all three DELETEs (error 1175), so the reset did nothing (audit C2) |
| `flutter_app/lib/api_service.dart` | Default API address `http://127.0.0.1:3000` | Matches the loopback bind and avoids `localhost` resolving to IPv6 (audit H3). Not compiled |
| `docs/SETUP_WINDOWS.md` | Test commands, 127.0.0.1 URLs, four-password edit instruction, start-over instructions, mandatory `flutter create`, stray widget_test note, health-tab tip, curly-quote warning, troubleshooting rows | Audit C1 (documentation part), M2, M3, M4 (mitigation), M5, M7 |
| `docs/DEMO_SCRIPT.md` | Safety demo moved to Mission 3 before solving it (step 8); note why | The editor is locked once a mission is finished, so the old step 9 was impossible (audit H2) |
| `docs/API_AND_SECURITY.md` | Added the loopback-binding note | Documentation |
| `docs/TEST_EVIDENCE.md`, `DEVELOPMENT_LOG.md`, `README.md` | Updated counts, commands, verified / not-verified lists, deferred items | Keep documents truthful |

### New files
| File | Purpose |
|---|---|
| `backend/scripts/run-unit-tests.js` | Runs only `backend/tests/*.test.js`. Needed because `node --test tests/` fails on Node 22 (tested) |
| `backend/tests/projectConfig.test.js` | 5 tests: npm scripts, runner file selection, no MySQL driver in unit tests, reset script has safe-updates line before the first DELETE, Flutter/smoke-test URLs agree |
| `backend/tests/serverBinding.test.js` | 3 tests: starts the real `server.js` against a closed DB port (no MySQL needed); loopback works, LAN address refused, `API_HOST=0.0.0.0` override honored. The two LAN tests skip on machines with no network address |
| `CHANGELOG.md` | This file |

### Not changed (deliberately)
SQL validator, comparison, scoring, database schemas, seeds, permissions, all Flutter screens, game design. Medium and optional audit items are deferred (see DEVELOPMENT_LOG.md).

## Remaining known issues to test on your Windows computer
1. **Flutter has never been compiled or run.** Do: `cd flutter_app`, `flutter create . --platforms=web`, delete `test/widget_test.dart` if created, `flutter pub get`, `flutter analyze`, `flutter run -d chrome`. Send me the first error.
2. **Browser play-through** of all screens and layout, results table readability, and the Ctrl+Enter shortcut (label says it works; untested).
3. **Windows networking:** the API now binds `127.0.0.1` and Flutter calls `127.0.0.1`. Confirm the title screen shows the green status light and that no firewall prompt appears.
4. **Workbench:** run `05_reset_demo.sql` in Workbench and confirm it finishes without error 1175 (tested with the CLI's equivalent mode only).
5. **Run all of `npm test` on your Node version** (tested on Node 22 only). Expect `# fail 0`.
6. Known, not fixed: double-clicking HINT can spend both hints (-30 points); the title screen says "Server offline" for database problems too; setup scripts 01-04 are not re-runnable; a 3 MB single-cell result is not capped.
