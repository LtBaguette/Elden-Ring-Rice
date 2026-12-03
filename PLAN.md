# Plan

One phase per session. Tick items off as they're done.

- [x] **0 — Setup**: move configs into this repo, link them back with GNU stow, write CLAUDE.md
- [x] **1 — Foundation**: two switchable themes (Golden, Scarlet Rot), fonts (Cinzel + JetBrains Mono), wallpaper folder
- [x] **2 — Waybar**: floating islands, Roman-numeral workspaces, live theme reload
- [x] **2b — Panel (Quickshell)**: centre pill / SUPER+D opens a framed panel with tabs
  Dashboard (weather, status, clock, calendar, volume/brightness, notifications),
  Media (MPRIS) and Performance (CPU/RAM/heat/disk, battery, power profile)
- [ ] **3 — Hyprland look**: borders, gaps, rounding, shadows, blur, animations
  (heavy "trapdoor/slam/drag" motion for windows, workspaces, rofi, the panel, toasts and
  waybar's workspaces; border gleam needs the gradient border from this phase)
- [ ] **4 — Launcher + notifications**: launcher = rofi; notifications = Quickshell (done in 2b, dunst masked)
- [ ] **5 — Lock/idle**: hyprlock, hypridle
- [ ] **6 — Terminal + fastfetch**: kitty, fastfetch
- [ ] **7 — GTK/Qt/cursor/icons** (cursor done: own Elden-Ring theme)
- [ ] **8 — Polish**: keybind for `elden-theme` (maybe per-theme wallpaper), GRUB theme (`/boot/efi/grub/grub.cfg`), screenshots (grim/slurp), README

## Notes / follow-ups
- `hyprland.lua` sets `menu = "hyprlauncher"`; switch to wofi in phase 4.
