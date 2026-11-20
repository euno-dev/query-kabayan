# Adding the art (one file to edit)

All pictures (backgrounds, character portraits, dialogue cards) are loaded through ONE file: `art/asset_manifest.json`.
Until you add art, every screen shows the built-in placeholder, so the game always runs.

## Steps (Windows PowerShell, from the project root)
1. Put the image files anywhere under `art/` (for example `art/backgrounds/title.png`, `art/portraits/ate_liza_happy.png`). Allowed: `.png`, `.webp`, `.jpg`.
2. Open `art/asset_manifest.json` and replace `null` with the path **relative to the `art/` folder**, using forward slashes:
   `"title": "backgrounds/title.png"`
3. Run `node tools\gen_assets.js`. It checks every path, copies the files into the Flutter app (and the React Native app once `rn_app/` exists), rewrites `flutter_app/lib/asset_paths.dart`, and updates the asset list in `flutter_app/pubspec.yaml` between the ART-ASSETS markers.
4. `cd flutter_app`, then `flutter pub get`, then `flutter run -d chrome`.

`node tools\gen_assets.js --check` only validates, and changes nothing. If a path is wrong or a file is missing, it prints exactly which one and writes nothing.

## Keys the screens use today
- Backgrounds: `title` (title screen), `setup` (character creation), `story_lab` (story scenes), `complete` (mission complete). `mission` is reserved for the SQL screen layout and is not used yet.
- Portraits: `protagonist_boy`, `protagonist_girl`, `ate_liza`, `kuya_migs`, each with `neutral`, `talk`, `happy`, `surprised`, `worried`, `thinking`. A missing expression falls back to that character's `neutral` art. `neutral` is required.
- Cards: `dialogue_box` and `nameplate` are listed but NOT wired into the screens yet: they need a decision on how the frame scales (stretch, tile, or 9-slice) once the real image sizes are known.
- You can add new keys freely (lowercase letters, digits, underscore), but a screen only shows a key it asks for, so a new key also needs a small code change.

## Notes
- Do not edit `flutter_app/assets/art/` or `flutter_app/lib/asset_paths.dart` by hand: they are rebuilt by the generator.
- Pixel art stays crisp (no smoothing). Images are scaled to cover the screen, so a 16:9 background fits best.
- Real portraits are drawn at 1.5 times the placeholder's size; final sizing will be tuned when the art arrives.
