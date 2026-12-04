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
    plate.svg/.png         9-slice frame for the cards inside the Quickshell panel: double
                           engraved line, small cut corners with a diamond, filigree brackets
                           and a scroll in each corner (corners PLATE_SLICE square)
    knot.svg/.png          centrepiece of a divider: diamond between two scrolls; the line
                           runs out to both edges so QML can continue it with fading lines
    fleuron.svg/.png       heading flourish: diamond + scroll, line out to the right edge
    sigil.svg/.png         big engraved rune circle (rings, ticks, rune marks, star) drawn
                           faintly behind the panel pages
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
# Quickshell card plate (2x units), slice PLATE_SLICE on every side
PLATE, PLATE_SLICE = 96, 24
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


def plate_svg(p):
    """Card frame: 9-slice, PLATE x PLATE units. Small cut corners each holding a diamond,
    gold brackets along the edges from every corner, a scroll inside each corner."""
    w = PLATE
    corner = f"""
  <path d="M 10 1 L 20 1" stroke="{p['primary']}" stroke-width="2" stroke-linecap="square"/>
  <path d="M 1 10 L 1 20" stroke="{p['primary']}" stroke-width="2" stroke-linecap="square"/>
  <circle cx="22.5" cy="1.5" r="1.1" fill="{p['primary']}"/>
  <circle cx="1.5" cy="22.5" r="1.1" fill="{p['primary']}"/>
  <path d="M 8.5 8.5 C 12.5 8.5, 13 12.5, 16.5 12 C 19 11.6, 18.6 9, 16.6 9.6"
        fill="none" stroke="{p['primary_dark']}" stroke-width="1.1" stroke-linecap="round"/>
  <path d="M 8.5 8.5 C 8.5 12.5, 12.5 13, 12 16.5 C 11.6 19, 9 18.6, 9.6 16.6"
        fill="none" stroke="{p['primary_dark']}" stroke-width="1.1" stroke-linecap="round"/>
  <polygon points="4.5,0.8 8.2,4.5 4.5,8.2 0.8,4.5" fill="{p['primary_hi']}"
           stroke="{p['primary_dark']}" stroke-width="0.7"/>"""
    mirrors = ["", f'transform="translate({w},0) scale(-1,1)"',
               f'transform="translate(0,{w}) scale(1,-1)"',
               f'transform="translate({w},{w}) scale(-1,-1)"']
    corners = "\n".join(f"  <g {m}>{corner}\n  </g>" for m in mirrors)
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{w}" viewBox="0 0 {w} {w}">
  <polygon points="{octagon(1, 5, w, w)}" fill="{p['surface']}" fill-opacity="0.72"/>
  <!-- outer engraved line, black groove, faint inner gold line -->
  <polygon points="{octagon(1, 5, w, w)}" fill="none" stroke="{p['primary_dark']}" stroke-width="1.5"/>
  <polygon points="{octagon(2.6, 5, w, w)}" fill="none" stroke="black" stroke-opacity="0.7" stroke-width="1.2"/>
  <polygon points="{octagon(4.5, 6, w, w)}" fill="none" stroke="{p['primary']}" stroke-opacity="0.3" stroke-width="1"/>
{corners}
</svg>
"""


def knot_svg(p):
    """Divider centrepiece, 120 x 24 units: central diamond; each side an open scroll
    curling up and a leaf hanging down; the line continues to both edges."""
    half = f"""
    <path d="M 0 12 L 52 12" stroke="{p['primary_dark']}" stroke-width="1.4"/>
    <path d="M 51 12 C 45 12, 43 4.5, 37 5 C 32.5 5.4, 32.5 10, 36 9.6"
          fill="none" stroke="{p['primary']}" stroke-width="1.4" stroke-linecap="round"/>
    <path d="M 46 12.5 C 43 16.5, 38 18, 34.5 16.5 C 38 15.5, 41 14, 46 12.5 Z"
          fill="{p['primary']}"/>
    <circle cx="30" cy="12" r="1.6" fill="{p['primary']}"/>
    <ellipse cx="24" cy="12" rx="3" ry="1.1" fill="{p['primary_dark']}"/>"""
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="120" height="24" viewBox="0 0 120 24">
  <g>{half}
  </g>
  <g transform="translate(120,0) scale(-1,1)">{half}
  </g>
  <polygon points="60,4 68,12 60,20 52,12" fill="{p['primary_hi']}" stroke="{p['primary_dark']}" stroke-width="1"/>
  <polygon points="60,8.5 63.5,12 60,15.5 56.5,12" fill="{p['primary_dark']}"/>
</svg>
"""


