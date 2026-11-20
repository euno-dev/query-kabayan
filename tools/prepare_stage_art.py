"""Developer-only stage export: remove transparent margins from approved portraits.
Not required to run the game; generated PNGs are committed under art/staged and copied by gen_assets.js.
Dependencies: Pillow, scipy (optional, only for reconstructing Miguel's earlier reference).
"""
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / 'art'
DST = SRC / 'staged'
DST.mkdir(parents=True, exist_ok=True)

refs = {}
for name in ('gabo', 'jodi'):
    for p in (SRC / 'characters'/name/'expressions').glob('*.png'):
        refs[f'{name}_{p.stem.split("_portrait_")[1]}'] = p
for p in (SRC/'npcs').glob('npc_ms_liza_reyes*.png'):
    suffix = p.stem.replace('npc_ms_liza_reyes','').strip('_') or 'neutral'
    if suffix == 'portrait': suffix = 'neutral'
    refs[f'liza_{suffix}'] = p
for srcname, out in [('npc_miguel_santos_portrait.png','miguel_neutral'),('npc_eli_portrait.png','eli_neutral'),
                     ('npc_cara_dela_cruz_portrait.png','cara_neutral'),('npc_aling_nene_portrait.png','nene_neutral')]:
    p = SRC/'npcs'/srcname
    if p.exists(): refs[out] = p

for stem, src in refs.items():
    im = Image.open(src).convert('RGBA')
    alpha = im.getchannel('A')
    # Ignore alpha=1 compression noise at the corner, retain artistic edges.
    threshold = alpha.point(lambda a: 255 if a > 8 else 0)
    box = threshold.getbbox()
    if box is None: continue
    # Two transparent border pixels keep edge antialiasing intact, while the
    # trimmed canvas lets Flutter anchor the *visible* character to the bottom.
    l,t,r,b = box
    l=max(0,l-2); t=max(0,t-2); r=min(im.width,r+2); b=min(im.height,b+1)
    im.crop((l,t,r,b)).save(DST/f'{stem}.png',optimize=True)
    print(stem, im.size, (l,t,r,b), '->', Image.open(DST/f'{stem}.png').size)
