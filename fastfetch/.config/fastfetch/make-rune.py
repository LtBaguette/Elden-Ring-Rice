#!/usr/bin/env python3
"""Make fastfetch's Great Rune logo from a source picture.

Usage: make-rune.py SOURCE.png OUTPUT.png [keep|gold]
  e.g. make-rune.py ~/.local/share/elden-rice/fastfetch-rune-source.png \
                    ~/.local/share/elden-rice/fastfetch-rune.png

Modes:
  keep (default)  for a picture of the glowing rune on a dark background (the game art):
                  the dark background becomes transparent, the rune keeps its own colours.
                  How: the background is estimated per pixel (it is uneven: darker centre,
                  lighter corners), and each pixel's opacity is how much brighter it is
                  than that background. Colours are then "un-mixed" from the background so
                  the glow looks right on any dark terminal.
  gold            for a grey rune on a transparent background: recolours it by brightness,
                  dark detail -> dark gold, light haze -> bright gold.
Both modes trim the empty border, so `width` in config.jsonc sizes the rune itself
(the picture keeps its shape: fastfetch is given only a width, so the circle stays round).
Needs python-pillow and python-numpy.
"""
import sys

import numpy as np
from PIL import Image, ImageFilter

src, out = sys.argv[1], sys.argv[2]
mode = sys.argv[3] if len(sys.argv) > 3 else "keep"
im = Image.open(src).convert("RGBA")

if mode == "keep":
    # screenshots often have a thin bright line at the edge: shave 6 px off each side
    im = im.crop((6, 6, im.width - 6, im.height - 6))
    rgb = im.convert("RGB")
    # background = local minimum (removes the thin rune), smoothed into a soft gradient
    bg_img = rgb.filter(ImageFilter.MinFilter(31)).filter(ImageFilter.GaussianBlur(24))
    img = np.asarray(rgb, dtype=np.float32)
    bg = np.asarray(bg_img, dtype=np.float32)
    # opacity: brightness above the background; 6 = noise floor, 150 = fully opaque
    diff = (img - bg).max(axis=2)
    alpha = np.clip((diff - 6) / 150, 0, 1)
    # un-mix: pixel = colour*alpha + bg*(1-alpha)  ->  colour = (pixel - bg*(1-alpha)) / alpha
    a = alpha[..., None]
    colour = np.where(a > 0.01, (img - bg * (1 - a)) / np.maximum(a, 0.01), 0)
    rgba = np.dstack([np.clip(colour, 0, 255), alpha * 255]).astype(np.uint8)
    im = Image.fromarray(rgba, "RGBA")

elif mode == "gold":
    # gold ramp (Golden theme: primary_dark, gold, gold_hi)
    stops = [(0.0, (0x8a, 0x6d, 0x1f)), (0.55, (0xc9, 0xa2, 0x27)), (1.0, (0xf0, 0xc7, 0x5e))]

    def ramp(t):
        for (t0, c0), (t1, c1) in zip(stops, stops[1:]):
            if t <= t1:
                k = (t - t0) / (t1 - t0)
                return tuple(round(x + (y - x) * k) for x, y in zip(c0, c1))
        return stops[-1][1]

    lum = im.convert("L")
    lo, hi = lum.getextrema()
    lut = [ramp((v - lo) / max(hi - lo, 1)) for v in range(256)]
    r, g, b = (lum.point([lut[v][i] for v in range(256)]) for i in range(3))
    im = Image.merge("RGBA", (r, g, b, im.getchannel("A")))

else:
    sys.exit(f"unknown mode {mode!r} (use keep or gold)")

# trim the empty border (pixels under ~12% opacity count as empty, so leftover faint
# background specks don't stop the trim)
im = im.crop(im.getchannel("A").point(lambda v: 255 if v > 30 else 0).getbbox())
im.save(out)
print(f"wrote {out} ({im.width}x{im.height})")
