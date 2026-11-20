# Fix report — 19 November 2026

## Fixed
- Updated asset generator regression test to expect installed artwork rather than an empty manifest.
- Updated Flutter art-wiring regression test to use the actual Gabo/Jodi and Miguel/Liza portrait keys.
- Updated the SQL mission seed dialogue to refer to Ms. Liza Reyes and Miguel Santos rather than legacy nicknames.
- Opening dialogue now addresses the saved player name (including custom names), rather than always forcing Gabo/Jodi.
- Validated generated Flutter asset manifest with `node tools/gen_assets.js --check` (27 distinct referenced art files; other character expressions share paths across aliases).

## Verification limitations
- Backend unit suite: 59/64 pass; 5 integration-style server-binding tests cannot start because Node dependencies are not installed in this sandbox. `npm install --offline` fails due to missing cached packages. These are NOT confirmed application defects; rerun `npm ci && npm test` with internet access.
- Flutter SDK is not installed; `flutter pub get`, `flutter analyze`, `flutter test`, and device rendering remain unverified.
- MySQL integration and full gameplay cannot be exercised here.
- NPC walking animations and pixel-edge refinement are still unfinished art tasks, not regressions fixed in this patch.

## Run locally
```
cd backend
npm ci
npm test
```
```
cd flutter_app
flutter pub get
flutter analyze
flutter test
```
