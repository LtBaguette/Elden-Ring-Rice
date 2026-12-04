#!/usr/bin/env python3
"""Copy the active theme's KDE colour groups into ~/.config/kdeglobals.

    python3 ~/.config/elden-theme/apply-kde-colors.py

KDE apps (Dolphin, ...) read their colours from ~/.config/kdeglobals. That file also holds
the apps' own settings (e.g. which terminal Dolphin opens), so it isn't replaced: only the
groups in current/kdeglobals.ini ([Colors:*], [Icons]) are swapped in, everything else is kept.
Called by elden-theme on every switch. Already-open KDE windows keep their old colours.
"""
import configparser
import os

HOME = os.path.expanduser("~")
SRC = os.path.join(HOME, ".config/elden-theme/current/kdeglobals.ini")
DST = os.path.join(HOME, ".config/kdeglobals")


def load(path):
    # interpolation=None: KDE values may contain % ; optionxform=str: keep key case
    cp = configparser.ConfigParser(interpolation=None, strict=False)
    cp.optionxform = str
    cp.read(path)
    return cp


src, dst = load(SRC), load(DST)
for group in src.sections():
    if dst.has_section(group):
        dst.remove_section(group)
    dst.add_section(group)
    for key, value in src.items(group):
        dst.set(group, key, value)

with open(DST, "w") as f:
    dst.write(f, space_around_delimiters=False)
