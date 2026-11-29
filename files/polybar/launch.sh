#!/usr/bin/env bash
# Relance polybar sur chaque écran.

polybar-msg cmd quit >/dev/null 2>&1 || killall -q polybar
while pgrep -u "$UID" -x polybar >/dev/null; do sleep 0.2; done

LOG="${XDG_RUNTIME_DIR:-/tmp}/polybar.log"
: > "$LOG"

for m in $(polybar --list-monitors | cut -d: -f1); do
    MONITOR="$m" polybar --reload noir >>"$LOG" 2>&1 &
done
