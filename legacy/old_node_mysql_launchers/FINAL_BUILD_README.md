# Query, Kabayan! — Story-driven 20-Mission PC Test Candidate

**Important:** This is the complete source package for Windows testing. A local Flutter build and a live MySQL playthrough have not yet been performed in the packaging environment.

## What changed

1. **Gabo and Jodi only:** no custom-name input. The backend also normalizes the profile name to the selected character.
2. **Connection indicator:** RETRY appears only when the API or database is disconnected, not when green.
3. **Dialogue:** no story skip; bottom-anchored, height-limited gold-framed dialogue panel, nameplate, large left/right portraits, LOG button, and 294 scripted story beats (~4,448 authored words). Includes memory flashbacks, typewriter reveal, seven short decision points, emotion-aware portraits, dialogue history, and recap-on-resume.
4. **Artwork:** corrected the **swapped Ms. Liza / Prof. Ramon** portraits and full-body files; preserved approved Gabo/Jodi artwork; added a memorial background. Art assets are regenerated from the manifest.
5. **SQL workbench:** smaller left briefing/lesson rail, wide SQL editor, compact modal table/column schema selector, result table and real feedback.
6. **Campaign:** five acts with 20 real graded MySQL SELECT missions using the current roster, archived records, fictional scholarship/support requests and case notes. SQL lesson topics progress through WHERE, sorting, COUNT, LIKE, DISTINCT, AND, IN, JOIN, GROUP BY, and chronology.
7. **Case File:** tracks 20 evidence clues, with interactive panels showing confirmed results, their limitations, and next leads; clues unlock on completion.
8. **Epilogue:** extended scripted final dialogue and art-led memorial conclusion; score totals and collapsible breakdown of 20 missions.

See `docs/STORY_DRIVEN_REVISION.md` for the narrative/UI changes and verification details.

## If you are upgrading an existing database

**Do not run scripts 01–04 on an existing save without a backup.** Back up BOTH `sql_game_app` and `sql_game_practice` first in MySQL Workbench (Server → Data Export). Then open and run **`database/06_upgrade_to_20_missions.sql` exactly once**, as an administrator. It preserves existing practice student/archive records and DB users but **clears old challenge progress and attempts** because the previous three challenge IDs are reassigned. Keep your current `.env` private; you can reuse its credentials with the same DB users.

## If setting up a new database

Follow `docs/SETUP_WINDOWS.md`. Using MySQL Workbench with an administrator connection, run `00_create_databases_and_users.local.sql` (password placeholders edited in a private copy), then `01_app_schema.sql`, `02_practice_schema.sql`, `03_seed_app.sql`, `04_seed_practice.sql` in order. **Never upload the private 00 script or backend/.env.**

Verify the 20 missions and practice data:

```sql
SELECT COUNT(*) AS missions FROM sql_game_app.challenges;
SELECT COUNT(*) AS students FROM sql_game_practice.students;
SELECT COUNT(*) AS requests FROM sql_game_practice.support_requests;
SELECT COUNT(*) AS notes FROM sql_game_practice.case_notes;
```

Expected: **20, 20, 8, 6**.

## Run on Windows

Terminal 1 (after configuring `backend/.env`):

```powershell
cd backend
npm.cmd ci
npm.cmd test
npm.cmd start
```

Open `http://127.0.0.1:3000/api/health` and verify all three fields are `ok`.

Terminal 2:

```powershell
cd flutter_app
flutter create . --platforms=web
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

If `flutter create` created the default counter-app `test/widget_test.dart`, delete only that generated default file, not `test/models_test.dart` or `test/story_campaign_test.dart`.

## Tests performed here

- Asset generator `node tools/gen_assets.js --check`: passed (33 asset paths).
- Backend `npm test`: **67 passed / 5 failed** (72 total). Five HTTP/server-startup tests could not load runtime packages such as `dotenv`, `express` and `mysql2` in this environment. They must be rerun after `npm ci` on Windows.
- Twenty expected result sets computed from a SQLite simulation of the deterministic fictional seed; **not** live MySQL verification.
- Flutter analyze/test/build: **not performed**, Flutter SDK not available.
- Live MySQL and full Chrome playthrough: **not performed**.

Remaining required verification: confirm correct SQL results on live MySQL, all 20 mission transitions, image placement on your screen, and saved progress after reopening Chrome. No Android APK is included.
