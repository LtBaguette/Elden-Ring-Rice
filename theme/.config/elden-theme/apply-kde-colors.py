#!/usr/bin/env python3
"""Give KDE apps (Dolphin, ...) the active theme's colours.

    python3 ~/.config/elden-theme/apply-kde-colors.py

1. Links ~/.local/share/color-schemes/EldenRing.colors to current/kdeglobals.ini, so the
   colour scheme named "EldenRing" is always the active theme's.
2. Copies the settings in current/kdeglobals.ini ([Colors:*], [Icons], [UiSettings]
   ColorScheme=EldenRing) into ~/.config/kdeglobals. That file also holds the apps' own
   settings (e.g. which terminal Dolphin opens): only the keys listed in kdeglobals.ini
   are set, everything else is kept.
Called by elden-theme on every switch. Already-open KDE windows keep their old colours.
"""
import configparser
import os

HOME = os.path.expanduser("~")
SRC = os.path.join(HOME, ".config/elden-theme/current/kdeglobals.ini")
DST = os.path.join(HOME, ".config/kdeglobals")
SCHEME = os.path.join(HOME, ".local/share/color-schemes/EldenRing.colors")


def load(path):
    # interpolation=None: KDE values may contain % ; optionxform=str: keep key case
    cp = configparser.ConfigParser(interpolation=None, strict=False)
    cp.optionxform = str
    cp.read(path)
    return cp


os.makedirs(os.path.dirname(SCHEME), exist_ok=True)
if os.path.islink(SCHEME) or os.path.exists(SCHEME):
    os.remove(SCHEME)
os.symlink(SRC, SCHEME)

src, dst = load(SRC), load(DST)
for group in src.sections():
    if not dst.has_section(group):
        dst.add_section(group)
    for key, value in src.items(group):
        dst.set(group, key, value)

with open(DST, "w") as f:
    dst.write(f, space_around_delimiters=False)
