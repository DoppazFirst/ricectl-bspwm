#!/usr/bin/env bash
# Bluetooth : état + appareil connecté. Masqué s'il n'y a pas d'adaptateur.
# usage : bluetooth.sh <icône> <couleur_éteint>   ·   bluetooth.sh toggle

command -v bluetoothctl >/dev/null || { echo ""; exit 0; }
info=$(timeout 2 bluetoothctl show 2>/dev/null)
[ -z "$info" ] && { echo ""; exit 0; }

if [ "$1" = "toggle" ]; then
    if echo "$info" | grep -q "Powered: yes"; then bluetoothctl power off; else bluetoothctl power on; fi >/dev/null
    exit 0
fi

if echo "$info" | grep -q "Powered: yes"; then
    dev=$(timeout 2 bluetoothctl devices Connected 2>/dev/null | head -1 | cut -d' ' -f3-)
    echo "$1${dev}"
else
    echo "%{F$2}$1%{F-}"
fi
