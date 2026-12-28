#!/bin/sh
# Super+G: turn effects off, make windows more solid and GameMode on, press again to undo.
flag="${XDG_RUNTIME_DIR:-/tmp}/gaming-mode"

if [ -e "$flag" ]; then
    rm -f "$flag"
    pkill -f '^gamemoded -r'
    hyprctl reload
    notify-send "Gaming mode off" "Effects restored"
else
    touch "$flag"
    hyprctl eval 'hl.config({ decoration = { active_opacity = 1.0, inactive_opacity = 0.95, blur = { enabled = false }, shadow = { enabled = false } }, animations = { enabled = false } })'
    if command -v gamemoded >/dev/null; then
        # holds GameMode active until the process is stopped
        setsid -f gamemoded -r >/dev/null 2>&1
        notify-send "Gaming mode on" "Effects off, GameMode active"
    else
        notify-send "Gaming mode on" "Effects off (GameMode isn't installed)"
    fi
fi
