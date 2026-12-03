#!/usr/bin/env bash
# Build and install the Elden Ring SDDM theme (the login screen after boot).
#
# NOT a stow package: SDDM themes live in /usr/share/sddm/themes (system folder,
# needs sudo), and SDDM can't read anything in /home. So this script copies
# everything the theme needs into one self-contained folder:
#   Main.qml, metadata.desktop   from sddm/elden-ring/ (this repo)
#   Cinzel.ttf                   the font (from the fonts package)
#   rune.png                     Malenia's rune (~/.local/share/elden-rice, game art, untracked)
#   background.jpg               the current wallpaper, blurred + darkened like hyprlock
#   theme.conf                   colours of the active rice theme (current/palette-hyprlock.conf)
#
# Usage:
#   sddm/install.sh --test       build + preview in a window (no sudo, nothing installed;
#                                close the window or press Alt+F4 / Super+C to quit)
#   sddm/install.sh              build + install (asks for your sudo password)
#   sddm/install.sh --uninstall  remove the theme; SDDM goes back to its default look
#
# Re-run after switching rice theme or wallpaper: the login screen doesn't follow
# them by itself (that would need sudo every time).

set -euo pipefail

repo=$(cd "$(dirname "$0")/.." && pwd)
stage="$HOME/.cache/elden-rice/sddm-theme"
dest=/usr/share/sddm/themes/elden-ring
conf=/etc/sddm.conf.d/10-elden-ring.conf

if [[ "${1:-}" == "--uninstall" ]]; then
    sudo rm -rf "$dest" "$conf"
    echo "Removed. SDDM uses its default theme from the next boot."
    exit 0
fi

# ---- build ----------------------------------------------------------------------
rm -rf "$stage"
mkdir -p "$stage"
cp "$repo/sddm/elden-ring/Main.qml" "$repo/sddm/elden-ring/metadata.desktop" "$stage/"
cp "$repo/fonts/.local/share/fonts/cinzel/Cinzel[wght].ttf" "$stage/Cinzel.ttf"
cp "$repo/fonts/.local/share/fonts/cinzel/OFL.txt" "$stage/Cinzel-OFL.txt"

rune="$HOME/.local/share/elden-rice/malenia-rune.png"
[[ -f "$rune" ]] || { echo "Missing $rune (the rune picture)"; exit 1; }
cp "$rune" "$stage/rune.png"

# Wallpaper = whatever awww shows now (same as elden-lock does for hyprlock)
wall=$(awww query 2>/dev/null | sed -n 's/.*currently displaying: image: //p' | head -n1)
if [[ -z "$wall" || ! -f "$wall" ]]; then
    wall=$(readlink -f "$HOME/.cache/elden-rice/lock-wallpaper" 2>/dev/null || true)
fi

# Blur + darken it once here (cheaper and more reliable than doing it live in QML).
# Same idea as hyprlock.conf: blur, brightness 0.35.
if [[ -n "$wall" && -f "$wall" ]]; then
    python3 - "$wall" "$stage/background.jpg" <<'EOF'
import sys
from PIL import Image, ImageEnhance, ImageFilter
src, out = sys.argv[1], sys.argv[2]
img = Image.open(src).convert("RGB")
img.thumbnail((1920, 1920))                       # screen size is plenty
img = img.filter(ImageFilter.GaussianBlur(radius=max(img.size) / 110))
img = ImageEnhance.Brightness(img).enhance(0.35)
img = ImageEnhance.Contrast(img).enhance(0.9)
img.save(out, quality=92)
EOF
else
    echo "No wallpaper found; the login screen will use the plain background colour."
fi

# Colours: "$name = rgb(rrggbb)" / "rgba(rrggbbaa)" -> theme.conf "name=#rrggbb" / "#aarrggbb" (Qt order)
{
    echo "[General]"
    sed -nE 's/^\$([a-z_]+)[[:space:]]*=[[:space:]]*rgba?\(([0-9a-fA-F]{6})([0-9a-fA-F]{2})?\).*/\1 \2 \3/p' \
        "$HOME/.config/elden-theme/current/palette-hyprlock.conf" |
    while read -r name rgb alpha; do
        echo "$name=\"#${alpha}${rgb}\""
    done
} > "$stage/theme.conf"

echo "Built in $stage"

# ---- preview or install ----------------------------------------------------------
if [[ "${1:-}" == "--test" ]]; then
    # Test mode: a normal window, logging in is faked, so typing passwords here is harmless.
    exec sddm-greeter-qt6 --test-mode --theme "$stage"
fi

sudo rm -rf "$dest"
sudo cp -r "$stage" "$dest"
sudo chmod -R a+rX "$dest"
sudo mkdir -p /etc/sddm.conf.d
printf '# Written by Elden-Ring-Rice sddm/install.sh\n[Theme]\nCurrent=elden-ring\n' | sudo tee "$conf" >/dev/null
echo "Installed to $dest and enabled in $conf."
echo "You'll see it at the next boot (or log out)."