def fleuron_svg(p):
    """Heading flourish, 48 x 20 units: diamond on the left, a scroll, then a line to the
    right edge (QML carries it on and fades it out)."""
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="48" height="20" viewBox="0 0 48 20">
  <path d="M 14 10 L 48 10" stroke="{p['primary_dark']}" stroke-width="1.4"/>
  <path d="M 14 10 C 18 10, 19.5 4.5, 24.5 5.3 C 28.5 6, 28 10.6, 24.8 10"
        fill="none" stroke="{p['primary']}" stroke-width="1.3" stroke-linecap="round"/>
  <circle cx="32" cy="10" r="1.3" fill="{p['primary']}"/>
  <polygon points="7,3.5 13.5,10 7,16.5 0.5,10" fill="{p['primary_hi']}" stroke="{p['primary_dark']}" stroke-width="0.9"/>
  <polygon points="7,7.5 9.5,10 7,12.5 4.5,10" fill="{p['primary_dark']}"/>
</svg>
"""


def sigil_svg(p):
    """Engraved rune circle, 800 x 800 units, transparent: rings, a band of tick marks,
    a band of rune-like marks (random but fixed: seeded), diamonds, two crossed squares
    (an eight-point star) and arcs. Drawn faintly (QML opacity) behind the panel pages."""
    import math
    import random
    rnd = random.Random(1874)
    c = 400
    col, dark = p['primary'], p['primary_dark']
    out = []
    for r, wdt, op in [(392, 2, 0.9), (384, 1, 0.6), (330, 1.5, 0.8), (322, 1, 0.5),
                       (250, 1.2, 0.7), (140, 1.5, 0.8), (60, 1, 0.6)]:
        out.append(f'<circle cx="{c}" cy="{c}" r="{r}" fill="none" stroke="{col}" stroke-width="{wdt}" stroke-opacity="{op}"/>')
    # tick band between the two outer rings
    for i in range(180):
        a = math.radians(i * 2)
        r1, r2 = (366, 384) if i % 5 == 0 else (374, 384)
        out.append(f'<line x1="{c + r1 * math.cos(a):.1f}" y1="{c + r1 * math.sin(a):.1f}" '
                   f'x2="{c + r2 * math.cos(a):.1f}" y2="{c + r2 * math.sin(a):.1f}" stroke="{col}" stroke-width="1" stroke-opacity="0.7"/>')
    # rune band: each mark = a stem plus one or two branches, rotated to face the centre
    n = 48
    for i in range(n):
        a = i * 360 / n
        g = [f'<line x1="0" y1="-12" x2="0" y2="12"/>']
        for _ in range(rnd.choice([1, 2, 2, 3])):
            y = rnd.choice([-12, -6, 0, 6])
            d = rnd.choice([-7, 7])
            g.append(f'<line x1="0" y1="{y}" x2="{d}" y2="{y + rnd.choice([-6, 6])}"/>')
        if rnd.random() < 0.3:
            g.append('<circle cx="0" cy="0" r="2.5" fill="none"/>')
        out.append(f'<g transform="rotate({a:.2f} {c} {c}) translate({c} {c - 290})" stroke="{col}" '
                   f'stroke-width="1.6" stroke-opacity="0.85" fill="none" stroke-linecap="round">{"".join(g)}</g>')
    # diamonds on the 330 ring, every 30 degrees
    for i in range(12):
        a = math.radians(i * 30 - 90)
        x, y = c + 330 * math.cos(a), c + 330 * math.sin(a)
        s = 9 if i % 3 == 0 else 5
        out.append(f'<polygon points="{x:.1f},{y - s:.1f} {x + s:.1f},{y:.1f} {x:.1f},{y + s:.1f} {x - s:.1f},{y:.1f}" '
                   f'fill="{col}" stroke="{dark}" stroke-width="1"/>')
    # eight-point star from two squares, inside the 250 ring
    for rot in (0, 45):
        out.append(f'<rect x="{c - 176:g}" y="{c - 176:g}" width="352" height="352" fill="none" stroke="{col}" '
                   f'stroke-width="1.2" stroke-opacity="0.6" transform="rotate({rot} {c} {c})"/>')
    # four arcs crossing the middle (like interlocking rings)
    for i in range(4):
        a = math.radians(i * 90 + 45)
        x, y = c + 140 * math.cos(a), c + 140 * math.sin(a)
        out.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="140" fill="none" stroke="{col}" stroke-width="1" stroke-opacity="0.45"/>')
    out.append(f'<polygon points="{c},{c - 22} {c + 22},{c} {c},{c + 22} {c - 22},{c}" fill="{col}" fill-opacity="0.8"/>')
    body = "\n  ".join(out)
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="800" height="800" viewBox="0 0 800 800">
  {body}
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
              "card": panel_svg(p, CARD, CARD, fill_opacity=0.92),
              # ornaments for the panel's cards and pages (Quickshell)
              "plate": plate_svg(p), "knot": knot_svg(p), "fleuron": fleuron_svg(p),
              "sigil": sigil_svg(p)}
    for piece, svg in pieces.items():
        svg_path = os.path.join(out, piece + ".svg")
        with open(svg_path, "w") as f:
            f.write(svg)
        subprocess.run(["rsvg-convert", "-o", os.path.join(out, piece + ".png"), svg_path], check=True)
    print(f"{name}: wrote {', '.join(pieces)} to {out}")
