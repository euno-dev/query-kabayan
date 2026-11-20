# November 20, 2026 — Portrait, Dialogue, Audio & Learning Corrections

This batch is based on `query_kabayan_final_landscape_audio_pc_test.zip`. No new architecture, MySQL accounts, or quest grading rules were added.

## Issues fixed in source

| User feedback | Change |
| --- | --- |
| Title Gabo/Jodi float above bottom | Added cropped transparent stage portrait exports and used bottom-anchored `StagedPortrait` for both. |
| Character picker overflows by two pixels | Rebalanced card title, body, footer height and fonts. |
| Dialogue characters appear cut off or small | Converted dialogue to transparent-margin-free images, 600px high stage, bottom-aligned left/right. |
| Dialogue panel is too tall, broad and bold | 176px centered dialogue panel (252px for choices), 19px normal-weight dialogue font and leaner nameplate. |
| Flashbacks change locations without cues | Current scene backgrounds persist; added a clear DAVSU location label and phase/memory heading. |
| Miguel portrait low definition | Created new detailed original portrait while retaining his glasses, hair color, uniform, and general visual identity; exported with transparency. |
| Ms. Liza mentor floats in SQL screen | Uses staged cropped portrait inside taller bottom-anchored mentor card. |
| Dialogue suddenly switches to fully English | Reworked 183 / 215 spoken dialogue lines, all 68 Gabo/Jodi perspective overrides, and 14 dialogue choices into conversational Taglish. English narration and SQL keyword explanations remain intentional. |
| LEARN reveals the mission answer | Rewrote all 20 lessons with concept-specific explanation and non-answer SQL examples. Existing databases can use `07_refresh_teaching_examples.sql` without deleting progress. |
| Suspense / sadness music | Added an original ambient 40-second `suspense.mp3` cue and scene-responsive audio switching; existing user-supplied music continues for menu, gameplay, emotional scenes, and ending. Includes short fade transitions. |
| npm and Flutter setup every launch | Added `PREPARE_ONCE.cmd` and `PLAY_QUERY_KABAYAN.cmd`, plus quick-start guide. |
| Flutter generated widget test expects `MyApp` | Added real `test/widget_test.dart` so scaffold creation need not produce the counter-app test. |
| Hint button could access nonexistent property | Removed `HintResponse.outcome` reference and incorrect-answer shake when requesting hints. |
| Google Fonts constant-evaluation failure | Updated `google_fonts` from 6.2.1 to `^6.3.2`. |

## Updated files

Frontend: `home_screen.dart`, `setup_screen.dart`, `story_screen.dart`, `mission_screen.dart`, `audio_controller.dart`, `main.dart`, `story_data.dart`, `staged_portrait.dart`, `pubspec.yaml`, `asset_paths.dart`, `test/widget_test.dart`.

Art: `art/npcs/npc_miguel_santos_portrait.png`, `art/staged/*.png`, generated `flutter_app/assets/art/staged/*.png`, updated `art/asset_manifest.json`.

Music: `flutter_app/assets/audio/suspense.mp3` (original synthesized ambient loop, separate from the user's supplied eight tracks).

Database: `03_seed_app.sql`, `06_upgrade_to_20_missions.sql`, `07_refresh_teaching_examples.sql`.

Developer tooling: `tools/prepare_stage_art.py`, `PREPARE_ONCE.cmd`, `PLAY_QUERY_KABAYAN.cmd`, new Node regression tests, this document, `QUICK_LAUNCH_README.md`.

## Testing actually performed

- `node tools/gen_assets.js --check`: **passed** (61 referenced art files, including 23 staged portraits).
- Exported portrait PNG alpha margins: **inspected**; Gabo/Jodi, Miguel, Ms. Liza and other stage images have visible art at their bottom boundary.
- Suspense MP3 decoded via ffprobe/ffmpeg.
- Custom static brace/string scanner across 19 Flutter source Dart files: **passed**. This is **not** a substitute for the Flutter analyzer.
- Backend unit/regression suite: **80 / 85 passed**. Five HTTP server startup tests failed because runtime packages could not be obtained within this environment.
- `flutter analyze`, `flutter test`, browser rendering, and real MySQL execution: **not run**; Flutter SDK and database not available in this environment.

## Required PC verification

1. Extract into a **new folder**, then restore your own `backend/.env` locally. No `.env` is included in the ZIP.
2. If your current MySQL installation contains **20 missions**, **do not reset** databases. Back up `sql_game_app`, then execute `database/07_refresh_teaching_examples.sql` in Workbench to apply just the lesson text/example corrections. Saved progress is not deleted.
3. Double-click `PREPARE_ONCE.cmd` once to install dependencies and generate Flutter web scaffolding.
4. From `flutter_app` run `flutter analyze`, `flutter test` and fix any environment-specific errors that appear. Then double-click `PLAY_QUERY_KABAYAN.cmd` after ensuring MySQL is running.
5. Inspect title bottom anchors, character card text, five flashbacks, Gabo and Jodi dialogue, all SQL lessons, mentor reactions, audio, and the final epilogue.
6. If `flutter analyze` reports compile errors, copy terminal output; static checks cannot rule out Dart semantic/type errors.

## Remaining limitations

- No real Chrome screenshot or device viewport test has been executed here; portrait framing and line wrapping are mathematically set but must be visually checked on actual 16:9 screens.
- User's existing music tracks have no dedicated suspense cue, so a new simple original ambient track was added; musical taste is subjective and can be replaced later without code changes.
- Google Fonts may require internet on first use; game dependencies are otherwise cached after initial setup.
- A running MySQL Server and Node backend are still required for the real SQL gameplay. The launcher does not package MySQL inside Flutter.
