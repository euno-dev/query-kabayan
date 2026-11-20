# Query, Kabayan! — Landscape Visual + Audio PC Test

This project is the **existing 20-mission Flutter/Express/MySQL game**, with a 1280×720 landscape UI redesign and user-supplied sound integrated. It is **source-ready for testing**, not a certified release: Flutter/Chrome and live MySQL were not available in the packaging environment.

## Reuse your existing database safely

**If your existing database contains 20 challenges, do NOT rerun any database setup, seed, or upgrade scripts.** Check in MySQL Workbench:

```sql
SELECT COUNT(*) AS mission_count FROM sql_game_app.challenges;
```

Expected: `20`. Your existing saved progress remains in the application database. If it shows `3`, back up **both** databases first, then use `database/06_upgrade_to_20_missions.sql` as instructed in `docs/FINAL_20_MISSION_VERIFICATION.md`; the upgrade resets old mission progress. Do **not** run the destructive initial schema scripts against a database containing progress without a backup.

## Windows/VS Code commands

Extract ZIP. Open the **inner** `filipino_sql_game` folder in VS Code. Your existing private `backend/.env` does **not** come in this ZIP: copy it yourself from your prior working project, or copy `.env.example` to `.env` and supply the passwords you created locally. Never upload `.env`.

**Terminal 1 (Express)**

```powershell
cd backend
npm.cmd ci
npm.cmd test
npm.cmd start
```

Confirm `http://127.0.0.1:3000/api/health` reports both databases as `ok`. Leave terminal 1 open.

**Terminal 2 (Flutter)**

```powershell
cd flutter_app
flutter create . --platforms=web
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

`flutter create` generates missing web platform files; it is necessary just once. If it generates the default Flutter counter-app test, remove **only that generated** `test/widget_test.dart` (never delete the project's existing tests).

If you are in the `backend` folder in terminal 2, first run `cd ..\flutter_app` instead of `cd flutter_app`.

## What's different

- One **1280×720 16:9** logical game stage; preserves composition on web, phones, tablets. Portrait device windows display a rotate prompt. The Flutter runtime requests landscape on native platforms when supported.
- New central title composition; Gabo and Jodi no longer overlap with the menu.
- Bigger left/right story portraits anchored to the bottom edge; central bottom dialogue panel and improved scrapbook photo display.
- Backgrounds persist through each scene until the story explicitly changes location; flashbacks are tinted and fade between locations.
- Pixelify Sans for story/UI, Space Mono for SQL editor, midnight/plum/gold/lavender/coral palette. Uses the `google_fonts` package; a first-time online run may be needed to download fonts into the device cache. Offline fallback remains readable.
- Ms. Liza gets six expressive portrait variants and mentor commentary on the SQL screen. Miguel's original portrait has been sharpened/upscaled while keeping his recognizable appearance.
- A gentle incorrect-query shake (can be disabled) and attempts represented by hearts; the actual backend attempt/score rules are unchanged. Network outages do not consume attempts.
- All supplied audio is integrated: menu, gameplay, emotional, results, resolution music, clicks, correct and incorrect effects. Music and SFX have separate controls via SETTINGS.
- Fade/slide transitions across screen changes, and cross-faded story scene backgrounds. No skip-story control.

## Playtest checklist

1. Check **menu title/portrait** alignment and connection status; RETRY is absent when green.
2. Test START GAME; character selection is **Gabo or Jodi only**, and neither name is editable.
3. Verify normal story portrait positions, speaker nameplate, large dialogue, typewriter toggle, LOG and choices.
4. Verify group photograph in the prologue fits the central viewing area; flashback location stays stable from line to line.
5. Enter Mission 1; check the Ms. Liza mentor panel, schema modal, keyboard input and query results.
6. Submit a wrong SQL query **on purpose**; check screen shake, sound, heart/attempt change, Ms. Liza expression, and no charge for a backend connectivity error.
7. Submit a correct query; check correct-answer sound, clue reveal, Continue Story and scoring.
8. Open SETTINGS; adjust music/SFX sliders, reduce motion and verify shakes stop.
9. Confirm the entire 20-mission campaign advances and the epilogue only appears after Mission 20.
10. Test the browser at 16:9 and a narrower landscape aspect ratio to confirm letterboxing without cropped artwork.

## If something fails

Send the **first red error** from `flutter analyze` / `flutter run`, along with a screenshot. These changes were statically checked but **not compiled in this environment**, so do not assume an untested platform passed. Capture actual errors before editing database data.

## Audio/rights note

Tracks came from `bg-musics_SQL Game.zip`, supplied by the project owner. Rights for redistribution/publishing were **not verified**. Do not publish a public download until you confirm you may use these tracks.
