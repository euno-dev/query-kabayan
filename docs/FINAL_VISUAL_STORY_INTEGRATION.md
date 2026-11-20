# Story and visual integration — consolidated batch

This build extends the existing Phase 3 source. It does not replace the approved Gabo/Jodi portraits or the Express/MySQL query execution system.

## New UI and assets
- Story scenes now display chapter labels, scene counters, and a group photograph or Eli portrait at narrative beats.
- The SQL mission screen offers a case-file overlay distinguishing query results from narrative evidence.
- The query editor and case UI retain live backend execution, hints, and scoring.
- Two new illustrations are declared in `flutter_app/pubspec.yaml` under `assets/art/story/`.

## Known limitations
- This is a source-level integration, not a verified Chrome or Android build.
- The existing practice SQL objectives still teach SELECT/FROM, WHERE and LIKE/ORDER BY; they do not query scholarship withdrawal or historical-message tables.
- New art is illustrative and the generated group image may not exactly match approved character portraits.
- SQL missions require a running Express API and MySQL; no offline APK is provided.

## Windows verification
From `backend`: `npm ci`, `npm test`, `npm start` (after configuring MySQL and `.env`).
From `flutter_app`: `flutter create . --platforms=web`, `flutter pub get`, `flutter analyze`, `flutter test`, `flutter run -d chrome`.
