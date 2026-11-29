#!/usr/bin/env bash
# Mises à jour Arch en attente (+ AUR si yay/paru).
# usage : updates.sh <icône>      -> affiche le nombre (vide si 0)
#         updates.sh run          -> lance la mise à jour (dans un terminal)

aur=""
command -v paru >/dev/null && aur=paru
command -v yay  >/dev/null && aur=yay

if [ "$1" = "run" ]; then
    if [ -n "$aur" ]; then "$aur" -Syu; else sudo pacman -Syu; fi
    echo; read -rp "Entrée pour fermer " _
    polybar-msg action "#updates.hook.0" >/dev/null 2>&1
    exit 0
fi

command -v checkupdates >/dev/null || { echo ""; exit 0; }
n=$(checkupdates 2>/dev/null | wc -l)
[ -n "$aur" ] && n=$(( n + $("$aur" -Qua 2>/dev/null | wc -l) ))
[ "$n" -gt 0 ] && echo "$1$n" || echo ""
