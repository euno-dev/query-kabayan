# Story Phase 2 — narrative interludes and epilogue

## Changes
- Added five dialogue beats after Mission 1 (roster) and seven after Mission 2 (third-year WHERE filter).
- Added nine dialogue beats after Mission 3 (surname LIKE/ORDER BY filter), including Miguel's withheld letter, the disclosure of Eli's death, and a transition into the epilogue.
- Updated `GameRoot` to display each post-mission scene after the mission is completed or its solution revealed. Next mission follows the interlude. Existing mission and backend interfaces remain unchanged.
- Rewrote the final screen to conclude the friendship story and connect Eli's legacy to helping students.

## Evidence integrity
- The SQL missions continue to execute against the **existing** practice tables and compare real MySQL results.
- The personal letter and testimony are explicitly story dialogue, NOT SQL query results.
- Existing queries do not prove scholarship tampering, a disappearance, or cause of death. Those allegations are deliberately not asserted as database findings.
- This phase adds no tables or data migrations. Future archival SQL challenges would require synchronized database schema, seed, challenge expectations, tests, and documentation updates.

## Tests
- `npm test` run in extracted backend: 59/64 passed; 5 startup tests failed because installed dependencies are unavailable in this environment (`dotenv` missing).
- Flutter SDK unavailable; no `flutter analyze`, `flutter test`, Chrome playthrough, or MySQL verification performed.

## Windows checks
1. In `backend`, run `npm ci` and `npm test`.
2. Initialize fresh MySQL databases per `docs/SETUP_WINDOWS.md`, then run `npm start`.
3. In `flutter_app`, run `flutter create . --platforms=web`, `flutter pub get`, `flutter analyze`, `flutter test`, `flutter run -d chrome`.
4. Play each mission and verify its post-mission scene, then epilogue. Test Continue with saved progress.

## Remaining
- Visual assets for Eli, old group photograph, rainy campus, letter, memorial, and title screen are NOT integrated in this phase.
- Dialogue duration is not yet measured; 30–45 minutes remains a target, not verified.
- The narrative's scholarship-history thread is deferred until backed by real queryable data.
