# Elden Ring Rice — context for Claude

An Elden Ring–themed Hyprland rice: dark fantasy, gold accents, serif type.
See `PLAN.md` for the phase list and progress. Work on **one phase per session**.

## The user
- New to Linux and ricing: **explain every change** (what the file/option does and why),
  and say how to undo it.
- Commit after each step (small, descriptive commits).

## System
- Arch Linux on an ASUS Vivobook, Intel graphics, dual-boot with Windows.
- Hyprland 0.55+ (currently 0.57.2) using the **Lua config**: `~/.config/hypr/hyprland.lua`
  (`hyprctl systeminfo` reports `configProvider: lua`).
  - **Never use hyprlang syntax** (`exec-once = ...`, `bind = ...`, `general { }`) from old
    tutorials. Use the Lua API: `hl.config({...})`, `hl.bind(...)`, `hl.exec_cmd(...)`,
    `hl.on("hyprland.start", fn)`, `hl.window_rule({...})`, etc.
  - Split config into modules and `require()` them from `hyprland.lua`.
  - `hypr/.config/hypr/hyprland.conf` is a stale hyprlang leftover; Hyprland ignores it. Safe to delete.
- sudo needs a password: the user runs sudo commands in their own terminal (kitty, Super+Q),
  not via `!` in Claude Code (no TTY there).
- Installed: waybar, awww (wallpaper daemon; replaced hyprpaper), waypaper (wallpaper picker GUI, awww backend, folder ~/Pictures/Wallpapers), yay (AUR helper), hyprlock, hypridle, kitty, wofi, dunst, grim/slurp, stow.
- Wallpaper: `awww-daemon` + `waypaper --restore` autostart in `hyprland.lua`. waypaper
  rewrites `waypaper/.config/waypaper/config.ini` (all keys, comments stripped) whenever it
  saves, so keep explanations here, not in that file. Key settings: `backend = awww`,
  `folder = ~/Pictures/Wallpapers`, `subfolders = True`, `use_xdg_state = True` (the chosen
  wallpaper lives in `~/.local/state/waypaper/state.ini`, untracked).
  `~/Pictures/Wallpapers` is a third-party wallpaper git clone — don't run its scripts.
- GRUB config is at **`/boot/efi/grub/grub.cfg`** (not `/boot/grub`). Be careful: this is
  a dual-boot machine — never touch Windows/EFI entries without asking.

## Repo layout (GNU stow)
Each top-level directory is a stow *package* that mirrors `$HOME`:

```
hypr/.config/hypr/hyprland.lua   ->  ~/.config/hypr/hyprland.lua
waybar/.config/waybar/...        ->  ~/.config/waybar/...   (later phases)
```

- `.stowrc` sets `--target=~`. Folding is on: when `~/.config/<app>` doesn't exist, stow
  links the whole directory (`~/.config/hypr -> repo/hypr/.config/hypr`). Files apps create
  there land in the repo — check `git status` and don't commit junk.
- Link a package: `stow <pkg>` from the repo root. Unlink: `stow -D <pkg>`.
  Re-link after adding files: `stow -R <pkg>`.
- Edit files **in the repo**; the symlinks make the changes live immediately.
- Adding a new app: create `<app>/.config/<app>/...` here, then `stow <app>`.
  If a real config dir already exists, `mv` it into the repo and `stow` in the same command
  (stow refuses to overwrite real files; the app is config-less in between).
- Backup of the pre-stow configs: `~/.config-backup-2026-12-02/`.

## Style
- Palette/fonts are defined in phase 1; reuse them everywhere rather than hardcoding new colors.
- Fonts: Cinzel (headings/UI accents), JetBrains Mono (terminal/code).
