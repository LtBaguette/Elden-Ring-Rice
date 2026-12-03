#!/usr/bin/env python3
"""Draw the ornate UI frame pieces for every theme, in that theme's colours.

    python3 ~/.config/elden-theme/make-frames.py

For each theme folder (golden/, scarlet-rot/, ...) reads palette.css and writes
<theme>/frame/:
    panel.svg/.png         9-slice frame: cut (chamfered) corners, each with a glowing
                           diamond gripped by two filigree curls like a claw; gold outer
                           line, black hairline, faint inner gold line. Used as a CSS
                           border-image: corners stay as drawn, edges stretch to fit.
    crest-top.svg/.png     filigree crest for the middle of the top edge
    crest-bottom.svg/.png  the same, flipped, for the bottom edge
    rofi.svg/.png          the whole frame for the rofi launcher window (ROFI_W x ROFI_H),
                           with crests; rofi can't slice images, so it's drawn full size
    rofi-power.svg/.png    the same for the power menu (POWER_W x POWER_H)
    card.svg/.png          9-slice frame for Quickshell (panel, cards): corners 32 units
                           square so the whole claw fits; works at any size
PNGs are rendered with rsvg-convert (GTK here can't load SVG directly).
Everything is drawn at 2x so it stays sharp on the 1.5x-scaled screen; CSS shows it at
half size. Re-run after changing a palette.css. Programs use current/frame/.
"""
import os
import re
import subprocess

HERE = os.path.dirname(os.path.abspath(__file__))

# Panel image (2x units). The CSS slices it 16 from the top/bottom and 28 from the sides:
# those corner pieces (28x16) hold the ornaments and never stretch.
W, H = 160, 80
C = 13                      # chamfer: how far the diagonal corner cut reaches
SLICE_TB, SLICE_LR = 16, 28

# rofi launcher window size in px; must match window { width; height; } in rofi/elden.rasi
ROFI_W, ROFI_H = 620, 470
# Quickshell 9-slice frame (2x units): corner pieces are CARD_SLICE square
CARD, CARD_SLICE = 96, 32
# power menu (rofi/power.rasi) size in px; must match that file's window width/height
POWER_W, POWER_H = 230, 250


def octagon(inset, chamfer, w=W, h=H):
    i, c = inset, chamfer
    pts = [(c + i, i), (w - c - i, i), (w - i, c + i), (w - i, h - c - i),
           (w - c - i, h - i), (c + i, h - i), (i, h - c - i), (i, c + i)]
    return " ".join(f"{x:g},{y:g}" for x, y in pts)


def corner_ornament(p):
    """Top-left corner: a glowing diamond on the cut corner, gripped by two matching
    filigree curls (one along the top edge, one down the side) like a claw.
    The other three corners are mirrored copies."""
    return f"""
  <!-- claw: curl along the top edge ... -->
  <path d="M 13 3.5 C 17 3.5, 19 7.5, 22.5 7 C 25.5 6.5, 25.5 3.5, 23 3.5"
        fill="none" stroke="{p['primary']}" stroke-width="1.4" stroke-linecap="round"/>
  <circle cx="26.5" cy="9" r="1.1" fill="{p['primary']}"/>
  <!-- ... and the same curl mirrored down the side -->
  <path d="M 3.5 13 C 3.5 17, 7.5 19, 7 22.5 C 6.5 25.5, 3.5 25.5, 3.5 23"
        fill="none" stroke="{p['primary']}" stroke-width="1.4" stroke-linecap="round"/>
  <circle cx="9" cy="26.5" r="1.1" fill="{p['primary']}"/>
  <!-- glowing diamond on the cut corner -->
  <polygon points="7,2.5 11.5,7 7,11.5 2.5,7" fill="{p['primary_hi']}"
           stroke="{p['primary_dark']}" stroke-width="0.8"/>"""


