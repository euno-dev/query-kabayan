# Story artwork integration — Phase 3 (2026-11-19)

## Changes
- New original cinematic sunset background wired to the title and opening story through the existing asset manifest.
- New Eli portrait wired to the letter reveal in Chapter 3.
- Reworked the title into responsive, layered Flutter widgets with gold typography, atmospheric overlay, and real backend health/retry controls.
- Chapter 3 uses the existing night campus background.
- Existing approved Gabo/Jodi portraits, backend, SQL missions, scoring and progression were not changed.

## Important limitations
- This is a first art integration pass, not the full storyboard asset set. Old group photograph, rainy scene, letter prop and memorial illustration remain to be created as individual production assets.
- Title background is a newly generated DAVSU-inspired fictional campus scene; it has no embedded UI or text.
- Flutter SDK and MySQL runtime are unavailable in the build environment; visual fit and compilation must be tested on a Flutter-equipped computer.
- Run `node tools/gen_assets.js` after any subsequent art manifest changes.
