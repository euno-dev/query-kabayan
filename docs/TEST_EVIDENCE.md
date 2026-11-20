# Test Evidence

Fill the "Run on my PC" column yourself; only record what you actually ran.

| Area | Test | Sandbox result | Run on my PC |
|---|---|---|---|
| Backend unit | `npm test` (50 tests; no MySQL or backend needed) | PASS, also with MySQL stopped (Node 22, Linux) | |
| Unit tests leave data alone | `npm test` while backend + MySQL run: attempts/status/player unchanged | PASS | |
| API end to end | `npm run test:e2e` (21 checks; then run 05 reset) | PASS (MySQL 8.0.46, Linux) | |
| DB scripts | 00-05 run in Workbench | PASS via MySQL CLI (05 also under `--safe-updates`) | |
| Privileges | practice user cannot write / read app DB | PASS | |
| Health | http://127.0.0.1:3000/api/health shows both DBs ok | PASS | |
| Network | API refuses connections via the machine's LAN address | PASS (Linux) | |
| Re-runnable setup | Scripts 00-04 re-run twice over a populated DB: identical schema hash and counts, FKs still enforced | PASS (MySQL 8.0.46) | |
| New rejections | Curly quotes, `USER()`/`VERSION()`/`DATABASE()`: rejected, no attempt used; all legitimate queries and the 3 missions still pass; earlier 60-query adversarial list shows no regression | PASS | |
| `.env` discovery | Server started from a different folder still loads `backend/.env` | PASS | |
| Request errors | Malformed JSON -> 400, 30 KB body -> 413 | PASS | |
| Dart client, static | Real Dart 3.14 analyzer, strict (`--fatal-infos`), on `lib/models.dart`, `lib/api_service.dart`, `tool/api_check.dart` | PASS: no issues. The `http` package was replaced by a small stand-in (pub.dev unreachable) | Not run on your machine |
| Dart client, executed | `tool/api_check.dart`: real `ApiService` + `models.dart` play the game against the live backend (18 checks); `health()` returns ok / databaseProblem / offline correctly | PASS 18/18 (Dart 3.14, MySQL 8.0.46, Linux) | Not run with the real `http` package or on Windows |
| Flutter unit test | `test/models_test.dart` (1 test), analyzed strict and run with the real Dart VM | PASS. `flutter_test` replaced by a stand-in providing only `test`/`expect` | Not run with the real `flutter test` |
| Long cells | `SELECT REPEAT('a',3000000)` response 1,030 bytes (was 3,000,492); correct queries still graded correct | PASS | |
| Health states | Wrong practice-DB password gives HTTP 503 naming the database | PASS (API side only; the Flutter title-screen wording is NOT verified) | |
| Timeout | 165M-row query stopped after about 3 s, friendly message | PASS (v0.1 audit run) | |
| Flutter | `flutter pub get` / `flutter analyze` / `flutter test` | NOT RUN | |
| Browser | Home -> setup -> story -> 3 missions -> completion | NOT RUN | |
| Browser | Multiline editing, Ctrl+Enter, results table readable | NOT RUN | |
| Browser | Wrong columns, syntax error, DROP blocked, empty result states | NOT RUN | |
| Browser | Reload keeps profile/progress (resume at first unfinished mission) | NOT RUN | |

## Screenshots to capture for the professor
1. Title screen with green status. 2. Character selection. 3. Story card. 4. Mission with schema viewer. 5. A failed attempt (feedback + real rows). 6. A successful attempt. 7. Completion screen. 8. Workbench: both schemas, `player_challenge_status`, `challenge_attempts`. 9. The ERD (render the Mermaid blocks, e.g. paste into https://mermaid.live).

---

## New 20-mission PC candidate (19 November 2026)

The older table above is **historical** and refers to earlier three-mission builds; do not interpret it as a current run. The new source adds five acts and twenty challenges. `npm test` was rerun: **64 passed, 5 server-startup tests failed because npm runtime dependencies could not be installed**. The asset manifest validates 33 images. Twenty SQL solutions were compared with generated expected result sets in a SQLite simulation of the fictional seeds, not live MySQL. Flutter and Chrome checks remain unverified. See `FINAL_20_MISSION_VERIFICATION.md`.
