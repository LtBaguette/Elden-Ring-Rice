#!/usr/bin/env python3
"""Build the Elden-Ring cursor theme from sprite-sheet.svg (a 3x3 sheet of 64x64 cells).

    python3 make-cursors.py        (run from anywhere; writes ../cursors/)

Each cell of the sheet is a <g id="cursor-NAME">; it is cut out, rendered with rsvg-convert
at 24, 36 and 48 px (36 = 24 at the screen's 1.5x scale), and packed into an Xcursor file —
the format Linux cursor themes use. The packing is done in Python so xcursorgen isn't needed.
The resize arrows aren't on the sheet, so they are drawn here in the same style, and the
loading arc of wait/progress is rotated to animate them.
Also creates the alias names apps ask for (left_ptr, hand2, ns-resize, ...) as symlinks.
Cursors not made here come from Adwaita (index.theme: Inherits=Adwaita).
Needs: rsvg-convert (librsvg), python-pillow.
"""
import io
import os
import shutil
import struct
import subprocess
import xml.etree.ElementTree as ET

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(os.path.dirname(HERE), "cursors")
SHEET = os.path.join(HERE, "sprite-sheet.svg")
SIZES = [24, 36, 48]
CELL = 64

# Colours of the sheet: dark umber fill, pale parchment outline
FILL, EDGE = "#5a4e3a", "#a8997c"

NS = "http://www.w3.org/2000/svg"
ET.register_namespace("", NS)
CELLS = {g.get("id")[len("cursor-"):]: g
         for g in ET.parse(SHEET).getroot().iter(f"{{{NS}}}g")
         if (g.get("id") or "").startswith("cursor-")}
SPINNER_ARC = "M15.62 20.53 A20"  # the dark arc inside the loading ring


def cell(name, spin=None):
    """The SVG body of one sheet cell (its own translate dropped); with spin, the loading
    arc is rotated by that many degrees about the ring's centre."""
    g = CELLS[name]
    for el in g.iter():
        if (el.get("d") or "").startswith(SPINNER_ARC):
            if spin is None:
                el.attrib.pop("transform", None)
            else:
                el.set("transform", f"rotate({spin} 32 32)")
    return "".join(ET.tostring(child, encoding="unicode") for child in g)


def svg(body):
    return (f'<svg xmlns="{NS}" width="{CELL}" height="{CELL}" '
            f'viewBox="0 0 {CELL} {CELL}">{body}</svg>')


def double_arrow(angle):
    """Two-headed resize arrow through the centre, in the style of the sheet's move cursor."""
    return (f'<path transform="rotate({angle} 32 32)" d="M10 32 L19 23 L19 29 L45 29 L45 23 '
            f'L54 32 L45 41 L45 35 L19 35 L19 41 Z" fill="{FILL}" stroke="{EDGE}" '
            f'stroke-width="3.4" stroke-linejoin="miter" stroke-miterlimit="3"/>')


STATIC = {
    # name: (svg body, hotspot x, hotspot y) in 64-unit cell coordinates
    "default": (cell("default"), 10, 8),
    "text": (cell("text"), 32, 32),
    "crosshair": (cell("crosshair"), 32, 32),
    "move": (cell("move"), 32, 32),
    "pointer": (cell("pointer"), 28, 10),
    "not-allowed": (cell("not-allowed"), 32, 32),
    "help": (cell("help"), 7.4, 5.7),  # the sheet's arrow, scaled 0.84 and moved (-1, -1)
    "ew-resize": (double_arrow(0), 32, 32),
    "ns-resize": (double_arrow(90), 32, 32),
    "nwse-resize": (double_arrow(45), 32, 32),
    "nesw-resize": (double_arrow(-45), 32, 32),
}
# animated: name -> (list of svg bodies, hotspot, delay ms)
ANIMATED = {
    "wait": ([cell("wait", a) for a in range(0, 360, 30)], (32, 32), 60),
    "progress": ([cell("progress", a) for a in range(0, 360, 30)], (6.4, 10.7), 60),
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
        k = size / CELL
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
