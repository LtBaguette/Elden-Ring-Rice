#!/usr/bin/env python3
"""Build the Elden-Ring cursor theme: parchment-gold shapes with a dark outline.

    python3 make-cursors.py        (run from anywhere; writes ../cursors/)

Each cursor is drawn here as SVG (32x32 units), rendered with rsvg-convert at 24, 36 and
48 px (36 = 24 at the screen's 1.5x scale), and packed into an Xcursor file — the format
Linux cursor themes use. The packing is done in Python so the xcursorgen tool isn't needed.
Also creates the alias names apps ask for (left_ptr, hand2, ns-resize, ...) as symlinks.
Cursors not made here come from Adwaita (index.theme: Inherits=Adwaita).
Needs: rsvg-convert (librsvg), python-pillow.
"""
import io
import math
import os
import shutil
import struct
import subprocess

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(os.path.dirname(HERE), "cursors")
SIZES = [24, 36, 48]

# Colours: dark outline, and a gold-parchment fill lit from the top-left
OUTLINE = "#1a150e"
LIGHT, MID, DARK = "#e6d39c", "#b8a06a", "#7d6738"

DEFS = f"""<defs>
  <linearGradient id="g" x1="0" y1="0" x2="1" y2="1">
    <stop offset="0" stop-color="{LIGHT}"/><stop offset="0.55" stop-color="{MID}"/>
    <stop offset="1" stop-color="{DARK}"/>
  </linearGradient>
</defs>"""
# Every shape: gradient fill, dark outline drawn under it (paint-order) so it sits outside
STYLE = f'fill="url(#g)" stroke="{OUTLINE}" stroke-width="2" stroke-linejoin="miter" paint-order="stroke"'


def svg(body):
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32">{DEFS}{body}</svg>'


ARROW = f'<path {STYLE} d="M 3 2 L 3 24 L 8.5 19 L 12.5 28 L 16 26.5 L 12 18 L 19.5 18 Z"/>'


def ring(cx, cy, r_out, r_in, gap_angle=None):
    """A thick ring; with gap_angle, a dark notch is cut into it at that angle (degrees)."""
    body = (f'<path {STYLE} fill-rule="evenodd" d="M {cx - r_out} {cy} a {r_out} {r_out} 0 1 0 {2 * r_out} 0 '
            f'a {r_out} {r_out} 0 1 0 {-2 * r_out} 0 Z M {cx - r_in} {cy} a {r_in} {r_in} 0 1 0 {2 * r_in} 0 '
            f'a {r_in} {r_in} 0 1 0 {-2 * r_in} 0 Z"/>')
    if gap_angle is not None:
        # a dark crescent inside the ring, which rotates in the animation
        a0, a1 = math.radians(gap_angle), math.radians(gap_angle + 110)
        rm = (r_out + r_in) / 2
        x0, y0 = cx + rm * math.cos(a0), cy + rm * math.sin(a0)
        x1, y1 = cx + rm * math.cos(a1), cy + rm * math.sin(a1)
        body += (f'<path d="M {x0:.2f} {y0:.2f} A {rm} {rm} 0 0 1 {x1:.2f} {y1:.2f}" fill="none" '
                 f'stroke="{OUTLINE}" stroke-opacity="0.75" stroke-width="{(r_out - r_in) * 0.45:.2f}" '
                 f'stroke-linecap="round"/>')
    return body


def double_arrow(angle):
    """Two-headed resize arrow through the centre, rotated by `angle` degrees."""
    return (f'<g transform="rotate({angle} 16 16)"><path {STYLE} d="M 2 16 L 8 10 L 8 14 L 24 14 '
            f'L 24 10 L 30 16 L 24 22 L 24 18 L 8 18 L 8 22 Z"/></g>')


