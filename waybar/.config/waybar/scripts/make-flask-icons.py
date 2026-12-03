#!/usr/bin/env python3
"""Build the waybar battery icons: a golden flask that fills up from the bottom.

    make-flask-icons.py SOURCE.png OUT_DIR

Writes OUT_DIR/flask-0.png, flask-10.png ... flask-100.png (96x96, transparent).
SOURCE is the flask artwork (full flask) with a transparent background. Below the
level the artwork is shown as-is; above it the flask is drained to dim grey glass.
SOURCE is game art, so it and the generated icons live outside the repo
(~/.local/share/elden-rice/); only this script is tracked. Needs python-pillow.
"""
import os
import sys

from PIL import Image, ImageEnhance

SOLID_ALPHA = 200             # pixels less opaque than this (smoke, shadow, glow) are dropped
SURFACE = (255, 236, 170)     # bright line on top of the liquid, so the level reads at small size
SIZE = 96

src, out_dir = sys.argv[1], sys.argv[2]
os.makedirs(out_dir, exist_ok=True)

im = Image.open(src).convert("RGBA")
# Keep only the solid flask, then crop to it and pad to a square
alpha = im.getchannel("A").point(lambda a: 255 if a >= SOLID_ALPHA else 0)

# Drop loose sparkles: keep only the biggest connected blob of solid pixels (the flask)
W, H = alpha.size
ap, seen, best = alpha.load(), set(), set()
for sy in range(H):
    for sx in range(W):
        if ap[sx, sy] and (sx, sy) not in seen:
            blob, stack = set(), [(sx, sy)]
            seen.add((sx, sy))
            while stack:
                x, y = stack.pop()
                blob.add((x, y))
                for n in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                    if 0 <= n[0] < W and 0 <= n[1] < H and ap[n] and n not in seen:
                        seen.add(n)
                        stack.append(n)
            if len(blob) > len(best):
                best = blob
for y in range(H):
    for x in range(W):
        if ap[x, y] and (x, y) not in best:
            ap[x, y] = 0
im.putalpha(alpha)
im = im.crop(alpha.getbbox())
side = max(im.size)
sq = Image.new("RGBA", (side, side))
sq.paste(im, ((side - im.width) // 2, (side - im.height) // 2))
im = sq
w, h = im.size

# "Empty" flask: drained of colour and darkened
empty = ImageEnhance.Brightness(ImageEnhance.Color(im).enhance(0.1)).enhance(0.45)

# Width of the flask on each row; liquid fills rows from the bottom by area,
# so 50% means half of the flask's glass is filled, not half its height
a = im.getchannel("A").load()
widths = [sum(1 for x in range(w) if a[x, y]) for y in range(h)]
total = sum(widths)
line = max(2, h // 80)

for level in range(0, 101, 10):
    target, acc, surface_y = total * level / 100, 0, h
    for y in reversed(range(h)):
        if acc >= target:
            break
        acc += widths[y]
        surface_y = y

    frame = empty.copy()
    if level > 0:
        frame.paste(im.crop((0, surface_y, w, h)), (0, surface_y))   # the filled part
        if level < 100:                                              # bright liquid surface
            fp, ip = frame.load(), im.load()
            for y in range(surface_y, min(h, surface_y + line)):
                for x in range(w):
                    if ip[x, y][3]:
                        fp[x, y] = SURFACE + (255,)
    frame.resize((SIZE, SIZE), Image.LANCZOS).save(os.path.join(out_dir, f"flask-{level}.png"))

print(f"wrote 11 icons to {out_dir}")
