#!/usr/bin/env bash
# Text + tooltip for the rune in waybar. The text is blank (the rune is a picture drawn by
# style.css; an empty text would hide the module). Waybar re-runs this when it reloads,
# which `elden-theme` triggers, so the tooltip always names the active theme.

case "$(basename "$(readlink ~/.config/elden-theme/current)")" in
    golden)      name="Golden";      other="Scarlet Rot" ;;
    scarlet-rot) name="Scarlet Rot"; other="Golden" ;;
    *)           name="?";           other="the next theme" ;;
esac

tip="Theme: $name\nLeft-click: power menu\nRight-click: switch to $other\nMiddle-click: wallpaper"
printf '{"text": "   ", "tooltip": "%s"}\n' "$tip"
