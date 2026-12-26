# Elden Ring Rice

An Elden Ring–themed [Hyprland](https://hypr.land) desktop for Arch Linux: dark fantasy,
gold filigree, sharp cut-corner frames and Cinzel serif type. Every part of the desktop
follows one of two switchable colour themes, from the boot menu to the terminal.

| Theme | Feel | Primary | Accent |
|---|---|---|---|
| **Golden** | Erdtree gold, amber and ember | `#c9a227` | `#d9822b` |
| **Scarlet Rot** | Malenia's bloom, dried blood | `#b3302e` | `#c9a227` |

Switch with `elden-theme golden | scarlet-rot | next` (or right-click the rune on the bar).
Running programs reload instantly.

## What's inside

| Part | Program | Notes |
|---|---|---|
| Window manager | Hyprland 0.55+ (**Lua config**) | sharp corners, gold gradient borders, soft glow, blur |
| Bar | waybar | three framed panels: rune + Roman-numeral workspaces · window title · tray, network, Bluetooth, flask battery, clock |
| Panel + notifications | Quickshell | dashboard (weather, calendar, volume/brightness, notifications), media, performance; toasts |
| Launcher / power menu | rofi 2.x | framed launcher at the bottom; power menu from the rune |
| Lock screen | hyprlock | glowing Great Rune, "You, I'm afraid, are maidenless" |
| Idle | hypridle | **YOU DIED** overlay, then lock, then screen off |
| Login screen | SDDM | same look as the lock screen |
| Boot menu | GRUB | "Which path, Tarnished?": Arch (scarlet) or Windows (stars) |
| Terminal | kitty + fastfetch + bash | rune logo, Elden Ring key names, gold prompt `◆ folder ›` |
| Apps | GTK 3/4, Qt (qt6ct), KDE | recoloured from the palette, sharp corners, Papirus-Dark with yellow folders |
| Cursor | own `Elden-Ring` theme | umber and parchment, built from an SVG sprite sheet |
| Wallpaper | awww + Quickshell | `Super + W` or middle-click the rune: card picker; the new wallpaper's character is drawn in |

## Layout

The repo is a set of [GNU stow](https://www.gnu.org/software/stow/) packages. Each
top-level folder mirrors your home folder, and `stow <folder>` links its files into place.

```
hypr/       ~/.config/hypr          Hyprland (hyprland.lua), hyprlock, hypridle
waybar/     ~/.config/waybar        the bar
quickshell/ ~/.config/quickshell    panel, notifications, YOU DIED, wallpaper picker + transitions
rofi/       ~/.config/rofi          launcher + power menu
kitty/      ~/.config/kitty         terminal
fastfetch/  ~/.config/fastfetch     system info
bash/       ~/.bashrc               prompt
gtk/ qt/    ~/.config/gtk-*, qt6ct  app colours
theme/      ~/.config/elden-theme   the two themes (palettes + frame images)
bin/        ~/.local/bin            elden-theme, elden-lock, battery/power scripts
fonts/      ~/.local/share/fonts    Cinzel (OFL)
cursors/    ~/.local/share/icons    Elden-Ring cursor
waypaper/ spotify-launcher/         small app settings
sddm/       (not stowed)            login screen, installed by sddm/install.sh
grub/       (not stowed)            boot menu, installed by grub/install.sh
```

Programs only read colours from `~/.config/elden-theme/current/`, a link to the active
theme. Switching themes just moves that link and reloads everything.

## Install

> Made for one machine (Arch, Intel graphics, 1920x1200 at 1.5 scale). It should work
> elsewhere, but expect to adjust monitor settings in `hyprland.lua`.

1. Packages (Arch):

   ```sh
   sudo pacman -S hyprland waybar rofi kitty fastfetch hyprlock hypridle stow \
       grim slurp wl-clipboard brightnessctl playerctl ttf-jetbrains-mono-nerd \
       adw-gtk-theme papirus-icon-theme qt6ct python-pillow python-numpy uv librsvg sddm \
       quickshell awww
   yay -S waypaper papirus-folders
   ```

2. Clone and link:

   ```sh
   git clone https://github.com/LtBaguette/Elden-Ring-Rice ~/Documents/Elden-Ring-Rice
   cd ~/Documents/Elden-Ring-Rice
   mkdir -p ~/.local/share/fonts ~/.local/share/icons ~/.local/bin   # so stow links only our files
   stow hypr waybar quickshell rofi kitty fastfetch bash gtk qt theme bin fonts cursors waypaper
   elden-theme golden
   ```

   If stow says a file already exists, move your old config out of the way first.
   Stow never overwrites files.

   For the wallpaper transition that draws the character (~1 GB: an AI cut-out model that
   runs locally; without it wallpapers spread in as patches instead):

   ```sh
   elden-wallfx install && elden-wallfx warm
   ```

3. Optional extras (need sudo):

   ```sh
   sddm/install.sh --test     # preview the login screen in a window
   sddm/install.sh            # install it
   grub/install.sh --preview  # build the boot menu + mock-up pictures (no sudo)
   grub/install.sh            # install it (dual-boot safe: boot entries are not changed)
   ```

4. Pictures the repo doesn't ship (game/fan art): the wallpapers in
   `~/Pictures/Wallpapers/Elden Ring/`, and in `~/.local/share/elden-rice/`
   `malenia-rune.png` (bar, lock screen, fastfetch), `avatar.png`, `you-died.png` and
   `flask-source.png` (turned into the battery icons by `bin/.local/bin/make-flask-icons.py`).

## Keys

| Keys | Action |
|---|---|
| `Super + Q` | terminal (kitty) |
| `Super + R` | app launcher (rofi) |
| `Super + E` | file manager (Dolphin) |
| `Super + D` | Quickshell panel |
| `Super + W` | wallpaper picker (arrows/scroll, Enter) |
| `Super + C` | close window |
| `Super + V` / `F` | float / fullscreen |
| `Super + 1…0` | workspace I…X (`+ Shift` moves the window) |
| `Super + S` | scratchpad workspace |
| `Super + Shift + S` | screenshot of an area (saved to `~/Pictures`, copied) |
| `Super + M` | exit Hyprland |
| Rune on the bar | left: power menu · right: next theme · middle: wallpaper picker |

## Credits

- [Cinzel](https://github.com/NDISCOVER/Cinzel) by Natanael Gama, SIL Open Font License.
- Wallpaper transitions and picker adapted from
  [pocket-dots](https://github.com/diegoMalagrida/pocket-dots) by Diego Malagrida, GPL-3.0.
- Elden Ring © FromSoftware / Bandai Namco. This is a fan project; no game assets are
  included in the repo.

## License

MIT, see [LICENSE](LICENSE), except these files, which are adapted from pocket-dots and stay
under [GPL-3.0](LICENSES/GPL-3.0.txt): `WallpaperFx.qml`, `WallpaperPicker.qml` and
`shaders/wallfx.frag` (+ `.qsb`) in `quickshell/.config/quickshell/`, and `bin/.local/bin/elden-wallfx`.
