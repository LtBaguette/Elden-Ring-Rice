# Plan

One phase per session. Tick items off as they're done.

- [x] **0 — Setup**: move configs into this repo, link them back with GNU stow, write CLAUDE.md
- [x] **1 — Foundation**: two switchable themes (Golden, Scarlet Rot), fonts (Cinzel + JetBrains Mono), wallpaper folder
- [x] **2 — Waybar**: floating islands, Roman-numeral workspaces, live theme reload
- [x] **2b — Panel (Quickshell)**: centre pill / SUPER+D opens a framed panel with tabs
  Dashboard (weather, status, clock, calendar, volume/brightness, notifications),
  Media (MPRIS) and Performance (CPU/RAM/heat/disk, battery, power profile)
- [x] **3 — Hyprland look**: borders, gaps, rounding, shadows, blur
- [x] **4 — Launcher + notifications**: rofi launcher (SUPER+R) + rune power menu; notifications = Quickshell (2b, dunst masked)
- [x] **5 — Lock/idle**: Great Rune hyprlock (`elden-lock`), hypridle, "YOU DIED" idle overlay
- [x] **5b — Login screen**: SDDM theme matching the lock screen (`sddm/install.sh`)
- [x] **6 — Terminal + fastfetch**: kitty, fastfetch (rune logo), gold bash prompt
- [x] **7 — GTK/Qt/cursor/icons**: GTK + Qt/KDE apps recoloured from the palette (follow theme switches), sharp corners, Papirus-Dark with yellow folders, own Elden-Ring cursor
- [ ] **8 — Polish**: animations (heavy "trapdoor/slam/drag" motion for windows, workspaces,
  rofi, the panel, toasts and waybar's workspaces; border gleam = rotating gradient border;
  beziers in the Quickshell plan), keybind for `elden-theme` (maybe per-theme wallpaper), ~~GRUB theme~~ (`grub/install.sh`, written; install + check at boot), screenshots (grim/slurp), ~~README~~

## Notes / follow-ups
- Launcher is rofi (wofi no longer used).
