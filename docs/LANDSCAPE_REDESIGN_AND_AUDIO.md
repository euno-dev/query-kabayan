# Landscape Visual Identity and Audio Integration

## Design specifications

- Logical canvas: 1280×720, 16:9. One `GameViewport` scales the stage with `BoxFit.contain`, with safe letterboxing, no camera-stretching. Orientation is requested via `SystemChrome` where available.
- Palette: midnight navy `#17192D`, plum `#36304D`, cream `#F4E9D6`, gold `#F3C978`, lavender `#BE8BB9`, coral `#E9968E`.
- Fonts: Pixelify Sans for narrative, menus, names and buttons; Space Mono for SQL text and numerical results. Google Fonts dependency is intentionally pinned to `6.2.1` to reduce variations. These fonts are loaded via the package, not bundled as editable font files.
- UI: gently rounded pixel borders, offset hard shadow, gold game buttons, panel-backed menus, separate nameplates, consistent spacing.
- Dialogues: large 600-pixel-tall source presentation where aspect ratios permit, bottom-anchored images, panel rendered above character feet, cinematic illustration viewer, memory tint, 460ms background transition (unless reduced motion).
- SQL: an instructional Ms. Liza mentor panel with six expressive faces, database schema on demand, clear results and clue evidence, hearts for remaining attempts, reduced-motion-aware horizontal shake for invalid query outcomes.
- BGM: menu, gameplay, investigation resolution, emotional, completion. SFX: click, correct, incorrect. The supplied WAV effects were converted and trimmed to short MP3 cues for web compatibility. Audio failure never prevents a query or scene from proceeding.

## Important implementation details

- Backend, MySQL practice sandbox, SQL restrictions, 20 challenge IDs, score formula, hints, evidence models and chapter progression are left unchanged.
- A game score evaluates SQL practice, not narrative morality; players can continue after a worked solution if attempts are exhausted.
- User settings are session-wide but **not persisted** across browser restarts.
- Google Fonts can need internet on a first browser run, and browser autoplay may block music until a button is clicked; `GameAudio` retries when the player interacts.
- The source ZIP does not contain Android platform scaffolding; building an APK still requires later Android-specific preparation and live backend connectivity.

## Changes by file group

- `flutter_app/lib/main.dart`, `widgets/game_viewport.dart` — fixed canvas, stage easing, orientation control, track transitions.
- `flutter_app/lib/theme.dart`, `widgets/pixel_ui.dart` — unified style, buttons, rounded panels and typography.
- `flutter_app/lib/screens/home_screen.dart`, `setup_screen.dart` — title and character composition.
- `flutter_app/lib/screens/story_screen.dart` — persistent scenes, anchored portraits, enlarged story illustrations, refined dialogue and memory styling.
- `flutter_app/lib/screens/mission_screen.dart` — mentor expressions, instructional feedback, attempt hearts, hit animation, workbench layout, schema and settings controls.
- `flutter_app/lib/screens/complete_screen.dart` — memorial ending layout and score summary.
- `flutter_app/lib/audio_controller.dart`, `widgets/game_settings.dart`, `assets/audio/*` — audio, settings and motion comfort.
- `art/asset_manifest.json`, `art/npcs/*`, generated `asset_paths.dart`, `flutter_app/assets/art/npcs/*` — Ms. Liza asset corrections and six expressions; Miguel preserved and upscaled; historical Prof. Ramon art correction.
- `backend/tests/visualRedesign.test.js` and updated `campaign.test.js` — static regression checks.

## Verification performed in the packaging environment

- `node tools/gen_assets.js --check`: passed, 38 referenced art files.
- Audio decoding with FFmpeg: all 8 supplied/converted tracks passed.
- JavaScript backend unit tests: 73 passed, 5 HTTP/server-startup tests blocked by missing runtime dependencies. These five were *not* verified.
- Dart bracket/token scan: completed for the Flutter source, but this is **not** a Flutter compiler or analyzer.
- Flutter compiler, Chrome presentation, MySQL execution: **not executed** (SDK and MySQL unavailable).
- Windows verification instructions are in `RUN_THIS_BUILD.md`.

## Remaining risks

- Flutter analyzer may reveal API or layout issues that cannot be detected via source inspection alone.
- Small landscape phones can render the 1280-wide interface at reduced physical size. Verify actual touch targets and text size on target devices.
- Audio decoding passed but native/web playback was not observed in the Flutter runtime.
- Any art/font/audio used for publication should be reviewed for proper distribution rights.
