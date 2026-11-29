#!/usr/bin/env bash
# Menu bluetooth (bluetoothctl).
note() { dunstify -a bluetooth -u low -t 3000 -h string:x-dunst-stack-tag:bt "$@"; }

command -v bluetoothctl >/dev/null || { note "Bluetooth" "bluez-utils requis"; exit 1; }
timeout 2 bluetoothctl show >/dev/null 2>&1 || { note "Bluetooth" "aucun adaptateur"; exit 1; }

powered() { bluetoothctl show | grep -q "Powered: yes"; }

if ! powered; then
    c=$(printf '%s\n' "  allumer le bluetooth" | rofi -dmenu -i -p bluetooth -no-custom) || exit 0
    bluetoothctl power on >/dev/null && note "Bluetooth allumé"; exit 0
fi

devices() {
    bluetoothctl devices | while read -r _ mac name; do
        if bluetoothctl info "$mac" | grep -q "Connected: yes"; then s=""; else s=" "; fi
        echo "$s  $name  [$mac]"
    done
}

choice=$(printf '%s\n' "  rechercher (8 s)" "  éteindre le bluetooth" "$(devices)" |
    rofi -dmenu -i -p bluetooth -no-custom) || exit 0

case "$choice" in
    *"rechercher"*)
        note "Bluetooth" "recherche…"
        bluetoothctl --timeout 8 scan on >/dev/null 2>&1
        exec "$0" ;;
    *"éteindre"*) bluetoothctl power off >/dev/null && note "Bluetooth éteint"; exit 0 ;;
esac

mac=$(echo "$choice" | grep -oE '\[[0-9A-F:]{17}\]' | tr -d '[]')
name=$(echo "$choice" | sed -E 's/^.{1}  (.*)  \[.*$/\1/')
[ -z "$mac" ] && exit 0
if bluetoothctl info "$mac" | grep -q "Connected: yes"; then
    bluetoothctl disconnect "$mac" >/dev/null && note "Déconnecté" "$name"
else
    bluetoothctl info "$mac" | grep -q "Paired: yes" || { bluetoothctl pair "$mac" && bluetoothctl trust "$mac"; } >/dev/null
    bluetoothctl connect "$mac" >/dev/null && note "Connecté" "$name" || note "Échec" "$name"
fi
