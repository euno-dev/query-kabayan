# Query, Kabayan! — Quick launch on Windows

## The first time on your computer

1. Install Node.js, Flutter and MySQL; configure the two game databases as described in `docs/SETUP_WINDOWS.md`.
2. Restore **your own** `backend/.env` file with local credentials. Never share it or add it to a ZIP.
3. Double-click **`PREPARE_ONCE.cmd`**. This runs `npm ci` and `flutter pub get` only for initial setup (or after dependencies change). It creates the Flutter web platform if needed.
4. If your existing database already has **20 challenges**, do **not** reset the database. In MySQL Workbench you may run `database/07_refresh_teaching_examples.sql` to refresh **lessons only**, without deleting player progress. Back up the app DB first.

## Every later launch

1. Start MySQL Server if it is not already running (Windows Services or MySQL Workbench server management).
2. Double-click **`PLAY_QUERY_KABAYAN.cmd`**.
3. Keep the two opened command windows running while playing. Chrome should open automatically.

**No need to rerun** `npm ci`, `npm test`, `flutter analyze`, `flutter pub get`, or the SQL schema scripts for every play session. The runtime still needs Node, MySQL, and Flutter (for this developer-mode launcher), but their installation and dependencies persist on your PC.

If a script closes immediately, open Command Prompt in the project folder and run its name to see the error. If port 3000 is already occupied, close the old backend window before launching.

## What changed in this build

- Tight, bottom-anchored portrait exports used by title, story, and Ms. Liza's mentor panel.
- Dialogue panel resized; character selection overflow adjusted.
- Miguel has a higher-detail replacement, while the approved Gabo/Jodi designs remain unchanged.
- Spoken dialogue adjusted to consistent Taglish, with English retained for technical explanations and narration.
- Emotion-based music transitions use your existing tracks for menu, SQL gameplay, emotional scenes, and ending. A **new original 40-second ambient suspense loop** (`assets/audio/suspense.mp3`) was created for investigative scenes; it is not from your supplied soundtrack ZIP. Music fades in/out on story scene changes.
- The 20 SQL lessons were rewritten to teach the concept without reproducing mission solutions. Run `database/07_refresh_teaching_examples.sql` against an existing 20-mission database to apply those text changes.
- `google_fonts` constraint updated from 6.2.1 to 6.3.2+ to address the reported Dart test failure.

## Verification limitations

On this environment, no Flutter SDK or live MySQL service is available. Static code, exported PNG, and archive checks do not substitute for `flutter analyze`, `flutter test` and a real Chrome playthrough on Windows.

### Test from VS Code

Inside `flutter_app`, run `flutter pub get`, then `flutter analyze`, `flutter test`, `flutter run -d chrome` when you want to verify a new build. These are **verification commands**, not required on every ordinary launch. The included `test/widget_test.dart` is a real viewport test and replaces the broken counter-app `MyApp` example.
