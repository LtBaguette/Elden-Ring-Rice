#!/usr/bin/env bash
# Power menu for the rune in waybar (left-click). Shows four choices in rofi
# (look: ~/.config/rofi/power.rasi) and runs the one you pick. Esc closes it.

lock="󰌾  Lock"
logout="󰍃  Log out"
reboot="󰜉  Reboot"
poweroff="󰐥  Shut down"

# Toggle: if the menu is already open, a second click closes it
pkill -x rofi && exit 0

choice=$(printf '%s\n' "$lock" "$logout" "$reboot" "$poweroff" |
    rofi -dmenu -i -p "" -theme ~/.config/rofi/power.rasi)

case "$choice" in
    "$lock")     "$HOME/.local/bin/elden-lock" ;;   # full path: waybar's PATH lacks ~/.local/bin
    "$logout")   command -v hyprshutdown >/dev/null && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()' ;;
    "$reboot")   systemctl reboot ;;
    "$poweroff") systemctl poweroff ;;
esac
