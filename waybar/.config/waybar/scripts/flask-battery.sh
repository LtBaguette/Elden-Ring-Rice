#!/usr/bin/env bash
# Battery as a flask, for waybar's "custom/flask" module.
# Prints one line of JSON: text = percentage, class = which flask image style.css shows
# (lvl-0 ... lvl-100, rounded to the nearest 10) plus the charging/warning state.
# Test it: run this script in a terminal.

bat=/sys/class/power_supply/BAT0
cap=$(<"$bat/capacity")       # 0-100
status=$(<"$bat/status")      # Charging / Discharging / Full / Not charging

lvl=$(( (cap + 5) / 10 * 10 ))
(( lvl > 100 )) && lvl=100

classes="\"lvl-$lvl\""
case "$status" in
    Charging)       classes+=", \"charging\"" ;;
    Full|"Not charging") classes+=", \"plugged\"" ;;
    *)  if   (( cap <= 10 )); then classes+=", \"critical\""
        elif (( cap <= 25 )); then classes+=", \"warning\""; fi ;;
esac

printf '{"text": "%s", "tooltip": "Flask: %s%% (%s)", "class": [%s]}\n' \
    "$cap" "$cap" "$status" "$classes"
