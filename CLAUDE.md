# Elden Ring Rice — context for Claude

An Elden Ring–themed Hyprland rice: dark fantasy, gold accents, serif type.
See `PLAN.md` for the phase list and progress. Work on **one phase per session**.

## The user
- New to Linux and ricing: **explain every change** (what the file/option does and why),
  and say how to undo it.
- Commit after each step (small, descriptive commits).
- **No AI attribution anywhere**: no `Co-Authored-By` trailers, no "Generated with Claude"
  lines, no mention of Claude/AI in commit messages, PRs or code comments.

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
- Installed: waybar, awww (wallpaper daemon; replaced hyprpaper), waypaper (wallpaper picker GUI, awww backend), yay (AUR helper), hyprlock, hypridle, kitty, wofi, dunst, grim/slurp, stow.
- Wallpaper: `awww-daemon` + `waypaper --restore` autostart in `hyprland.lua`. waypaper
  rewrites `waypaper/.config/waypaper/config.ini` (all keys, comments stripped) whenever it
  saves, so keep explanations here, not in that file. Key settings: `backend = awww`,
  `folder = ~/Pictures/Wallpapers/Elden Ring`, `subfolders = True`, `use_xdg_state = True`
  (the chosen wallpaper lives in `~/.local/state/waypaper/state.ini`, untracked; it stores
  absolute paths, so update it if the folder is ever renamed).
  The rice's wallpapers live in `~/Pictures/Wallpapers/Elden Ring/` — the user keeps adding
  to it. The repo's `wallpapers` symlink points there; never copy images into the repo.
  The rest of `~/Pictures/Wallpapers` is a third-party git clone — don't run its scripts.
- GRUB config is at **`/boot/efi/grub/grub.cfg`** (not `/boot/grub`). Be careful: this is
  a dual-boot machine — never touch Windows/EFI entries without asking.

## Repo layout (GNU stow)
Each top-level directory is a stow *package* that mirrors `$HOME`:

```
hypr/.config/hypr/hyprland.lua   ->  ~/.config/hypr/hyprland.lua
waypaper/.config/waypaper/       ->  ~/.config/waypaper/
theme/.config/elden-theme/       ->  ~/.config/elden-theme/        (colour themes)
fonts/.local/share/fonts/cinzel  ->  ~/.local/share/fonts/cinzel   (Cinzel, OFL)
bin/.local/bin/elden-theme       ->  ~/.local/bin/elden-theme      (theme switcher)
waybar/.config/waybar/           ->  ~/.config/waybar/             (bar: config.jsonc + style.css)
wallpapers                       ->  symlink to ~/Pictures/Wallpapers/Elden Ring (not stowed)
```

- `~/.local/share/fonts` and `~/.local/bin` are real dirs (created before stowing) so stow
  links only our entries inside them — keep it that way.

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

## Themes (two, switchable — never merge them)
- `theme/.config/elden-theme/{golden,scarlet-rot}/` each hold `palette.lua` (Hyprland),
  `palette.css` (GTK `@define-color`, for waybar/wofi) and `kitty-colors.conf`.
  All themes use the **same key names**; keep a theme's three files in sync.
- `~/.config/elden-theme/current` is a symlink to the active theme (git-ignored).
  **Programs must only read from `current/`**, never from a named theme folder:
  - Hyprland: `local p = dofile(os.getenv("HOME") .. "/.config/elden-theme/current/palette.lua")`,
    colours via `p.hypr("primary", "ee")` -> `"rgba(c9a227ee)"`.
  - waybar/wofi CSS: `@import url("file:///home/ltbaguette/.config/elden-theme/current/palette.css");`
    then `@primary`, `@fg`, ...
  - kitty: `include ~/.config/elden-theme/current/kitty-colors.conf`.
- Switch: `elden-theme golden|scarlet-rot` (no args = show active). Its "Reload running
  programs" section must be extended whenever a phase makes a program read the theme.
- Keys: bg, surface, surface_hi, border, fg, fg_dim, primary, primary_hi, primary_dark,
  accent, accent2, red(_hi), green(_hi), blue(_hi), magenta(_hi), cyan(_hi), gold(_hi), black_hi.
  Use semantic keys (`primary`, `accent`) for theming so both themes look right.

| key | Golden | Scarlet Rot |
|---|---|---|
| bg | #0f0b08 | #0d0b0b |
| surface | #1c140e | #191514 |
| border | #43301c | #3b302a |
| fg | #ecdcbc | #e6dac4 |
| primary | #c9a227 gold | #b3302e scarlet rot |
| primary_dark | #8a6d1f | #7a1f2b dried blood |
| accent | #d9822b erdtree amber | #c9a227 gold |
| accent2 | #b5541f ember | #8a6d1f tarnished gold |

## Waybar
- Three sharp-cornered framed panels like the game menus (gold border, black hairlines,
  gold corner brackets drawn as background-gradient layers). Left: rune + Roman-numeral
  workspaces; centre: window title; right: tray/audio/brightness/network/bluetooth/
  battery/clock. Autostarted from `hyprland.lua`.
- Logo = Malenia's Great Rune image at `~/.local/share/elden-rice/malenia-rune.png`
  (game art: kept **outside the repo**, untracked; drawn via `#custom-rune` background-image).
- Battery = `custom/flask` (golden flask, fills from the bottom):
  style.css maps each to `~/.local/share/elden-rice/flask/flask-N.png`. Those images are
  generated (untracked) by `scripts/make-flask-icons.py ~/.local/share/elden-rice/flask-source.png
  ~/.local/share/elden-rice/flask`.
- Reload: `pkill -SIGUSR2 waybar` (style.css also auto-reloads on save). `elden-theme`
  sends SIGUSR2 so the bar picks up the new palette.

## Fonts
- Cinzel (headings/UI accents; variable font, weights Regular–Black) — family name `Cinzel`.
- JetBrains Mono Nerd Font (terminal/code/icons; pacman `ttf-jetbrains-mono-nerd`) —
  family name `JetBrainsMono Nerd Font`.
