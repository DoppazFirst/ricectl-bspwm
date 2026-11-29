#!/usr/bin/env bash
# Menu d'extinction (rofi).

opts=("  veille" "  déconnexion" "  redémarrer" "  éteindre")

choice=$(printf '%s\n' "${opts[@]}" | rofi -dmenu -i -p "session" -no-custom) || exit 0

case "$choice" in
    *veille)       systemctl suspend ;;
    *déconnexion)  bspc quit ;;
    *redémarrer)   systemctl reboot ;;
    *éteindre)     systemctl poweroff ;;
esac
