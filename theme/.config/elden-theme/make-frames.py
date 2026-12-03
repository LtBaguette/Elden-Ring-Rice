#!/usr/bin/env python3
"""Draw the ornate UI frame pieces for every theme, in that theme's colours.

    python3 ~/.config/elden-theme/make-frames.py

For each theme folder (golden/, scarlet-rot/, ...) reads palette.css and writes
<theme>/frame/:
    panel.svg/.png         9-slice frame: chamfered corners, gold outer line, black hairline,
                           faint inner gold line, and an ornate cap on each end (big diamond
                           with filigree). Used as a CSS border-image: the ends stay as drawn,
                           the top/bottom edges stretch to the panel's width. H must be 2x the
                           panel's height (waybar "height") or the end caps get squashed.
    crest-top.svg/.png     filigree crest for the middle of the top edge
    crest-bottom.svg/.png  the same, flipped, for the bottom edge
PNGs are rendered with rsvg-convert (GTK here can't load SVG directly).
Everything is drawn at 2x so it stays sharp on the 1.5x-scaled screen; CSS shows it at
half size. Re-run after changing a palette.css. Programs use current/frame/.
"""
import os
import re
import subprocess

HERE = os.path.dirname(os.path.abspath(__file__))

# Panel image (2x units). The CSS slices it 16 from the top/bottom and 28 from the sides:
# those corner squares (28x16) hold the ornaments and never stretch.
W, H = 160, 80
C = 13                      # chamfer: how far the diagonal corner cut reaches
SLICE_TB, SLICE_LR = 16, 28


def octagon(inset, chamfer):
    i, c = inset, chamfer
    pts = [(c + i, i), (W - c - i, i), (W - i, c + i), (W - i, H - c - i),
           (W - c - i, H - i), (c + i, H - i), (i, H - c - i), (i, c + i)]
    return " ".join(f"{x:g},{y:g}" for x, y in pts)


def side_cap(p):
    """Left end of the panel (x < 28, full height); the right end is a mirrored copy.
    The panel is always 40px tall (= H/2), so this part is shown undistorted."""
    m = H / 2
    return f"""
  <!-- filigree curls from the side diamond up and down toward the corners -->
  <path d="M 11 {m - 8} C 11 {m - 14}, 17 {m - 15}, 17 {m - 20} C 17 {m - 24}, 12 {m - 25}, 11 {m - 21}"
        fill="none" stroke="{p['primary']}" stroke-width="1.6" stroke-linecap="round"/>
  <path d="M 11 {m + 8} C 11 {m + 14}, 17 {m + 15}, 17 {m + 20} C 17 {m + 24}, 12 {m + 25}, 11 {m + 21}"
        fill="none" stroke="{p['primary']}" stroke-width="1.6" stroke-linecap="round"/>
  <!-- leaves beside the diamond -->
  <ellipse cx="19" cy="{m - 5}" rx="3.2" ry="1.4" fill="{p['primary']}" transform="rotate(35 19 {m - 5})"/>
  <ellipse cx="19" cy="{m + 5}" rx="3.2" ry="1.4" fill="{p['primary']}" transform="rotate(-35 19 {m + 5})"/>
  <!-- large diamond on the middle of the side -->
  <polygon points="10,{m - 9} 19,{m} 10,{m + 9} 1,{m}" fill="{p['primary_hi']}"
           stroke="{p['primary_dark']}" stroke-width="1.2"/>
  <polygon points="10,{m - 4.5} 14.5,{m} 10,{m + 4.5} 5.5,{m}" fill="{p['primary_dark']}"/>
  <circle cx="10" cy="{m}" r="1.4" fill="{p['primary_hi']}"/>
  <!-- small diamonds on the cut corners -->
  <polygon points="7,2 12,7 7,12 2,7" fill="{p['primary_hi']}" stroke="{p['primary_dark']}" stroke-width="0.8"/>
  <polygon points="7,{H - 2} 12,{H - 7} 7,{H - 12} 2,{H - 7}" fill="{p['primary_hi']}"
           stroke="{p['primary_dark']}" stroke-width="0.8"/>
  <!-- curls along the top and bottom edges -->
  <path d="M 13 4 C 17 4, 19 8, 22.5 7.5 C 25.5 7, 25.5 4, 23 4"
        fill="none" stroke="{p['primary']}" stroke-width="1.4" stroke-linecap="round"/>
  <path d="M 13 {H - 4} C 17 {H - 4}, 19 {H - 8}, 22.5 {H - 7.5} C 25.5 {H - 7}, 25.5 {H - 4}, 23 {H - 4}"
        fill="none" stroke="{p['primary']}" stroke-width="1.4" stroke-linecap="round"/>"""