HAND = (f'<path {STYLE} d="M 11 3.5 C 11 1.5, 14.5 1.5, 14.5 3.5 L 14.5 12.5 C 14.5 10.8, 17.8 10.8, 17.8 12.5 '
        f'L 17.8 13.5 C 17.8 11.8, 21 11.8, 21 13.5 L 21 14.8 C 21 13.2, 24.2 13.2, 24.2 14.8 L 24.2 22 '
        f'C 24.2 26.5, 21.5 29.5, 17.5 29.5 L 15 29.5 C 12 29.5, 10.5 28, 9 25.5 L 5.2 19.3 '
        f'C 4.3 17.6, 6.5 16, 8 17.4 L 11 20.5 Z"/>')

STATIC = {
    # name: (svg body, hotspot x, hotspot y) in 32-unit coordinates
    "default": (ARROW, 3, 2),
    "text": (f'<path {STYLE} d="M 11 3 L 21 3 L 21 6 L 17.5 6 L 17.5 26 L 21 26 L 21 29 L 11 29 '
             f'L 11 26 L 14.5 26 L 14.5 6 L 11 6 Z"/>', 16, 16),
    "crosshair": (f'<path {STYLE} d="M 14 3 L 18 3 L 18 14 L 29 14 L 29 18 L 18 18 L 18 29 L 14 29 '
                  f'L 14 18 L 3 18 L 3 14 L 14 14 Z"/>', 16, 16),
    "move": (f'<path {STYLE} d="M 16 1.5 L 21 7 L 18 7 L 18 14 L 25 14 L 25 11 L 30.5 16 L 25 21 L 25 18 '
             f'L 18 18 L 18 25 L 21 25 L 16 30.5 L 11 25 L 14 25 L 14 18 L 7 18 L 7 21 L 1.5 16 '
             f'L 7 11 L 7 14 L 14 14 L 14 7 L 11 7 Z"/>', 16, 16),
    "pointer": (HAND, 12.7, 2),
    "not-allowed": (ring(16, 16, 13, 8.5) +
                    f'<path {STYLE} d="M 8.5 10.5 L 10.5 8.5 L 23.5 21.5 L 21.5 23.5 Z"/>', 16, 16),
    "help": (ARROW + f'<text x="24" y="30" text-anchor="middle" font-family="Cinzel" font-weight="900" '
             f'font-size="15" {STYLE.replace('stroke-width="2"', 'stroke-width="1.6"')}>?</text>', 3, 2),
    "ew-resize": (double_arrow(0), 16, 16),
    "ns-resize": (double_arrow(90), 16, 16),
    "nwse-resize": (double_arrow(45), 16, 16),
    "nesw-resize": (double_arrow(-45), 16, 16),
}
# animated: name -> (list of svg bodies, hotspot, delay ms)
ANIMATED = {
    "wait": ([ring(16, 16, 12, 6.5, a) for a in range(0, 360, 30)], (16, 16), 60),
    "progress": ([ARROW + ring(24, 24, 6.5, 3.2, a) for a in range(0, 360, 30)], (3, 2), 60),
}

ALIASES = {
    "default": ["left_ptr", "arrow", "top_left_arrow", "context-menu", "copy", "alias",
                "dnd-move", "dnd-copy", "dnd-link", "zoom-in", "zoom-out"],
    "text": ["xterm", "ibeam", "vertical-text"],
    "pointer": ["hand", "hand1", "hand2", "pointing_hand", "grab", "openhand",
                "e29285e634086352946a0e7090d73106", "9d800788f1b08800ae810202380a0822"],
    "crosshair": ["cross", "tcross", "cell", "plus"],
    "move": ["fleur", "all-scroll", "size_all", "grabbing", "closedhand",
             "4498f0e0c1937ffe01fd06f973665830", "9081237383d90e509aa00f00170e968f"],
    "not-allowed": ["crossed_circle", "no-drop", "forbidden", "circle", "dnd-no-drop", "dnd-none",
                    "03b6e0fcb3499374a867c041f52298f0"],
    "help": ["question_arrow", "whats_this", "left_ptr_help", "d9ce0ab605698f320427677b8f8c4e1e",
             "5c6cd98b3f3ebcb1f9c7f1c204630408"],
    "wait": ["watch"],
    "progress": ["left_ptr_watch", "half-busy", "3ecb610c1bf2410f44200f48c40d3599",
                 "08e8e1c95fe2fc01f976f1e063a24ccd"],
    "ew-resize": ["col-resize", "sb_h_double_arrow", "h_double_arrow", "size_hor", "e-resize",
                  "w-resize", "left_side", "right_side", "split_h",
                  "028006030e0e7ebffc7f7070c0600140", "14fef782d02440884392942c11205230"],
    "ns-resize": ["row-resize", "sb_v_double_arrow", "v_double_arrow", "size_ver", "n-resize",
                  "s-resize", "top_side", "bottom_side", "split_v",
                  "00008160000006810000408080010102", "2870a09082c103050810ffdffffe0204"],
    "nwse-resize": ["size_fdiag", "bd_double_arrow", "nw-resize", "se-resize", "top_left_corner",
                    "bottom_right_corner", "c7088f0f3e6c8088236ef8e1e3e70000"],
    "nesw-resize": ["size_bdiag", "fd_double_arrow", "ne-resize", "sw-resize", "top_right_corner",
                    "bottom_left_corner", "fcf1c3c7cd4491d801f1e1c78f100000"],
}


