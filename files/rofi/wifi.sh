#!/usr/bin/env bash
# Menu wifi (NetworkManager).
note() { dunstify -a wifi -u low -t 3000 -h string:x-dunst-stack-tag:wifi "$@"; }

command -v nmcli >/dev/null || { note "Menu wifi" "NetworkManager (nmcli) requis"; exit 1; }

if [ "$(nmcli -t radio wifi)" = "disabled" ]; then
    c=$(printf '%s\n' "  activer le wifi" | rofi -dmenu -i -p wifi -no-custom) || exit 0
    nmcli radio wifi on && note "Wifi activé"; exit 0
fi

note "Wifi" "recherche des réseaux…"
list=$(nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID dev wifi list --rescan yes 2>/dev/null |
    awk -F: '$4!="" && !seen[$4]++ {
        lock = ($3=="" || $3=="--") ? " " : "";
        cur  = ($1=="*") ? "" : " ";
        printf "%s %s %3s%%  %s\n", cur, lock, $2, $4 }')

choice=$(printf '%s\n' "  désactiver le wifi" "$list" | rofi -dmenu -i -p wifi -no-custom) || exit 0
case "$choice" in
    *"désactiver le wifi") nmcli radio wifi off && note "Wifi désactivé"; exit 0 ;;
esac
ssid=$(echo "$choice" | sed -E 's/^[^%]*%  //')
[ -z "$ssid" ] && exit 0

if nmcli -t -f NAME con show | grep -qxF "$ssid"; then
    nmcli con up id "$ssid" >/dev/null 2>&1 && note "Connecté" "$ssid" || note "Échec" "$ssid"
    exit 0
fi
pass=""
if echo "$choice" | grep -q ""; then
    pass=$(rofi -dmenu -password -p "mot de passe" -lines 0) || exit 0
fi
if nmcli dev wifi connect "$ssid" ${pass:+password "$pass"} >/dev/null 2>&1; then
    note "Connecté" "$ssid"
else
    note "Échec de connexion" "$ssid"
fi