def panel_svg(p):
    cap = side_cap(p)
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">
  <!-- panel fill, only inside the two end caps: between them CSS paints the fill
       (so the crests can sit above it). Keep both equal: bg at 95%. -->
  <clipPath id="caps">
    <rect x="0" y="0" width="{SLICE_LR}" height="{H}"/>
    <rect x="{W - SLICE_LR}" y="0" width="{SLICE_LR}" height="{H}"/>
  </clipPath>
  <polygon points="{octagon(1, C)}" fill="{p['bg']}" fill-opacity="0.95" clip-path="url(#caps)"/>
  <!-- gold outer line -->
  <polygon points="{octagon(1, C)}" fill="none" stroke="{p['primary']}" stroke-opacity="0.85" stroke-width="2"/>
  <!-- black hairline just inside it -->
  <polygon points="{octagon(3, C - 1)}" fill="none" stroke="black" stroke-opacity="0.85" stroke-width="1.6"/>
  <!-- faint inner gold line -->
  <polygon points="{octagon(5, C - 2)}" fill="none" stroke="{p['primary_dark']}" stroke-width="1"/>
  <g>{cap}
  </g>
  <g transform="translate({W},0) scale(-1,1)">{cap}
  </g>
</svg>
"""


def crest_svg(p, flip):
    # 2x units: 120 x 22. Hangs inward from the edge line: a diamond with leaves,
    # symmetric scrolls to each side, and small dots at the ends.
    half = f"""
    <path d="M 52 6 C 45 6, 42 13, 35 11.5 C 30.5 10.5, 31 5.5, 35 6"
          fill="none" stroke="{p['primary']}" stroke-width="1.5" stroke-linecap="round"/>
    <path d="M 35 6 C 30 3, 24 3, 18 3.5" fill="none" stroke="{p['primary']}"
          stroke-width="1.4" stroke-linecap="round"/>
    <ellipse cx="45" cy="3.2" rx="3.2" ry="1.3" fill="{p['primary']}" transform="rotate(-12 45 3.2)"/>
    <circle cx="15" cy="3.5" r="1.3" fill="{p['primary']}"/>"""
    t = 'transform="translate(0,22) scale(1,-1)"' if flip else ""
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="120" height="16" viewBox="0 0 120 22" preserveAspectRatio="none">
  <g {t}>
    <g>{half}
    </g>
    <g transform="translate(120,0) scale(-1,1)">{half}
    </g>
    <!-- central diamond with a small drop below -->
    <polygon points="60,1 67,8 60,15 53,8" fill="{p['primary_hi']}"
             stroke="{p['primary_dark']}" stroke-width="1"/>
    <polygon points="60,4.5 63.5,8 60,11.5 56.5,8" fill="{p['primary_dark']}"/>
    <circle cx="60" cy="19" r="1.5" fill="{p['primary']}"/>
  </g>
</svg>
"""


def read_palette(path):
    pal = {}
    for m in re.finditer(r"@define-color\s+([a-z0-9_]+)\s+(#[0-9a-fA-F]{6})", open(path).read()):
        pal[m.group(1)] = m.group(2)
    return pal


for name in sorted(os.listdir(HERE)):
    folder = os.path.join(HERE, name)
    css = os.path.join(folder, "palette.css")
    if name == "current" or not os.path.isfile(css):
        continue
    p = read_palette(css)
    out = os.path.join(folder, "frame")
    os.makedirs(out, exist_ok=True)
    pieces = {"panel": panel_svg(p), "crest-top": crest_svg(p, False),
              "crest-bottom": crest_svg(p, True)}
    for piece, svg in pieces.items():
        svg_path = os.path.join(out, piece + ".svg")
        with open(svg_path, "w") as f:
            f.write(svg)
        subprocess.run(["rsvg-convert", "-o", os.path.join(out, piece + ".png"), svg_path], check=True)
    print(f"{name}: wrote {', '.join(pieces)} to {out}")
