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
- Installed: waybar, quickshell, awww (wallpaper daemon; replaced hyprpaper), waypaper (wallpaper picker GUI, awww backend), yay (AUR helper), hyprlock, hypridle, kitty, wofi, rofi, grim/slurp, stow.
  dunst is installed but **masked** (`systemctl --user mask dunst`) because Quickshell is the
  notification daemon; undo with `systemctl --user unmask dunst`.
- Wallpaper: `awww-daemon` + `elden-wallpaper --restore` autostart in `hyprland.lua` (see "Wallpaper
  picker + transitions"). waypaper is only a second picker now; it
  rewrites `waypaper/.config/waypaper/config.ini` (all keys, comments stripped) whenever it
  saves, so keep explanations here, not in that file. Key settings: `backend = none` +
  `post_command = ~/.local/bin/elden-wallpaper $wallpaper` (`backend` is also in state.ini, which wins),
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
bin/.local/bin/elden-wifi        ->  ~/.local/bin/elden-wifi       (themed nmtui, waybar network click)
waybar/.config/waybar/           ->  ~/.config/waybar/             (bar: config.jsonc + style.css)
cursors/.local/share/icons/Elden-Ring -> ~/.local/share/icons/Elden-Ring (cursor theme)
quickshell/.config/quickshell/   ->  ~/.config/quickshell/          (panel + notifications)
rofi/.config/rofi/               ->  ~/.config/rofi/                (launcher + power menu)
wallpapers                       ->  symlink to ~/Pictures/Wallpapers/Elden Ring (not stowed)
spotify-launcher/.config/spotify-launcher.conf -> Spotify runs native Wayland (sharp at 1.5 scale)
kitty/.config/kitty/             ->  ~/.config/kitty/               (terminal)
fastfetch/.config/fastfetch/     ->  ~/.config/fastfetch/           (system info + rune)
bash/.bashrc                     ->  ~/.bashrc                      (prompt, runs fastfetch)
gtk/.config/gtk-3.0, gtk-4.0     ->  ~/.config/gtk-{3,4}.0          (GTK app colours + corners)
qt/.config/qt6ct/                ->  ~/.config/qt6ct/               (Qt app style/colours/icons)
sddm/                            ->  NOT stowed: login screen theme, installed by sddm/install.sh
grub/                            ->  NOT stowed: boot menu theme, installed by grub/install.sh
```

- `~/.local/share/fonts`, `~/.local/share/icons` and `~/.local/bin` are real dirs (created before stowing) so stow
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
- Each theme also has `frame/` (panel.png, crest-top.png, crest-bottom.png, card.png, plate.png,
  knot.png, fleuron.png, sigil.png + SVG sources):
  UI frame pieces in that theme's colours, generated by
  `theme/.config/elden-theme/make-frames.py` (needs `rsvg-convert`). Re-run it after
  changing a `palette.css`; commit the output.
- `~/.config/elden-theme/current` is a symlink to the active theme (git-ignored).
  **Programs must only read from `current/`**, never from a named theme folder:
  - Hyprland: `local p = dofile(os.getenv("HOME") .. "/.config/elden-theme/current/palette.lua")`,
    colours via `p.hypr("primary", "ee")` -> `"rgba(c9a227ee)"`.
  - waybar/wofi CSS: `@import url("file:///home/ltbaguette/.config/elden-theme/current/palette.css");`
    then `@primary`, `@fg`, ...
  - kitty: `include ~/.config/elden-theme/current/kitty-colors.conf`.
- Switch: `elden-theme golden|scarlet-rot|next` (no args = show active). Its "Reload running
  programs" section must be extended whenever a phase makes a program read the theme.
- Keys: bg, surface, surface_hi, border, fg, fg_dim, primary, primary_hi, primary_dark,
  accent, accent2, red(_hi), green(_hi), blue(_hi), magenta(_hi), cyan(_hi), gold(_hi), black_hi.
  Plus `rot`, `rot_hi`, `rot_dark`: scarlet rot colours that are the **same in every theme**
  (#b3302e / #d04a3a / #7a1f2b), for things that are always rot-coloured.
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
- Three framed panels like the game's menus (look chosen by the user, keep it): cut
  corners, each a glowing gold diamond gripped by two matching filigree curls ("claw"),
  triple border lines (CSS `border-image` of `current/frame/panel.png`), small filigree
  crests top/bottom-centre (background layers). User dislikes rounded/soft shapes and
  big end ornaments. Left: rune + Roman-numeral
  workspaces; centre: no panel, just a glowing rune arc (`custom/arc`, no text; click =
  Quickshell panel); right: tray/network/
  bluetooth/battery/clock (volume + brightness live in the panel). Autostarted from `hyprland.lua`.
- Logo = Malenia's Great Rune image at `~/.local/share/elden-rice/malenia-rune.png`
  Rune clicks (`custom/rune`): left = power menu (`scripts/power-menu.sh`, rofi
  `power.rasi`), right = `elden-theme next` (Golden <-> Scarlet Rot), middle = wallpaper picker.
  No tooltip (user doesn't want one).
  (game art: kept **outside the repo**, untracked; drawn via `#custom-rune` background-image).
- Rune arc = `~/.local/share/elden-rice/rune-arc.png` (+ `rune-arc-hover.png`, brighter), cut
  out of the user's screenshot `rune-arc-source.png` (untracked game art) by
  `scripts/make-rune-arc.py SOURCE OUT_DIR` (brightness -> alpha, dark halo under it).
  `#custom-arc` min-width 170px = `pillW` in quickshell `Panel.qml`; keep them equal.
- Battery = `custom/flask` (golden flask, fills from the bottom):
  style.css maps each to `~/.local/share/elden-rice/flask/flask-N.png`. Those images are
  generated (untracked) by `scripts/make-flask-icons.py ~/.local/share/elden-rice/flask-source.png
  ~/.local/share/elden-rice/flask`.
- Waybar's PATH lacks `~/.local/bin`: call our scripts by full path (`~/.local/bin/elden-...`).
- Reload: `pkill -SIGUSR2 waybar` (style.css also auto-reloads on save). `elden-theme`
  sends SIGUSR2 so the bar picks up the new palette.

## Hyprland look (phase 3)
- Motion (phase 8) in `hypr/.config/hypr/animations.lua`: curves slam (in, overshoot),
  trapdoor (out, falls), drag (moves/workspaces); rotating `borderangle` gleam.
- `hyprland.lua` loads `current/palette.lua` as `p` before LOOK AND FEEL: rounding 0 (sharp),
  border 2px gradient `primary_hi -> primary_dark` 45deg (inactive: `border`), active shadow =
  faint `primary` glow, unfocused windows 70% opaque, gaps 6 / {12,20,20,20} (20 = waybar side margins), blur 6x2 + noise.
- `elden-theme` runs `hyprctl reload` (safe: autostart is inside `hl.on("hyprland.start")`).
- Lua gotcha: `gaps_out` takes a number or `{ top=, right=, bottom=, left= }`, not a string.

## Wi-Fi picker (elden-wifi)
- Waybar network click runs `elden-wifi`: nmtui in kitty (class `elden-wifi`, title "Sites of Grace"),
  floated/centred 760x480 by the `float-elden-wifi` window rule; a second click focuses it.
- Colours = `NEWT_COLORS` with ANSI names (brown = gold, `default` = kitty's see-through bg), so it
  follows the theme via kitty like fastfetch; no per-theme file. Undo: on-click back to `kitty -e nmtui`.

## Rofi (launcher, SUPER+R; power menu from the rune)
- rofi 2.x, native Wayland. `config.rasi` (behaviour) -> `elden.rasi` (look, bottom-centre,
  frame `current/frame/rofi.png`) ; `power.rasi` (top-left, `rofi-power.png`) imports elden.rasi.
- Colours: `current/palette.rasi` (hyphenated keys, e.g. `primary-dark`; keep in sync with
  the other palette files). Blur: `blur-rofi` layer rule in hyprland.lua.
- rasi gotchas: no double quotes inside comments (whole file silently ignored), no `_` in
  names, no `\n` inside `[...]` optional blocks, no `@variables` in gradients.

## Quickshell (panel + notifications)
- `qs` (autostarted) runs `~/.config/quickshell/shell.qml`; it hot-reloads on save, but
  **restart it** (`pkill -x qs; qs &`) after changing `IpcHandler` functions.
  Errors: run `qs` in a terminal. Qt version warning at startup = rebuild/update quickshell.
- Panel: `PanelWindow` namespace `elden-panel` (blur layer rule in hyprland.lua), opened by the
  centre rune arc / SUPER+D. Grows out of the arc (user's idea, keep it): an Overlay layer at
  waybar's height starts as an invisible frame the arc's size (`pillW`) that fades in while it
  extends sideways into the tab bar (no black box over the arc), then drops down (OutBack thud); closing reverses it.
  Hyprland's layer animation is off for it (`no-anim-elden-panel` in `animations.lua`). Tabs Dashboard, Media, Performance (`tabs/`, cards in `cards/`).
  Closes on SUPER+D / rune arc / Esc (when focused), **not** on click outside (user's choice).
  SUPER+Tab = next tab (`panel next`, no-op while closed).
- IPC: `qs ipc call panel toggle|open|close|next`, `qs ipc call panel tab media`,
  `qs ipc call notifs clear|dnd`, `qs ipc call theme reload` (called by `elden-theme`).
  Don't name IPC functions `show`/`list`/`call` (clash with `qs ipc` sub-commands).
- `Theme.qml` singleton parses `current/palette.css` (no extra palette file). `Frame.qml` =
  claw frame from `current/frame/card.png` (9-slice, drawn at 2x).
- Ornaments (user wants lots of Elden Ring-style detail; keep sharp, small ornaments):
  `Card.qml` = `plate.png` 9-slice frame + top sheen + `Heading` (`title` only: the user
  had the small grey names on the right, e.g. Strength/Mind, removed; don't add them back).
  `Heading.qml` (fleuron + title + fading line), `Divider.qml` (fading lines + `knot.png`),
  `Sigil.qml` (faint slowly turning rune circle), `Gauge.qml` (HP-bar style: diamond caps,
  notches, bright edge, optional diamond thumb); `VBar.qml` matches it vertically.
  Flavour text (item-description style, italic Cinzel) on the flask/power/empty states.
- `Wave.qml` (Media tab) = live wave of the sound: `scripts/spectrum.py` (pw-record on the output's
  monitor + numpy FFT, needs `python-numpy`) prints 40 bands at 50 fps, QML draws 3 layers. Runs only
  while the tab is visible and the player is playing. Tuning: `drift`, `layers` (QML), `CURVE`, `TILT` (script).
- `Notifs.qml` singleton = NotificationServer; toasts (`Toasts.qml`, namespace `elden-toast`)
  top-right, hidden while the panel is open; every toast hides after 15 s (still listed in the
  panel until dismissed); DND toggle on the Dashboard card.
- Icons: Nerd Font glyphs; write them as `"\u{f0xxx}"` escapes in QML (raw glyphs have
  been lost when files were written).
- Weather from wttr.in (location by IP), status picture `~/.local/share/elden-rice/avatar.png`,
  battery uses the flask images, brightness via brightnessctl (`intel_backlight`).

## Wallpaper picker + transitions
- Adapted from pocket-dots (GPL-3.0; keep the credit headers and `LICENSES/GPL-3.0.txt`).
- Always change the wallpaper with `elden-wallpaper IMAGE`: saves the path in
  `~/.local/state/elden-rice/wallpaper`, asks `elden-wallfx pick` for the effect, then
  `qs ipc call wallfx play ...`; plain awww fade if anything is missing. awww stays the real wallpaper
  (lock/login screens read `awww query`).
- `WallpaperFx.qml` (namespace `elden-wallfx`, Bottom layer) + `shaders/wallfx.frag`: `outline` (character
  drawn first) or `spread` (patches). Tuning: `msOutline`, `msSpread`, `lineW`, `glow`. Smoothness:
  `qs ipc call wallfx stats`. After editing the shader run qsb (command in its header) and restart qs.
- `elden-wallfx`: maps in `~/.cache/elden-rice/wallfx`, model + venv (1 GB) in `~/.local/share/elden-wallfx`.
  ~11 s of CPU per new wallpaper, once (`warm` runs when the picker opens). File names listed in
  `~/.config/elden-wallfx/no-outline` always get `spread`.
- `WallpaperPicker.qml` (SUPER+W, `qs ipc call wallpaper toggle`, namespace `elden-wallpaper`): slanted
  cards from `~/.cache/elden-rice/wallpaper-thumbs` (`elden-wallfx thumbs`); top level of the folder only.

## Lock + idle (phase 5)
- Lock screen = hyprlock, idea "Great Rune": `hypr/.config/hypr/hyprlock.conf` (hyprlock still
  uses hyprlang - that's correct, only Hyprland is Lua). Glowing Malenia rune, Cinzel clock/date,
  password as text over a thin line + diamond, placeholder "You, I'm afraid, are maidenless".
  Colours: `current/palette-hyprlock.conf` (`$primary`, `$glow`, ... per theme; keep in sync).
- Always lock with `elden-lock` (bin package): links the current awww wallpaper to
  `~/.cache/elden-rice/lock-wallpaper` (hyprlock's background), then runs hyprlock.
  Previews (`elden-lock --grace 60`, or killing hyprlock) end PAM without a password and
  **count as failed logins**: 3 within 15 min = pam_faillock locks the account for 10 min, so
  even the right password is refused. Avoid repeated previews; reset with
  `sudo faillock --user ltbaguette --reset` (from a TTY: Ctrl+Alt+F3). grim can't capture the lock screen.
- Idle = `hypr/.config/hypr/hypridle.conf`: 29 min `qs ipc call youdied die` (on resume `revive`),
  30 min `loginctl lock-session` (-> elden-lock), 35 min screen off, lock before sleep.
  Screen on/off in Lua Hyprland: `hyprctl dispatch 'hl.dsp.dpms({ action = "off" })'`.
- "YOU DIED" = `quickshell/YouDied.qml`, overlay layer, namespace `elden-youdied`; picture is the
  user's screenshot `~/.local/share/elden-rice/you-died.png` (untracked, like the rune).
- Restart hypridle after edits: `pkill hypridle; hypridle &`.

## Login screen (SDDM)
- SDDM = the login screen after boot (hyprlock only locks a running session). Theme
  `sddm/elden-ring/` (Main.qml, Qt6, `QtVersion=6`) is a copy of the hyprlock look + session
  switcher (bottom-left) and RESTART / SHUT DOWN (bottom-right).
- SDDM can't read /home (700), so `sddm/install.sh` builds a self-contained copy in
  `~/.cache/elden-rice/sddm-theme`: Cinzel.ttf, rune.png, background.jpg (current wallpaper,
  blurred/darkened with PIL), theme.conf (colours from `current/palette-hyprlock.conf`).
- `sddm/install.sh --test` = preview window (fake login, no sudo, safe). `sddm/install.sh` =
  sudo copy to `/usr/share/sddm/themes/elden-ring` + `/etc/sddm.conf.d/10-elden-ring.conf`.
  `--uninstall` removes both. Re-run after changing theme/wallpaper (not automatic: needs sudo).

## Boot menu (GRUB, phase 8)
- "Which path, Tarnished?": red pill / blue pill idea. Two framed pictures, Arch (red,
  Malenia wallpaper 1274286.jpg) and Windows (blue, the blade-runner wallpaper); the
  highlighted one lights up. Dark column on the right shows the entry name + countdown.
- Trick: icons per menu-entry class (`icons/arch.png`, `icons/windows.png`) are pictures of
  the whole left part of the screen (1300x1200); items are screen-tall so only the selected one
  shows. Entries without those classes (Advanced options, UEFI Firmware) show `background.png`
  (nothing lit) - their names stay readable in the column. Boot entries are NOT modified.
- `grub/make-theme.py` renders it (PIL + `grub-mkfont` for Cinzel .pf2) for 1920x1200;
  `grub/install.sh --preview` = build + mock-ups in `~/.cache/elden-rice/grub-theme` (no sudo);
  `grub/install.sh` = sudo copy to `/boot/efi/grub/themes/elden-ring`, sets GRUB_THEME,
  GRUB_GFXMODE=1920x1200,auto, GRUB_TERMINAL_OUTPUT=gfxterm, GRUB_DISABLE_BOOTNEXT=true in
  /etc/default/grub (backup `/etc/default/grub.before-elden-ring`), runs grub-mkconfig.
  `--uninstall` restores the backup. Pictures: ARCH_WALL/WINDOWS_WALL(+_FOCUS) env vars.
- Windows partition uses BitLocker: keep the recovery key handy when changing boot stuff.

## Cursor
- Own cursor theme `Elden-Ring` (umber fill, parchment outline). Shapes come from the user's
  3x3 sprite sheet `src/sprite-sheet.svg` (64x64 cells, `<g id="cursor-NAME">`); resize
  arrows aren't on the sheet and are drawn in the script in the same style; the wait/progress
  arc is rotated to animate. Built by
  `cursors/.local/share/icons/Elden-Ring/src/make-cursors.py` (writes `../cursors/`, Xcursor
  files packed in Python, no xcursorgen; aliases as symlinks; rest inherits Adwaita).
- Set by `XCURSOR_THEME` in hyprland.lua + `gsettings ... cursor-theme` at login.
  Apply live: `hyprctl setcursor Elden-Ring 24`.

## Terminal (phase 6)
- kitty: `kitty.conf` includes `current/kitty-colors.conf`; JetBrains Mono Nerd Font 11,
  padding, `background_opacity 0.88` (Hyprland blurs it), beam cursor + `cursor_trail`, slant tabs.
  Reload: Ctrl+Shift+F5 or `pkill -SIGUSR1 -x kitty` (`elden-theme` does this).
- fastfetch: logo = `~/.local/share/elden-rice/malenia-rune.png` (same picture as waybar's rune,
  width 18; user's choice after trying gold/recoloured/cut-out versions, which they disliked.
  `fastfetch/.config/fastfetch/make-rune.py` and the `fastfetch-rune*.png` files are from those
  tries and unused) via `kitty-direct` (only works in kitty), `width` only (no
  `height`, so kitty keeps the aspect ratio; both = stretched). Elden Ring key
  names, "Great Rune" line = active theme. Colours are ANSI names (`yellow` = color3 = gold in
  both themes) so they follow the theme with no per-theme file. fastfetch 2.x: no CLI module
  options (`--host-format` errors); test formats with a temp config `fastfetch -c file.jsonc`.
- `.bashrc`: prompt `◆ folder ›` (ANSI 33/90), runs fastfetch when `$KITTY_WINDOW_ID` is set and
  `SHLVL` is 1 (kitty gives its shell SHLVL=0 -> 1). Old .bashrc: `~/.config-backup-2026-12-02/.bashrc.before-phase6`.

## GTK / Qt / icons (phase 7)
- Every theme folder also holds `gtk3.css`, `gtk4.css`, `qt6ct-colors.conf`, `kdeglobals.ini`,
  generated from its `palette.css` by `theme/.config/elden-theme/make-app-colors.py` (re-run
  after palette changes, commit the output; don't hand-edit them).
- GTK: base theme `adw-gtk3-dark` (pacman `adw-gtk-theme`), set with gsettings at login in
  hyprland.lua (+ `color-scheme prefer-dark`, `icon-theme Papirus-Dark`). `gtk/.../gtk.css`
  imports `current/gtk3.css` / `current/gtk4.css` (libadwaita colour names / CSS variables;
  plain GTK4 apps like pavucontrol follow them too) and sets `border-radius: 0` (radios stay round).
  `settings.ini` = fallback only. Font stays Adwaita Sans (user's choice).
- Qt: `QT_QPA_PLATFORMTHEME=qt6ct` (hl.env), `qt6ct.conf` = Fusion + `current/qt6ct-colors.conf`
  + Papirus-Dark. The qt6ct GUI rewrites qt6ct.conf on Apply (comments lost).
- KDE apps (Dolphin) ignore the qt6ct palette: KDE Frameworks apply a named colour scheme
  (`[UiSettings] ColorScheme` in their rc, falling back to kdeglobals; default = light Breeze).
  `apply-kde-colors.py` (run by `elden-theme`) links `~/.local/share/color-schemes/EldenRing.colors`
  -> `current/kdeglobals.ini` and merges that file's keys into `~/.config/kdeglobals` (other keys kept).
  Pre-phase-7 kdeglobals: `~/.config-backup-2026-12-02/kdeglobals.before-phase7`.
- Icons: Papirus-Dark, folders recoloured yellow system-wide with
  `sudo papirus-folders -C yellow --theme Papirus-Dark` (undo: `-D`). One colour for all themes.
- Theme switches reach GTK/Qt/KDE windows opened afterwards; open ones keep old colours.

## Fonts
- Cinzel (headings/UI accents; variable font, weights Regular–Black) — family name `Cinzel`.
- JetBrains Mono Nerd Font (terminal/code/icons; pacman `ttf-jetbrains-mono-nerd`) —
  family name `JetBrainsMono Nerd Font`.
