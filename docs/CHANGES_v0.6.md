# v0.6 - one asset-path file (art arrives later, from GPT)

## What changed
- NEW `art/asset_manifest.json`: the single file to edit when art arrives.
- NEW `tools/gen_assets.js`: validates the manifest, copies art into each client, writes `flutter_app/lib/asset_paths.dart` (and `rn_app/src/assetPaths.ts` once `rn_app/` exists), and manages the asset list between markers in `flutter_app/pubspec.yaml`.
- NEW `flutter_app/lib/widgets/game_art.dart`: `GameBackground` and `GamePortrait`. They use real art when the manifest has it, otherwise today's built-in placeholders.
- EDITED (see PATCH_asset_wiring.md): title, setup, story and complete screens now go through those widgets; pubspec gets two marker comment lines; SQL script 00 comment says "four" passwords (it said "both"); README links to docs/ART_SETUP.md.
- NEW tests: `assetGen.test.js` (9) and `assetWiring.test.js` (5). `npm test` now has 64 tests.
- NEW `docs/ART_SETUP.md`: how to add art.

## Verified in the sandbox (Node 22, Dart 3.14, MySQL 8.0.46, Linux)
- `npm test`: 64/64 pass with no MySQL or backend running. The five generator mutations I tried were each caught by a test.
- The generated `asset_paths.dart` passes the real Dart analyzer (strict) and its lookup logic ran 9/9, including the neutral fallback.
- All 18 find-and-replace blocks in PATCH_asset_wiring.md (16 code/SQL edits, the README pointer, the pubspec markers) each matched exactly once in a pristine v0.5 copy, and "v0.5 + blocks + new files" is byte-identical to the tested tree (checked with a recursive diff).
- All 15 Dart files parse; no broken or missing imports.

## NOT verified (needs your Windows PC)
- The new widgets and edited screens have never been compiled or run (no Flutter SDK here). Run `flutter analyze` and `flutter run -d chrome`; with no art the screens should look exactly as before.
- Real art has never been loaded (none exists yet): image scaling, `FilterQuality.none` appearance, and the pubspec asset list with real folders are untested.
- Dialogue cards/nameplate are not wired yet (see docs/ART_SETUP.md).
- React Native output is tested only as generated text; there is no RN app yet.
