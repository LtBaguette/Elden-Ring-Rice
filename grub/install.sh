#!/usr/bin/env bash
# Build and install the Elden Ring GRUB theme (the boot menu: Arch or Windows).
#
# NOT a stow package: GRUB reads its theme from the EFI partition at boot, long
# before /home exists, so the theme is copied to /boot/efi/grub/themes/elden-ring.
# The pictures are made from your wallpapers (game/fan art, never in the repo) by
# grub/make-theme.py, in ~/.cache/elden-rice/grub-theme first.
#
# Usage:
#   grub/install.sh --preview     build only + write preview-*.png mock-ups (no sudo)
#   grub/install.sh               build + install (asks for your sudo password; run it in kitty)
#   grub/install.sh --uninstall   put /etc/default/grub back as it was, remove the theme
#
# Which pictures: set ARCH_WALL / WINDOWS_WALL (file paths) and ARCH_FOCUS /
# WINDOWS_FOCUS (0 = keep the left edge of the picture, 1 = the right edge), e.g.
#   ARCH_WALL=~/Pictures/Wallpapers/Elden\ Ring/1217648.jpg grub/install.sh --preview
#
# What install changes in /etc/default/grub (a backup is kept as
# /etc/default/grub.before-elden-ring, used by --uninstall):
#   GRUB_THEME            points GRUB at the theme
#   GRUB_GFXMODE          1920x1200 (the screen's own size; the pictures are made for it),
#                         falls back to auto if the firmware can't do it
#   GRUB_TERMINAL_OUTPUT  gfxterm = graphical menu (needed for themes)
#   GRUB_DISABLE_BOOTNEXT true = no extra "Windows Boot Manager (EFI BootNext)" entry
#                         (a second way to start Windows; the normal Windows entry stays)
# then regenerates /boot/efi/grub/grub.cfg with grub-mkconfig. Boot entries themselves
# are not touched. If GRUB can't load the theme it simply shows its plain text menu.
#
# Re-run after changing palette/theme or the pictures (needs sudo, so not automatic).

set -euo pipefail

repo=$(cd "$(dirname "$0")/.." && pwd)
stage="$HOME/.cache/elden-rice/grub-theme"
dest=/boot/efi/grub/themes/elden-ring
cfg=/boot/efi/grub/grub.cfg
defaults=/etc/default/grub
backup=/etc/default/grub.before-elden-ring
size=1920x1200

walls="$HOME/Pictures/Wallpapers/Elden Ring"
ARCH_WALL=${ARCH_WALL:-"$walls/1274286.jpg"}     # Malenia kneeling (red)
ARCH_FOCUS=${ARCH_FOCUS:-0.55}
WINDOWS_WALL=${WINDOWS_WALL:-"$walls/elden-ring-blade-runner-2049-girl-4k-wallpaper-uhdpaper.com-476@5@k.jpg"}  # blue, stars
WINDOWS_FOCUS=${WINDOWS_FOCUS:-0.2}

if [[ "${1:-}" == "--uninstall" ]]; then
    if sudo test -f "$backup"; then
        sudo cp "$backup" "$defaults"
        sudo rm "$backup"
    fi
    sudo rm -rf "$dest"
    sudo grub-mkconfig -o "$cfg"
    echo "Removed. GRUB shows its default menu from the next boot."
    exit 0
fi

# ---- build ----------------------------------------------------------------------
for f in "$ARCH_WALL" "$WINDOWS_WALL"; do
    [[ -f "$f" ]] || { echo "Missing picture: $f (set ARCH_WALL / WINDOWS_WALL)"; exit 1; }
done
rm -rf "$stage"
preview=()
[[ "${1:-}" == "--preview" ]] && preview=(--preview)
python3 "$repo/grub/make-theme.py" "$stage" --size "$size" \
    --arch-wall "$ARCH_WALL" --arch-focus "$ARCH_FOCUS" \
    --windows-wall "$WINDOWS_WALL" --windows-focus "$WINDOWS_FOCUS" "${preview[@]}" \
    2> >(grep -v 'unsupported font feature' >&2)     # harmless grub-mkfont noise

if [[ "${1:-}" == "--preview" ]]; then
    echo "Previews: $stage/preview-arch.png, preview-windows.png, preview-other.png"
    exit 0
fi

# ---- install ----------------------------------------------------------------------
set_key() {   # set_key NAME VALUE: replace NAME=... (even if commented out) or append it
    if sudo grep -qE "^#?[[:space:]]*$1=" "$defaults"; then
        sudo sed -i -E "s|^#?[[:space:]]*$1=.*|$1=\"$2\"|" "$defaults"
    else
        echo "$1=\"$2\"" | sudo tee -a "$defaults" >/dev/null
    fi
}

sudo test -f "$backup" || sudo cp "$defaults" "$backup"
sudo rm -rf "$dest"
sudo mkdir -p "$dest"
sudo cp -r "$stage"/. "$dest"/
set_key GRUB_THEME "$dest/theme.txt"
set_key GRUB_GFXMODE "$size,auto"
set_key GRUB_TERMINAL_OUTPUT gfxterm
set_key GRUB_DISABLE_BOOTNEXT true
sudo grub-mkconfig -o "$cfg"
echo
echo "Installed to $dest. You'll see it at the next boot."
echo "Undo: grub/install.sh --uninstall"