def panel_svg(p, w=W, h=H, crest_scale=0, fill_opacity=0.95):
    """The frame at size w x h (2x units). crest_scale > 0 also draws the crests on the
    top and bottom edges (for whole-window frames like rofi's, which can't be sliced)."""
    orn = corner_ornament(p)
    mirrors = ["", f'transform="translate({w},0) scale(-1,1)"',
               f'transform="translate(0,{h}) scale(1,-1)"',
               f'transform="translate({w},{h}) scale(-1,-1)"']
    corners = "\n".join(f"  <g {m}>{orn}\n  </g>" for m in mirrors)
    crests = ""
    if crest_scale:
        k = crest_scale
        x = (w - 120 * k) / 2
        crests = (f'  <g transform="translate({x:g},0) scale({k})">{crest_group(p)}\n  </g>\n'
                  f'  <g transform="translate({x:g},{h}) scale({k},{-k})">{crest_group(p)}\n  </g>\n')
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">
  <!-- panel fill (in waybar the middle is filled by CSS background-color; keep them equal) -->
  <polygon points="{octagon(1, C, w, h)}" fill="{p['bg']}" fill-opacity="{fill_opacity}"/>
  <!-- gold outer line -->
  <polygon points="{octagon(1, C, w, h)}" fill="none" stroke="{p['primary_dark']}" stroke-width="2"/>
  <!-- black hairline just inside it -->
  <polygon points="{octagon(3, C - 1, w, h)}" fill="none" stroke="black" stroke-opacity="0.8" stroke-width="1.6"/>
  <!-- faint inner gold line -->
  <polygon points="{octagon(5, C - 2, w, h)}" fill="none" stroke="{p['primary']}" stroke-opacity="0.45" stroke-width="1"/>
{corners}
{crests}</svg>
"""


def crest_group(p):
    """Filigree crest in 120 x 22 units, hanging down from y=0: a central diamond,
    symmetric scrolls with leaves to each side, small dots at the ends."""
    half = f"""
    <path d="M 52 6 C 45 6, 42 13, 35 11.5 C 30.5 10.5, 31 5.5, 35 6"
          fill="none" stroke="{p['primary']}" stroke-width="1.5" stroke-linecap="round"/>
    <path d="M 35 6 C 30 3, 24 3, 18 3.5" fill="none" stroke="{p['primary_dark']}"
          stroke-width="1.4" stroke-linecap="round"/>
    <ellipse cx="45" cy="3.2" rx="3.2" ry="1.3" fill="{p['primary']}" transform="rotate(-12 45 3.2)"/>
    <circle cx="15" cy="3.5" r="1.3" fill="{p['primary']}"/>"""
    return f"""
    <g>{half}
    </g>
    <g transform="translate(120,0) scale(-1,1)">{half}
    </g>
    <!-- central diamond with a small drop below -->
    <polygon points="60,1 67,8 60,15 53,8" fill="{p['primary_hi']}"
             stroke="{p['primary_dark']}" stroke-width="1"/>
    <polygon points="60,4.5 63.5,8 60,11.5 56.5,8" fill="{p['primary_dark']}"/>
    <circle cx="60" cy="19" r="1.5" fill="{p['primary']}"/>"""


def crest_svg(p, flip):
    t = 'transform="translate(0,22) scale(1,-1)"' if flip else ""
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="120" height="22" viewBox="0 0 120 22">
  <g {t}>{crest_group(p)}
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
              "crest-bottom": crest_svg(p, True),
              # rofi's whole window (it can't slice images): ROFI_W x ROFI_H px, drawn at 2x,
              # a bit see-through so Hyprland's blur shows
              "rofi": panel_svg(p, 2 * ROFI_W, 2 * ROFI_H, crest_scale=1.2, fill_opacity=0.92),
              "rofi-power": panel_svg(p, 2 * POWER_W, 2 * POWER_H, crest_scale=1.0, fill_opacity=0.92),
              # 9-slice frame for Quickshell panels/cards of any size: CARD x CARD units,
              # slice CARD_SLICE on every side (the whole claw fits in a corner piece)
              "card": panel_svg(p, CARD, CARD, fill_opacity=0.92)}
    for piece, svg in pieces.items():
        svg_path = os.path.join(out, piece + ".svg")
        with open(svg_path, "w") as f:
            f.write(svg)
        subprocess.run(["rsvg-convert", "-o", os.path.join(out, piece + ".png"), svg_path], check=True)
    print(f"{name}: wrote {', '.join(pieces)} to {out}")
