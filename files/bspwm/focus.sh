#!/usr/bin/env bash
# Mode focus : cache la barre, coupe les gaps et met les notifications en pause.
state="${XDG_RUNTIME_DIR:-/tmp}/rice-focus"

if [ -e "$state" ]; then
    rm -f "$state"
    polybar-msg cmd show >/dev/null 2>&1
    bspc config window_gap "$("$HOME/.local/bin/ricectl" get windows.gap 2>/dev/null || echo 10)"
    dunstctl set-paused false
    dunstify -a focus -u low -t 1500 -h string:x-dunst-stack-tag:focus "Mode focus" "désactivé"
else
    touch "$state"
    dunstify -a focus -u low -t 1200 -h string:x-dunst-stack-tag:focus "Mode focus" "activé"
    sleep 1.2
    polybar-msg cmd hide >/dev/null 2>&1
    bspc config window_gap 0
    dunstctl set-paused true
fi
