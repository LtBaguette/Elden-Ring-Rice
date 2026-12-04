#!/usr/bin/env python3
"""Make fastfetch's Great Rune logo from the grey source picture.

Usage: make-rune.py SOURCE.png OUTPUT.png [original|gold]
  e.g. make-rune.py ~/.local/share/elden-rice/fastfetch-rune-source.png \
                    ~/.local/share/elden-rice/fastfetch-rune.png

What it does:
  1. trims the empty transparent border (so `width` in config.jsonc sizes the rune itself)
  2. recolours by brightness, keeping the transparency, so the shading stays visible:
     original (default) = the game rune's colours (as in waybar's malenia-rune.png):
                          dark petals -> scarlet, light haze -> pale cream
     gold               = dark detail -> dark gold, light haze -> bright gold
Needs python-pillow.
"""
import sys
from PIL import Image

# colour ramps: (brightness 0..1, colour); brightness between stops is blended
RAMPS = {
    # sampled from the in-game rune: scarlet rot petals, rose-beige glow, cream haze
    "original": [(0.0, (0x7a, 0x2a, 0x22)), (0.35, (0xb8, 0x50, 0x3c)),
                 (0.7, (0xc9, 0x9a, 0x82)), (1.0, (0xf0, 0xe0, 0xc8))],
    # Golden theme: primary_dark, gold, gold_hi
    "gold": [(0.0, (0x8a, 0x6d, 0x1f)), (0.55, (0xc9, 0xa2, 0x27)), (1.0, (0xf0, 0xc7, 0x5e))],
}
STOPS = RAMPS[sys.argv[3] if len(sys.argv) > 3 else "original"]


def ramp(t):
    for (t0, c0), (t1, c1) in zip(STOPS, STOPS[1:]):
        if t <= t1:
            k = (t - t0) / (t1 - t0)
            return tuple(round(a + (b - a) * k) for a, b in zip(c0, c1))
    return STOPS[-1][1]


src, out = sys.argv[1], sys.argv[2]
im = Image.open(src).convert("RGBA")
im = im.crop(im.getchannel("A").getbbox())

lum = im.convert("L")
lo, hi = lum.getextrema()
lut = [ramp((v - lo) / max(hi - lo, 1)) for v in range(256)]
r, g, b = (lum.point([lut[v][i] for v in range(256)]) for i in range(3))
Image.merge("RGBA", (r, g, b, im.getchannel("A"))).save(out)
print(f"wrote {out} ({im.width}x{im.height})")
