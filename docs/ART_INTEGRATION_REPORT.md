# DAVSU artwork integration and game review

## Changes
- Integrated 9 environment backgrounds, 12 protagonist expression portraits, 6 NPC portraits, 6 NPC full-body images, and 12 campus object images.
- Connected Flutter asset manifest and generated asset paths via tools/gen_assets.js.
- Renamed playable protagonists in UI to Gabo and Jodi; retained boy/girl avatar values for backend database compatibility.
- Updated opening story setting to DAVSU, and supporting speakers to Ms. Liza Reyes and Miguel Santos.
- New player selection defaults name to Gabo or Jodi and permits custom name entry (backend retains this option).
- NPC/object files are included for future scene placement, but currently not rendered as independent interactive objects.

## State of game
- Flutter Web prototype: home -> character setup -> story -> SQL missions -> completion.
- Backend: Express API and MySQL schemas/seeds included; requires configured MySQL and environment settings.
- Visual integration: backgrounds and portraits are wired; walking cycles and NPC placement are not yet implemented.
- Art quality: character and NPC cutouts are provisional, not manually pixel-perfect cleaned.
- No Flutter SDK in inspection environment: cannot claim runtime rendering, responsive behavior, or Flutter test pass.
- Existing SQL gameplay and backend logic left unchanged.

## Verification
Run `node tools/gen_assets.js --check`, `flutter pub get`, `flutter analyze`, and `flutter test` from the appropriate directories. Run backend `npm test` and configure MySQL before end-to-end testing.
