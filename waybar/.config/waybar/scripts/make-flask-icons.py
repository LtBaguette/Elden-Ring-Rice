#!/usr/bin/env python3
"""Build the waybar battery icons: a flask whose bulb fills with crimson liquid.

    make-flask-icons.py SOURCE.png OUT_DIR

Writes OUT_DIR/flask-0.png, flask-10.png ... flask-100.png (96x96, transparent).
SOURCE is the flask artwork with a transparent background. It's game art, so it and
the generated icons live outside the repo (~/.local/share/elden-rice/); only this
script is tracked. Needs python-pillow. Re-run it if you change the look below.
"""
import os
import sys

from PIL import Image, ImageEnhance

LIQUID = (196, 34, 40)        # crimson
SURFACE = (255, 196, 120)     # bright line on top of the liquid, so the level reads at small size
SIZE = 96

src, out_dir = sys.argv[1], sys.argv[2]
os.makedirs(out_dir, exist_ok=True)

im = Image.open(src).convert("RGBA")
# Crop to the flask (ignoring the faint glow), pad to a square
bbox = im.getchannel("A").point(lambda a: 255 if a > 60 else 0).getbbox()
im = im.crop(bbox)
side = max(im.size)
sq = Image.new("RGBA", (side, side))
sq.paste(im, ((side - im.width) // 2, (side - im.height) // 2))
im = sq
w, h = im.size
px = im.load()

# Solid part of the flask = where liquid may go
solid = [[px[x, y][3] > 200 for x in range(w)] for y in range(h)]
widths = [sum(row) for row in solid]

# The bulb starts below the neck's narrowest point (searched in the middle third)
mid = range(h // 4, h * 2 // 3)
neck = min((y for y in mid if widths[y] > 0), key=lambda y: widths[y])
bulb_rows = list(range(neck, h))
bulb_area = sum(widths[y] for y in bulb_rows)

# "Empty" base: the flask dimmed and desaturated
empty = ImageEnhance.Brightness(ImageEnhance.Color(im).enhance(0.35)).enhance(0.6)

for level in range(0, 101, 10):
    # Find the row where the liquid surface sits: fill rows from the bottom
    # until `level`% of the bulb's area is covered
    target, acc, surface_y = bulb_area * level / 100, 0, h
    for y in reversed(bulb_rows):
        if acc >= target:
            break
        acc += widths[y]
        surface_y = y

    frame = empty.copy()
    fp = frame.load()
    if level > 0:
        for y in range(surface_y, h):
            for x in range(w):
                if not solid[y][x]:
                    continue
                r, g, b, a = px[x, y]
                lum = (r + g + b) / 765           # keep the artwork's texture
                col = SURFACE if y - surface_y < max(2, h // 90) else LIQUID
                k = 0.45 + 0.75 * lum
                fp[x, y] = tuple(min(255, int(c * k)) for c in col) + (a,)
    frame.resize((SIZE, SIZE), Image.LANCZOS).save(os.path.join(out_dir, f"flask-{level}.png"))

print(f"wrote 11 icons to {out_dir} (neck at row {neck} of {h})")
