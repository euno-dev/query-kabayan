# Final 20-mission development batch — verification report

**Date:** 19 November 2026. Source base: `query_kabayan_expanded_pc_test.zip`.

## Fixes from the first actual PC playtest

| Reported issue | Change |
|---|---|
| Green connection still showed RETRY | Show RETRY only for offline/database errors |
| Name field editable | Remove field and force profile name to Gabo/Jodi in Flutter and backend |
| Dialogue box took up too much room | Compact, bottom-anchored navy/gold dialogue with an explicit speaker nameplate |
| Portrait inside dialogue text area | Portraits render above the panel, left/right by speaker; preserve original protagonist art |
| Story skip | Removed; NEXT and readable LOG remain |
| Oversized schema viewer | Compact modal table selector and field display; no full list expanded in the mission rail |
| Ms. Liza appears as an older man | Identified files swapped with Prof. Ramon; corrected both source PNG pairs |
| Only three fast missions | Five four-mission acts: 20 real graded SQL missions + 107 story beats |
| Story lacked queryable evidence | Added fictional `support_requests` and `case_notes` and built mission SQL around them |

## Additional UI

- Redesigned cinematic title with actual Gabo/Jodi art overlays on wide screens and a functional How To Play dialog.
- Case-file evidence list for all 20 missions.
- Collapsible lesson, SQL editor, results, hints, and completion scores.
- A new memorial background and a complete epilogue.
- Dialogue history and simple scene crossfades (no skip).

## Files touched

`flutter_app/lib/screens/{home,setup,story,mission,complete}_screen.dart`, `flutter_app/lib/main.dart`, `flutter_app/lib/story_data.dart`, `backend/server.js`, `database/{02_practice_schema,03_seed_app,04_seed_practice,06_upgrade_to_20_missions}.sql`, `art/asset_manifest.json`, the two mislabelled NPC portrait/fullbody pairs, the new memorial background, regenerated Flutter art copies and `asset_paths.dart`, `flutter_app/tool/api_check.dart`, tests, README/setup/demo/docs.

## Verified in the packaging environment

- `node tools/gen_assets.js --check` passes; **33 referenced image files** exist.
- 20 mission SQL solutions executed in an independent **SQLite reference simulation** built from the fictional seed values; expected JSON rows generated from those results. This does NOT prove equivalence to live MySQL, which needs Windows testing.
- `node --check backend/server.js` succeeds.
- Backend `npm test`: **64 passed, 5 failed of 69**. The remaining HTTP tests could not start Express because npm runtime dependencies are unavailable in the packaging environment.
- Generated ZIP integrity checked.

## Not run here

- Flutter SDK / `flutter analyze` / `flutter test` / Chrome rendering (SDK unavailable).
- MySQL schema import / 20 real MySQL submissions (MySQL unavailable).
- Performance profiling, physical Android test or APK build.

## Windows verification priorities

1. Back up your existing MySQL databases, then execute `06_upgrade_to_20_missions.sql` as admin **once**. This resets existing mission attempts/progress.
2. Verify `challenges=20`, `students=20`, `support_requests=8`, `case_notes=6`.
3. Run `npm.cmd ci`, `npm.cmd test`, `npm.cmd start`, and verify health.
4. Run `flutter pub get`, `flutter analyze`, `flutter test`, `flutter run -d chrome`.
5. Check the portrait sides, Ms. Liza, schema selector, locked character names, no skip and correct connection status.
6. Optionally run `dart run tool/api_check.dart` only after resetting guest progress; it submits all 20 answers, so reset progress again before the demo.

## Academic limitations

- Local guest profile only; no cloud account or multi-user concurrency.
- Illustrations are static assets and responsive Flutter overlays rather than pixel-perfect copies of generated promotional montages.
- SQL evidence reports fictional administrative records; a personal death narrative is intentionally separate from queryable facts.
- No verified offline APK.
