#!/usr/bin/env python3
"""Turn a pencil drawing (dark lines on light paper) into a fastfetch logo:
the paper becomes transparent and the lines are recoloured, so it sits on the dark terminal.

Usage: make-logo.py SOURCE.png OUTPUT.png [#rrggbb]
  e.g. make-logo.py ~/.local/share/elden-rice/blade-source.png \
                    ~/.local/share/elden-rice/fastfetch-logo.png
Colour defaults to parchment (#ecdcbc, the themes' `fg`). Needs python-pillow.
"""
import sys
from PIL import Image, ImageChops, ImageFilter, ImageOps

src, out = sys.argv[1], sys.argv[2]
colour = sys.argv[3] if len(sys.argv) > 3 else "#ecdcbc"

grey = ImageOps.grayscale(Image.open(src).convert("RGB"))

# The paper isn't evenly lit (darker towards the edges). Estimate the paper brightness at
# every point by "closing" over the lines (max filter = erase thin dark strokes) and blurring,
# then measure each pixel's darkness relative to its local paper -> ink amount 0..255.
paper = grey.filter(ImageFilter.MaxFilter(31)).filter(ImageFilter.GaussianBlur(20))
ink = ImageChops.subtract(paper, grey)            # paper - pixel: 0 on paper, high on lines

# stretch the contrast: faint shading stays faint, solid strokes become fully opaque
alpha = ink.point(lambda v: 0 if v < 16 else min(255, int((v - 16) * 1.5)))

# ignore an 8 px margin: scans/photos often have a dark frame line at the very edge
w, h = alpha.size
frame = Image.new("L", alpha.size, 0)
frame.paste(255, (8, 8, w - 8, h - 8))
alpha = ImageChops.multiply(alpha, frame)

logo = Image.new("RGBA", grey.size, colour)
logo.putalpha(alpha)
# trim empty borders (bounding box of clearly visible strokes, plus a few px of air)
x0, y0, x1, y1 = alpha.point(lambda v: 255 if v > 30 else 0).getbbox()
logo = logo.crop((max(0, x0 - 4), max(0, y0 - 4), min(w, x1 + 4), min(h, y1 + 4)))
logo.save(out)
print(f"{out}: {logo.size[0]}x{logo.size[1]}")
