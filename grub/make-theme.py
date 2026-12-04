#!/usr/bin/env python3
"""Build the Elden Ring GRUB theme ("which path, Tarnished?").

The idea is the "red pill or blue pill" dual-boot menu: the screen shows two big
choices side by side, Arch (scarlet, Malenia) and Windows (blue, under the stars),
and the highlighted one lights up.

How GRUB is tricked into this: every menu entry has "classes" (Arch's entry is
--class arch, Windows' is --class windows) and a theme may show an icon per class
(icons/<class>.png). Here each icon is not a small logo but a whole picture of the
left part of the screen with that choice lit. Each menu item is made as tall as the
screen, so only the highlighted item (and its picture) is visible at a time.
The entry's name is still drawn by GRUB, in the column on the right, so entries
without a picture (Advanced options, the LTS / fallback kernels, UEFI settings)
stay readable: for them the left part shows the "nothing chosen" background.

Writes into OUT_DIR: theme.txt, background.png, icons/arch.png, icons/windows.png,
cinzel-*.pf2 (fonts converted with grub-mkfont) and, with --preview, preview-*.png
(what the screen will look like; GRUB itself can't be tested without rebooting).

Usage: make-theme.py OUT_DIR --arch-wall FILE --windows-wall FILE
                     [--arch-focus 0.5] [--windows-focus 0.5] [--size 1920x1200] [--preview]
"""
import argparse
import os
import re
import subprocess
from pathlib import Path

from PIL import Image, ImageDraw, ImageEnhance, ImageFilter, ImageFont, ImageOps

REPO = Path(__file__).resolve().parent.parent
CINZEL = REPO / "fonts/.local/share/fonts/cinzel/Cinzel[wght].ttf"
PALETTE = Path.home() / ".config/elden-theme/current/palette.css"

# Glow of each choice: scarlet rot (same in every theme) and a moonlit blue.
ARCH_GLOW = "#d04a3a"
WINDOWS_GLOW = "#7fa8ff"

ITEM_FONT_SIZE = 20       # entry names in the right column
TIMEOUT_FONT_SIZE = 18


def palette():
    """@define-color name #rrggbb lines of the active theme -> {name: '#rrggbb'}"""
    text = PALETTE.read_text()
    return dict(re.findall(r"@define-color\s+(\w+)\s+(#[0-9a-fA-F]{6})", text))


def rgba(hexcol, a=255):
    h = hexcol.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def font(size, weight="Regular"):
    f = ImageFont.truetype(str(CINZEL), size)
    f.set_variation_by_name(weight)
    return f


def cover(img, w, h, focus=0.5):
    """Scale img to fill w x h and crop; focus = horizontal centre of the crop (0..1)."""
    s = max(w / img.width, h / img.height)
    img = img.resize((round(img.width * s), round(img.height * s)), Image.LANCZOS)
    x = round((img.width - w) * min(max(focus, 0), 1))
    y = (img.height - h) // 2
    return img.crop((x, y, x + w, y + h))


def spaced(draw, xy, text, fnt, fill, spacing=0, anchor="mm"):
    """Text with extra letter spacing (Cinzel looks right a little spread out)."""
    widths = [fnt.getlength(c) for c in text]
    total = sum(widths) + spacing * (len(text) - 1)
    x, y = xy
    if anchor[0] == "m":
        x -= total / 2
    for c, w in zip(text, widths):
        draw.text((x, y), c, font=fnt, fill=fill, anchor="l" + anchor[1])
        x += w + spacing


def chamfer(x0, y0, x1, y1, c):
    """Rectangle with cut corners (the rice's sharp, game-menu look)."""
    return [(x0 + c, y0), (x1 - c, y0), (x1, y0 + c), (x1, y1 - c),
            (x1 - c, y1), (x0 + c, y1), (x0, y1 - c), (x0, y0 + c)]


def diamond(draw, cx, cy, r, fill, outline=None):
    draw.polygon([(cx, cy - r), (cx + r, cy), (cx, cy + r), (cx - r, cy)], fill=fill, outline=outline)


def glow_layer(size, shape, colour, radius, width):
    layer = Image.new("RGBA", size, (0, 0, 0, 0))
    ImageDraw.Draw(layer).polygon(shape, outline=colour, width=width)
    return layer.filter(ImageFilter.GaussianBlur(radius))


