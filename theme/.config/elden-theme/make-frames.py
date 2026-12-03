#!/usr/bin/env python3
"""Draw the ornate UI frame pieces for every theme, in that theme's colours.

    python3 ~/.config/elden-theme/make-frames.py

For each theme folder (golden/, scarlet-rot/, ...) reads palette.css and writes
<theme>/frame/:
    panel.svg/.png         9-slice frame: sharp square corners, gold outer line, black
                           hairline, faint inner gold line, and an L-shaped gold bracket with
                           a square stud in each corner. Used as a CSS border-image: the
                           corners stay as drawn, the edges stretch to the panel's size.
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

# Panel image (2x units). The CSS slices it 16 from the top/bottom and 28 from the sides;
# those corner pieces (28x16) hold the brackets and never stretch.
W, H = 160, 80
SLICE_TB, SLICE_LR = 16, 28


def rect(inset):
    """Points of a square-cornered rectangle, `inset` units in from the image edge."""
    i = inset
    return f"{i},{i} {W - i},{i} {W - i},{H - i} {i},{H - i}"


def corner_bracket(p):
    """Top-left corner: a sharp L-shaped gold bracket with a square stud on the corner.
    The other three corners are mirrored copies."""
    return f"""
  <!-- L bracket: along the top edge and down the side, just inside the lines -->
  <polyline points="20,6.5 6.5,6.5 6.5,13" fill="none" stroke="{p['primary']}"
            stroke-width="2" stroke-linecap="square"/>
  <!-- square stud over the corner -->
  <rect x="1" y="1" width="6" height="6" fill="{p['primary_hi']}"
        stroke="{p['primary_dark']}" stroke-width="1"/>"""


def panel_svg(p):
    b = corner_bracket(p)
    mirrors = ["", f'transform="translate({W},0) scale(-1,1)"',
               f'transform="translate(0,{H}) scale(1,-1)"',
               f'transform="translate({W},{H}) scale(-1,-1)"']
    corners = "\n".join(f"  <g {m}>{b}\n  </g>" for m in mirrors)
    # crispEdges: draw straight lines without anti-aliasing, so they stay knife-sharp
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}"
     shape-rendering="crispEdges">
  <!-- no fill: CSS paints the panel's background under the whole frame -->
  <!-- gold outer line -->
  <polygon points="{rect(1)}" fill="none" stroke="{p['primary']}" stroke-opacity="0.85" stroke-width="2"/>
  <!-- black hairline just inside it -->
  <polygon points="{rect(3)}" fill="none" stroke="black" stroke-opacity="0.85" stroke-width="2"/>
  <!-- faint inner gold line -->
  <polygon points="{rect(4.5)}" fill="none" stroke="{p['primary_dark']}" stroke-width="1"/>
{corners}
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
