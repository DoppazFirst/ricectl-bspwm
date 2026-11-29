#!/usr/bin/env bash
# Météo (wttr.in). usage : weather.sh [ville]   (vide = localisation par IP)

city="${1:-}"
out=$(curl -sf --max-time 8 "https://wttr.in/${city}?format=%x|%t" 2>/dev/null) || { echo ""; exit 0; }
sym="${out%%|*}"; temp="${out#*|}"
temp="${temp#+}"
case "$sym" in
    o)            icon="󰖙" ;;  # soleil
    m)            icon="󰖕" ;;  # nuageux partiel
    mm|mmm)       icon="󰖐" ;;  # nuageux
    =)            icon="󰖑" ;;  # brouillard
    /|.|//)       icon="󰖗" ;;  # pluie
    ///)          icon="󰖖" ;;  # forte pluie
    \*|\*\*|x|x/) icon="󰖘" ;;  # neige
    */!/*|!/)     icon="󰖓" ;;  # orage
    *)            icon="󰖐" ;;
esac
case "$out" in *Unknown*|*"<"*) echo ""; exit 0 ;; esac
echo "$icon $temp"
