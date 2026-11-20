# Query, Kabayan! — Story-driven Experience Revision

## Scope

This is an incremental narrative/UI upgrade of the existing 20-mission Flutter + Express + MySQL game. The approved Gabo/Jodi pixel artwork, database schema, SQL grading, safety checks, attempt limits and scoring formulas were **not replaced**. No new package dependencies were added.

## Why this upgrade

The earlier 20-mission script contained 107 beats (~1,477 words) and was predominantly four short dialogue beats per SQL task. It did not give Eli much direct presence, used talking portraits for most dialogue, lacked active dialogue choices, and re-ran long scenes on resume. The old Case File also described evidence without showing the limits of what SQL could prove.

## What was implemented

- Twenty-one scene blocks (one prologue + twenty post-mission scenes): **294 narrative beats** and **4,448 narrative words** (counts cover authored primary lines, excluding branching choice responses, recap summaries and variant protagonist lines).
- Five four-mission acts, with Eli appearing in flashbacks before the revelation. Added canteen, library, classroom, corridor, student organization, rainy courtyard and memorial sequences using the **existing approved assets**.
- Distinct Gabo/Jodi responses to important conversations; Miguel, Ms. Liza, Cara and Aling Nene have more specific roles. The narrative distinguishes culpability, grief and practical institutional reforms without asserting that database entries can explain a death.
- **Seven** non-branching conversation decision points (**14** available responses). Choices record an immediate reaction in the Story Journal, but do not modify SQL grades or cause unsupported alternate endings.
- Typewriter-style delivery (tap NEXT to reveal all; tap again to advance). The speed control switches to instant text. LOG opens dialogue history and preserves choices. No story-skip control.
- Large portraits remain outside the bottom gold-edged dialogue panel; active Gabo/Jodi portraits use approved emotion images where the script marks them. The memory scene banner and dynamic campus backgrounds show when a flashback occurs.
- On reopening an unfinished campaign, a short three-beat **Previously at DAVSU** recap replaces replaying an entire long scene.
- Case File now has 20 selectable evidence entries. Each contains a **confirmed SQL fact**, **what it does not establish**, and **the next lead**. The mission-success panel also displays these qualifications.
- The completion screen keeps score totals and a compact reflective message instead of repeating the entire final narrative; the longer epilogue is in the final scene.
- Added static campaign regression tests and Flutter data tests.

## Files changed

- `flutter_app/lib/story_data.dart` — full script and choice/character/memory data.
- `flutter_app/lib/screens/story_screen.dart` — typewriter UI, moods, memories, choices, log, recaps, responsive dialogue layout.
- `flutter_app/lib/screens/mission_screen.dart` — case evidence and more detailed interactive Case File.
- `flutter_app/lib/screens/complete_screen.dart` — revised conclusion and existing photo.
- `flutter_app/lib/main.dart` — short recap on resume.
- `flutter_app/lib/case_file_data.dart` — new, static evidence metadata.
- `flutter_app/test/story_campaign_test.dart` — narrative data assertions (Flutter test).
- `backend/tests/narrativeCampaign.test.js` — Node static campaign tests.
- `backend/tests/assetWiring.test.js` — accepts the existing background key with an animated-widget key.
- `FINAL_BUILD_README.md` and this document — handoff information.

## Limitations and design choices

- Dialogue decisions are local to the current viewing of a scene. They are NOT saved to MySQL and do NOT create branching endings; this avoids introducing database migrations or changing grading.
- Text-speed is an in-session display control, not a persisted settings menu.
- The campaign and its illustrations still need **real Chrome visual verification**, especially on small screens. Art is reused; there is no newly generated Gabo/Jodi redesign.
- The historical and support records are fictional. The letter and facts about Eli after his withdrawal occur in narrative scenes, **not database rows**.
- Android APK remains out of scope pending successful web verification.

## Test evidence from this environment

- `node tools/gen_assets.js --check` — **passed**; 33 integrated art references present.
- `npm test` — **67 passed / 5 failed / 72 total**. Five HTTP server-startup tests cannot load the npm runtime packages (`express`, `dotenv`, etc.) in this environment. Attempting `npm ci --offline` failed because the npm package cache is empty; no successful dependency install is claimed.
- Flutter analysis, Flutter unit tests, live MySQL SQL results, and full browser playthrough — **NOT run** (Flutter SDK and MySQL unavailable here).
- ZIP integrity will be checked before delivery.

## How to verify on Windows

Use the existing project database **without resetting it** if you already have 20 challenges:

```sql
SELECT COUNT(*) AS missions FROM sql_game_app.challenges;
SELECT COUNT(*) AS students FROM sql_game_practice.students;
```

Expected: 20 and 20. If upgrading from the 3-mission release instead, **back up both databases** before running `database/06_upgrade_to_20_missions.sql`; it resets historical mission attempts/progress.

VS Code terminal 1 (after checking your existing private `.env`):

```powershell
cd backend
npm.cmd ci
npm.cmd test
npm.cmd start
```

Terminal 2, from project root:

```powershell
cd flutter_app
flutter create . --platforms=web
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

Check: home connection indicators, character select, prologue flashback, typewriter reveal and LOG, left/right expressions, mission 1 result, evidence limits in the Case File, resume recap after refreshing Chrome, missions 2–20, the letter scene, and final score view. Send the FIRST compiler error (not just the final error count) if Flutter analysis fails.