def render(body, size):
    png = subprocess.run(["rsvg-convert", "-w", str(size), "-h", str(size)],
                         input=svg(body).encode(), capture_output=True, check=True).stdout
    return Image.open(io.BytesIO(png)).convert("RGBA")


def xcursor(frames):
    """frames: list of (nominal size, PIL image, xhot, yhot, delay). Returns Xcursor bytes.
    Format: header, table of contents, then one image chunk per frame; pixels are
    little-endian ARGB with the colour premultiplied by alpha."""
    IMAGE = 0xFFFD0002
    header_len, toc_len, chunk_hdr = 16, 12, 36
    out = struct.pack("<4sIII", b"Xcur", header_len, 0x10000, len(frames))
    pos = header_len + toc_len * len(frames)
    toc, chunks = b"", b""
    for nominal, img, xh, yh, delay in frames:
        w, h = img.size
        toc += struct.pack("<III", IMAGE, nominal, pos)
        raw = img.tobytes()  # R, G, B, A bytes per pixel
        px = bytearray()
        for i in range(0, len(raw), 4):
            r, g, b, a = raw[i:i + 4]
            # stored as B, G, R, A bytes = one little-endian ARGB number
            px += bytes((b * a // 255, g * a // 255, r * a // 255, a))
        chunk = struct.pack("<IIIIIIIII", chunk_hdr, IMAGE, nominal, 1, w, h, xh, yh, delay) + bytes(px)
        chunks += chunk
        pos += len(chunk)
    return out + toc + chunks


def build(name, bodies, hot, delay):
    frames = []
    for size in SIZES:
        k = size / 32
        for body in bodies:
            frames.append((size, render(body, size), round(hot[0] * k), round(hot[1] * k), delay))
    with open(os.path.join(OUT, name), "wb") as f:
        f.write(xcursor(frames))


if os.path.isdir(OUT):
    shutil.rmtree(OUT)
os.makedirs(OUT)
for name, (body, x, y) in STATIC.items():
    build(name, [body], (x, y), 0)
for name, (bodies, hot, delay) in ANIMATED.items():
    build(name, bodies, hot, delay)
for target, names in ALIASES.items():
    for alias in names:
        os.symlink(target, os.path.join(OUT, alias))

# a preview sheet of all the cursors at 48px, for checking the drawings
sheet = Image.new("RGBA", (48 * 7, 48 * 2), (40, 36, 30, 255))
shapes = list(STATIC.values()) + [(b[0][3], 0, 0) for b in ANIMATED.values()]
for i, (body, _, _) in enumerate(shapes):
    im = render(body, 48)
    sheet.paste(im, ((i % 7) * 48, (i // 7) * 48), im)
sheet.save(os.path.join(HERE, "preview.png"))
print(f"wrote {len(STATIC) + len(ANIMATED)} cursors + {sum(map(len, ALIASES.values()))} aliases to {OUT}")
