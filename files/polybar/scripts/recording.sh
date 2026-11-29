#!/usr/bin/env bash
# Indicateur d'enregistrement d'écran (vide si rien ne s'enregistre).
# usage : recording.sh <couleur>
pid="${XDG_RUNTIME_DIR:-/tmp}/rice-rec.pid"
if [ -f "$pid" ] && kill -0 "$(cat "$pid")" 2>/dev/null; then
    start=$(stat -c %Y "$pid"); s=$(( $(date +%s) - start ))
    printf '%%{F%s}● REC%%{F-} %02d:%02d\n' "${1:-#e06c75}" $((s / 60)) $((s % 60))
else
    echo ""
fi
