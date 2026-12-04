#!/usr/bin/env python3
"""Cut the glowing rune arc out of a screenshot, for waybar's centre button.

    make-rune-arc.py SOURCE.png OUT_DIR

SOURCE is the user's screenshot of the rune arc on a black background. The arc is light
on black, so brightness becomes transparency: black -> see-through, the glow stays
(like the "screen" blend mode). The faint dark figure behind it is dropped by ignoring
everything darker than FLOOR, and the top/bottom edges of the crop are faded so no box shows.
A soft dark shadow (blurred copy of the shape) goes under the glow so it stays readable
over bright wallpapers.
Writes OUT_DIR/rune-arc.png and rune-arc-hover.png (brighter, used on mouse-over).
SOURCE is game art, so it and the results live outside the repo
(~/.local/share/elden-rice/); only this script is tracked. Needs python-pillow.
"""
import os
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter

CROP = (165, 205, 560, 282)   # the arc in the 707x434 screenshot (left, top, right, bottom)
FLOOR = 22                    # brightness (0-255) treated as black: hides the dim figure
MARGIN = 6                    # transparent padding around the result (room for the shadow)
SHADOW = 0.75                 # darkness of the shadow under the glow (0 = none)

src, out_dir = sys.argv[1], sys.argv[2]
os.makedirs(out_dir, exist_ok=True)
im = Image.open(src).convert("RGB").crop(CROP)
w, h = im.size


def cut(img, gain):
    """Brightness -> alpha. Colour is divided by alpha so it composites back to the
    same look over black, but shows the arc's real colour over anything else."""
    r, g, b = img.split()
    lum = ImageChops.lighter(ImageChops.lighter(r, g), b)
    alpha = lum.point(lambda v: 0 if v <= FLOOR else min(255, int((v - FLOOR) * 255 / (255 - FLOOR) * gain)))
    # fade out towards the top and bottom of the crop, so nothing ends in a straight line;
    # the sides are left alone (the crop is wider than the arc, so its tips stay whole)
    mask = Image.new("L", (w, h), 0)
    ImageDraw.Draw(mask).rectangle((-20, 4, w + 20, h - 4), fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(4))
    alpha = ImageChops.multiply(alpha, mask)
    px_rgb, px_a = img.load(), alpha.load()
    out = Image.new("RGBA", (w + 2 * MARGIN, h + 2 * MARGIN), (0, 0, 0, 0))
    po = out.load()
    for y in range(h):
        for x in range(w):
            a = px_a[x, y]
            if a == 0:
                continue
            cr, cg, cb = px_rgb[x, y]
            m = max(cr, cg, cb, 1)
            k = min(255 / m, 1.6) * gain      # lift the colour towards full brightness
            po[x + MARGIN, y + MARGIN] = (min(255, int(cr * k)), min(255, int(cg * k)), min(255, int(cb * k)), a)
    # dark halo underneath: the shape's alpha, blurred, in black
    halo_a = out.getchannel("A").filter(ImageFilter.GaussianBlur(6)).point(lambda v: min(255, int(v * 1.8 * SHADOW)))
    shadow = Image.new("RGBA", out.size, (8, 5, 3, 0))
    shadow.putalpha(halo_a)
    shadow.alpha_composite(out)
    # trim to the visible arc and pad evenly, so it sits centred in the bar
    box = shadow.getchannel("A").point(lambda v: 255 if v > 8 else 0).getbbox()
    shadow = shadow.crop(box)
    padded = Image.new("RGBA", (shadow.width + 2 * MARGIN, shadow.height + 2 * MARGIN), (0, 0, 0, 0))
    padded.alpha_composite(shadow, (MARGIN, MARGIN))
    return padded


cut(im, 1.0).save(os.path.join(out_dir, "rune-arc.png"))
cut(im, 1.35).save(os.path.join(out_dir, "rune-arc-hover.png"))
print("wrote rune-arc.png and rune-arc-hover.png to", out_dir)
