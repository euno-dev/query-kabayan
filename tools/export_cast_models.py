"""Build the dialogue sprites from the fixed cast model sheets."""
import json
from pathlib import Path
from PIL import Image, ImageDraw

ART = Path(__file__).resolve().parents[1] / "art"
MODELS = ART / "models"
OUTPUT = ART / "cast"
# At the 600px dialogue height each sprite pixel occupies two stage pixels.
BUST_HEIGHT = 300
INK_COLORS = 64
MOODS = {
    "gabo": ["neutral", "happy", "thinking", "worried", "surprised", "talking"],
    "jodi": ["neutral", "happy", "thinking", "worried", "surprised", "talking"],
    "liza": ["neutral", "happy", "thinking", "worried", "disappointed", "celebrating"],
}


def export(image, name, palette=None, height=BUST_HEIGHT):
    rgba = image.convert("RGBA")
    mask = rgba.getchannel("A").point(lambda a: 255 if a > 64 else 0)
    # In an expression atlas a neighboring shoulder can cross the cell edge.
    seed = (mask.width // 2, mask.height * 2 // 3)
    if mask.getpixel(seed) == 255:
        ImageDraw.floodfill(mask, seed, 128)
        mask = mask.point(lambda a: 255 if a == 128 else 0)
    bounds = mask.getbbox()
    if not bounds:
        raise ValueError(f"Empty portrait: {name}")
    rgba.putalpha(mask)
    bust = rgba.crop(bounds)
    width = round(bust.width * height / bust.height)
    # Box averaging preserves narrow details within each logical pixel.
    sprite = bust.resize((width, height), Image.Resampling.BOX)
    alpha = sprite.getchannel("A").point(lambda a: 255 if a >= 140 else 0)
    rgb = sprite.convert("RGB")
    if palette is None:
        opaque = [color for color, visible in zip(rgb.getdata(), alpha.getdata()) if visible]
        swatch = Image.new("RGB", (len(opaque), 1))
        swatch.putdata(opaque)
        # Tiny clips would otherwise lose their identity in the skin and hair ramp.
        accents = [(255, 214, 74), (85, 173, 211), (186, 64, 73)] if name.startswith("jodi_") else []
        palette = swatch.quantize(colors=INK_COLORS - len(accents))
        if accents:
            colors = palette.getpalette()[:3 * (INK_COLORS - len(accents))]
            colors.extend(component for accent in accents for component in accent)
            palette.putpalette(colors)
    ink = rgb.quantize(palette=palette, dither=Image.Dither.NONE).convert("RGBA")
    ink.putalpha(alpha)
    ink.save(OUTPUT / f"{name}.png")
    return palette


def export_selection():
    # One palette for the two approved masters. Reserve small costume accents.
    portraits = {p.stem: Image.open(p).convert("RGBA") for p in sorted((MODELS / "selection").glob("*.png"))}
    samples = Image.new("RGB", (512, 256))
    for index, portrait in enumerate(portraits.values()):
        sample = portrait.resize((256, 256), Image.Resampling.BOX)
        samples.paste(sample, (index * 256, 0), sample)
    accents = [255, 214, 74, 85, 173, 211, 186, 64, 73]
    palette = samples.quantize(colors=93)
    palette.putpalette(palette.getpalette()[:93 * 3] + accents)
    for name, portrait in portraits.items():
        export(portrait, f"{name}_front", palette, height=432)


def export_facing():
    manifest_file = ART / "asset_manifest.json"
    manifest = json.loads(manifest_file.read_text("utf8"))
    for character, poses in manifest["portraits"].items():
        for mood, source in list(poses.items()):
            if mood.endswith("_left") or not source:
                continue
            path = Path(source)
            if character in ("jodi", "protagonist_girl"):
                facing = path
            else:
                facing = path.with_stem(path.stem + "_left")
                with Image.open(ART / path) as portrait:
                    portrait.transpose(Image.Transpose.FLIP_LEFT_RIGHT).save(ART / facing)
            poses[mood + "_left"] = facing.as_posix()
    manifest_file.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", "utf8")


def main():
    OUTPUT.mkdir(exist_ok=True)
    export_selection()
    palettes = {}
    for model in sorted(MODELS.glob("*.png")):
        character = model.stem
        if character.endswith("_expressions") or character == "eli":
            continue
        with Image.open(model) as original:
            palettes[character] = export(original, f"{character}_neutral")
    for character, moods in MOODS.items():
        with Image.open(MODELS / f"{character}_expressions.png") as sheet:
            for index, mood in enumerate(moods[1:], 1):
                row, col = divmod(index, 3)
                cell = sheet.crop((col * sheet.width // 3, row * sheet.height // 2,
                                   (col + 1) * sheet.width // 3, (row + 1) * sheet.height // 2))
                export(cell, f"{character}_{mood}", palettes[character])

    export_facing()


if __name__ == "__main__":
    main()

