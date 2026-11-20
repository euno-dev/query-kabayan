# Find-and-replace blocks: wiring the screens to the asset manifest

Also copy the contents of `additions_v0.6.zip` into your project folder (the one that contains `backend`, `flutter_app` and `docs`). It only ADDS 8 new files and replaces nothing. Apply the blocks in order. Each FIND text appears exactly once in its file (checked against the project before writing this).

## `flutter_app/lib/screens/story_screen.dart` - story: import the art widgets

**Find:**
```
import '../widgets/pixel_art.dart';
import '../widgets/pixel_ui.dart';

class _Line {
```
**Replace with:**
```
import '../widgets/game_art.dart';
import '../widgets/pixel_art.dart';
import '../widgets/pixel_ui.dart';

class _Line {
```

## `flutter_app/lib/screens/story_screen.dart` - story: each line can name its portrait key

**Find:**
```
  const _Line(this.speaker, this.text, this.sprite);
  final String speaker;
  final String text;
  final PixelSprite? sprite;
}
```
**Replace with:**
```
  const _Line(this.speaker, this.text, this.sprite, [this.character]);
  final String speaker;
  final String text;
  final PixelSprite? sprite;
  final String? character; // portrait key in art/asset_manifest.json
}
```

## `flutter_app/lib/screens/story_screen.dart` - story: Ate Liza, line 1

**Find:**
```
Society, at Tech Fair na sa Biyernes!', Sprites.ateLiza),
```
**Replace with:**
```
Society, at Tech Fair na sa Biyernes!', Sprites.ateLiza, 'ate_liza'),
```

## `flutter_app/lib/screens/story_screen.dart` - story: Kuya Migs

**Find:**
```
angan natin ng SQL para mahanap sila.', Sprites.kuyaMigs),
```
**Replace with:**
```
angan natin ng SQL para mahanap sila.', Sprites.kuyaMigs, 'kuya_migs'),
```

## `flutter_app/lib/screens/story_screen.dart` - story: the player's own portrait key

**Find:**
```
 'Sige po, ako na bahala. Let us query!', me),
```
**Replace with:**
```
 'Sige po, ako na bahala. Let us query!', me, widget.avatar == 'boy' ? 'protagonist_boy' : 'protagonist_girl'),
```

## `flutter_app/lib/screens/story_screen.dart` - story: Ate Liza, last line

**Find:**
```
ga table, then type your first query.', Sprites.ateLiza),
```
**Replace with:**
```
ga table, then type your first query.', Sprites.ateLiza, 'ate_liza'),
```

## `flutter_app/lib/screens/story_screen.dart` - story: background through the manifest

**Find:**
```
        const PixelScene(),
        Align(
          alignment: Alignment.topRight,
```
**Replace with:**
```
        const GameBackground('story_lab'),
        Align(
          alignment: Alignment.topRight,
```

## `flutter_app/lib/screens/story_screen.dart` - story: portrait through the manifest

**Find:**
```
PixelPortrait(sprite: line.sprite!, size: 96),
```
**Replace with:**
```
GamePortrait(character: line.character ?? '', fallback: line.sprite!, size: 96),
```

## `flutter_app/lib/screens/setup_screen.dart` - setup: import the art widgets

**Find:**
```
import '../widgets/pixel_art.dart';
import '../widgets/pixel_ui.dart';

class SetupScreen
```
**Replace with:**
```
import '../widgets/game_art.dart';
import '../widgets/pixel_art.dart';
import '../widgets/pixel_ui.dart';

class SetupScreen
```

## `flutter_app/lib/screens/setup_screen.dart` - setup: boy/girl portraits through the manifest (value is 'boy' or 'girl')

**Find:**
```
PixelPortrait(sprite: sprite, size: 128, selected: selected),
```
**Replace with:**
```
GamePortrait(character: 'protagonist_$value', fallback: sprite, size: 128, selected: selected),
```

## `flutter_app/lib/screens/setup_screen.dart` - setup: background through the manifest

**Find:**
```
        const PixelScene(),
        Container(color: const Color(0xAA140F22)),
```
**Replace with:**
```
        const GameBackground('setup'),
        Container(color: const Color(0xAA140F22)),
```

## `flutter_app/lib/screens/home_screen.dart` - title: import (pixel_art is no longer used directly here)

**Find:**
```
import '../widgets/pixel_art.dart';
```
**Replace with:**
```
import '../widgets/game_art.dart';
```

## `flutter_app/lib/screens/home_screen.dart` - title: background through the manifest

**Find:**
```
const PixelScene(),
```
**Replace with:**
```
const GameBackground('title'),
```

## `flutter_app/lib/screens/complete_screen.dart` - complete: import

**Find:**
```
import '../widgets/pixel_art.dart';
```
**Replace with:**
```
import '../widgets/game_art.dart';
```

## `flutter_app/lib/screens/complete_screen.dart` - complete: background through the manifest

**Find:**
```
const PixelScene(),
```
**Replace with:**
```
const GameBackground('complete'),
```

## `database/00_create_databases_and_users.sql` - SQL 00: comment said 'both' but each password appears twice

**Find:**
```
replace both CHANGE_ME_... passwords below, then use the
```
**Replace with:**
```
replace all four CHANGE_ME_... lines below (two per password), then use the
```
## `README.md` - pointer to the new docs

**Find:**
```
**Start here: `docs/SETUP_WINDOWS.md`.**
```
**Replace with:**
```
**Start here: `docs/SETUP_WINDOWS.md`.**

Adding art: see `docs/ART_SETUP.md` (one manifest file, `art/asset_manifest.json`). What changed in v0.6: `docs/CHANGES_v0.6.md`.
```

## `flutter_app/pubspec.yaml` - markers the generator manages (add at the very end of the file)

**Find:**
```
flutter:
  uses-material-design: true
```
**Replace with:**
```
flutter:
  uses-material-design: true
  # ART-ASSETS-BEGIN (generated by tools/gen_assets.js; do not edit between these markers)
  # ART-ASSETS-END
```