def render(W, H, strip, walls, focus, pal, lit):
    """Whole screen; lit = 'arch', 'windows' or None (nothing chosen)."""
    gold, gold_hi, gold_dark = pal["primary"], pal["primary_hi"], pal["primary_dark"]
    fg, fg_dim, bg = pal["fg"], pal["fg_dim"], pal["bg"]
    SW = W - strip                                   # width of the picture part

    # -- backdrop: both wallpapers blurred and darkened, red fading into blue ----------
    back = {}
    for k in ("arch", "windows"):
        b = cover(walls[k], W, H, focus[k]).filter(ImageFilter.GaussianBlur(45))
        back[k] = ImageEnhance.Brightness(b).enhance(0.22)
    mask = Image.linear_gradient("L").rotate(90, expand=True).resize((W, H))   # white left -> black right
    mask = ImageOps.invert(mask)
    screen = Image.composite(back["windows"], back["arch"], mask).convert("RGBA")
    if lit:                                          # the chosen side's colour floods in a little
        tint = Image.new("RGBA", (W, H), rgba(ARCH_GLOW if lit == "arch" else WINDOWS_GLOW, 26))
        screen = Image.alpha_composite(screen, tint)

    # -- the two choices ----------------------------------------------------------------
    pw, ph, gap = 470, 760, 96
    x0 = (SW - (2 * pw + gap)) // 2
    y0 = (H - ph) // 2 - 50
    choices = [
        ("arch", x0, "ARCH LINUX", "the scarlet bloom", ARCH_GLOW),
        ("windows", x0 + pw + gap, "WINDOWS", "the age of stars", WINDOWS_GLOW),
    ]
    c = 26                                            # corner cut
    for key, x, title, sub, glow in choices:
        on = lit == key
        dim = lit is not None and not on
        pic = cover(walls[key], pw, ph, focus[key]).convert("RGBA")
        if lit is None:
            pic = ImageEnhance.Brightness(pic).enhance(0.62)
        if dim:
            pic = ImageEnhance.Color(pic).enhance(0.25)
            pic = ImageEnhance.Brightness(pic).enhance(0.38)
        shape = chamfer(x, y0, x + pw, y0 + ph, c)
        m = Image.new("L", (W, H), 0)
        ImageDraw.Draw(m).polygon(shape, fill=255)
        if on:                                       # soft coloured glow behind the frame
            for rad, wid, a in ((60, 40, 150), (22, 14, 200)):
                screen = Image.alpha_composite(screen, glow_layer((W, H), shape, rgba(glow, a), rad, wid))
        full = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        full.paste(pic, (x, y0))
        screen.paste(full, (0, 0), m)

        d = ImageDraw.Draw(screen)
        line = gold if on else (gold_dark if lit is None else pal["border"])
        d.polygon(shape, outline=rgba(line), width=2)                                      # main line
        d.polygon(chamfer(x - 9, y0 - 9, x + pw + 9, y0 + ph + 9, c + 4), outline=rgba(line, 150 if on else 90), width=1)
        d.polygon(chamfer(x + 7, y0 + 7, x + pw - 7, y0 + ph - 7, c - 3), outline=rgba(line, 110 if on else 60), width=1)
        if on:                                       # diamonds top + bottom centre, like waybar's claws
            for cy in (y0 - 9, y0 + ph + 9):
                diamond(d, x + pw // 2, cy, 11, rgba(gold_hi), rgba(gold_dark))
                diamond(d, x + pw // 2, cy, 4, rgba(glow))

        ty = y0 + ph + 62
        spaced(d, (x + pw / 2, ty), title, font(40, "Bold"),
               rgba(fg if on else (fg_dim if lit is None else pal["black_hi"])), spacing=6)
        spaced(d, (x + pw / 2, ty + 44), sub, font(21),
               rgba(glow if on else pal["black_hi"]), spacing=3)

    # -- the right column (GRUB writes the entry name + countdown into it) ------------
    col = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(col).rectangle((SW, 0, W, H), fill=rgba(bg, 215))
    screen = Image.alpha_composite(screen, col)
    d = ImageDraw.Draw(screen)
    d.line((SW, 0, SW, H), fill=rgba(gold_dark), width=2)
    d.line((SW + 8, 0, SW + 8, H), fill=rgba(gold_dark, 110), width=1)
    diamond(d, SW + 1, H // 2, 9, rgba(gold), rgba(gold_dark))

    cx = SW + strip / 2
    spaced(d, (cx, 150), "WHICH PATH,", font(34, "Bold"), rgba(gold), spacing=5)
    spaced(d, (cx, 196), "TARNISHED?", font(34, "Bold"), rgba(gold), spacing=5)
    rule(d, cx, 250, 150, gold_dark, gold)

    spaced(d, (cx, H // 2 - 62), "THE CHOSEN PATH", font(15), rgba(fg_dim), spacing=4)
    d.line((SW + 60, H // 2 - 40, W - 60, H // 2 - 40), fill=rgba(gold_dark, 160), width=1)
    d.line((SW + 60, H // 2 + 40, W - 60, H // 2 + 40), fill=rgba(gold_dark, 160), width=1)

    hints = [("UP / DOWN", "choose"), ("ENTER", "arise"), ("E", "edit the entry"), ("C", "console")]
    hy = H - 200
    rule(d, cx, hy - 50, 150, gold_dark, gold)
    for k, v in hints:
        d.text((cx - 12, hy), k, font=font(16, "Bold"), fill=rgba(gold), anchor="rm")
        d.text((cx + 12, hy), v, font=font(16), fill=rgba(fg_dim), anchor="lm")
        hy += 30
    return screen.convert("RGB")


def rule(d, cx, y, half, dark, gold):
    d.line((cx - half, y, cx + half, y), fill=rgba(dark), width=1)
    diamond(d, cx, y, 5, rgba(gold))


def make_font(size, out):
    """Cinzel -> GRUB's own bitmap font format (.pf2). Name inside = 'Cinzel Regular <size>'."""
    subprocess.run(["grub-mkfont", "-s", str(size), "-n", "Cinzel", "-o", str(out), str(CINZEL)], check=True)
    name = re.search(rb"NAME....(.+?)\x00", out.read_bytes(), re.S).group(1).decode()
    return name


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("out")
    ap.add_argument("--arch-wall", required=True)
    ap.add_argument("--windows-wall", required=True)
    ap.add_argument("--arch-focus", type=float, default=0.5)
    ap.add_argument("--windows-focus", type=float, default=0.5)
    ap.add_argument("--size", default="1920x1200")
    ap.add_argument("--preview", action="store_true")
    a = ap.parse_args()

    W, H = map(int, a.size.lower().split("x"))
    strip = round(W * 0.323)                          # right column, wide enough for the longest entry name
    SW = W - strip
    out = Path(a.out)
    (out / "icons").mkdir(parents=True, exist_ok=True)
    pal = palette()
    walls = {"arch": Image.open(a.arch_wall).convert("RGB"), "windows": Image.open(a.windows_wall).convert("RGB")}
    for k in walls:
        walls[k].thumbnail((2 * W, 2 * W))
    focus = {"arch": a.arch_focus, "windows": a.windows_focus}

    screens = {k: render(W, H, strip, walls, focus, pal, k) for k in (None, "arch", "windows")}
    screens[None].save(out / "background.png")
    for k in ("arch", "windows"):
        screens[k].crop((0, 0, SW, H)).save(out / "icons" / f"{k}.png")

    item_font = make_font(ITEM_FONT_SIZE, out / f"cinzel-{ITEM_FONT_SIZE}.pf2")
    time_font = make_font(TIMEOUT_FONT_SIZE, out / f"cinzel-{TIMEOUT_FONT_SIZE}.pf2")

    pad = 60                                          # gap between the picture and the entry name
    theme = f"""# Elden Ring GRUB theme - generated by grub/make-theme.py ({W}x{H}); don't edit by hand.
# Each menu item is as tall as the screen, so only the highlighted one is visible.
# Its icon (icons/<class>.png = picture of the left part of the screen) covers the
# picture area; its name is drawn to the right of the icon, in the dark column.
title-text: ""
desktop-image: "background.png"
desktop-color: "{pal['bg']}"
terminal-left: "0"
terminal-top: "0"
terminal-width: "100%"
terminal-height: "100%"
terminal-border: "0"

+ boot_menu {{
    left = 0
    top = 0
    width = {W}
    height = {H}
    item_font = "{item_font}"
    item_color = "{pal['fg']}"
    selected_item_font = "{item_font}"
    selected_item_color = "{pal['primary_hi']}"
    icon_width = {SW}
    icon_height = {H}
    item_icon_space = {pad}
    item_height = {H}
    item_padding = 0
    item_spacing = 0
    scrollbar = false
}}

+ label {{
    id = "__timeout__"
    left = {SW}
    top = {H - 290}
    width = {strip}
    height = 30
    align = "center"
    font = "{time_font}"
    color = "{pal['fg_dim']}"
    text = "Arising in %d"
}}
"""
    (out / "theme.txt").write_text(theme)

    if a.preview:                                     # rough mock-up of what GRUB will draw
        names = {"arch": "Arch Linux", "windows": "Windows Boot Manager (on /dev/nvme0n1p1)",
                 None: "Advanced options for Arch Linux"}
        f = font(ITEM_FONT_SIZE)
        for k, s in screens.items():
            p = s.copy()
            d = ImageDraw.Draw(p)
            d.text((SW + pad, H // 2), names[k], font=f, fill=rgba(pal["primary_hi"]), anchor="lm")
            d.text((SW + strip / 2, H - 290 + 15), "Arising in 5", font=font(TIMEOUT_FONT_SIZE),
                   fill=rgba(pal["fg_dim"]), anchor="mm")
            p.save(out / f"preview-{k or 'other'}.png")
    print(f"theme written to {out} (fonts: {item_font!r}, {time_font!r})")


if __name__ == "__main__":
    main()
