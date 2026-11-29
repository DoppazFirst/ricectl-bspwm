#!/usr/bin/env bash
# Centre de contrôle (rofi) : musique, volume, luminosité, réseau, outils.
export LC_ALL=C.UTF-8
osd="$HOME/.config/rice-noir/osd.sh"
row="${1:-0}"

vol=$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | grep -oE '[0-9]+%' | head -1)
mute=$(pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null | grep -q yes && echo " (muet)")
if command -v brightnessctl >/dev/null && [ -n "$(ls /sys/class/backlight 2>/dev/null)" ]; then
    lum="$(( $(brightnessctl g) * 100 / $(brightnessctl m) ))%"
fi
song=$(playerctl metadata --format '{{artist}} — {{title}}' 2>/dev/null | cut -c1-45)
st=$(playerctl status 2>/dev/null)
ssid=$(nmcli -t -f ACTIVE,SSID dev wifi 2>/dev/null | awk -F: '$1=="yes"{print $2; exit}')
focus=$([ -e "${XDG_RUNTIME_DIR:-/tmp}/rice-focus" ] && echo "on" || echo "off")

opts=()
if [ -n "$song" ]; then
    opts+=("$([ "$st" = Playing ] && echo "" || echo "")  $song" "  précédent" "  suivant")
fi
opts+=("  volume + (${vol:-?}$mute)" "  volume −" "  couper / remettre le son")
[ -n "$lum" ] && opts+=("  luminosité + ($lum)" "  luminosité −")
opts+=("  wifi${ssid:+ : $ssid}" "  bluetooth" "  capture" "  mode focus ($focus)"
       "  presse-papier" "  pipette" "  ricectl" "  session")

choice=$(printf '%s\n' "${opts[@]}" | rofi -dmenu -i -p "contrôle" -no-custom -selected-row "$row" -format 'i s') || exit 0
idx="${choice%% *}"; choice="${choice#* }"
again() { exec "$0" "$idx"; }

case "$choice" in
    *précédent)          playerctl previous; sleep 0.3; again ;;
    *suivant)            playerctl next; sleep 0.3; again ;;
    *"volume +"*)        "$osd" volume up; again ;;
    *"volume −")         "$osd" volume down; again ;;
    *"couper / remettre"*) "$osd" volume mute; again ;;
    *"luminosité +"*)    "$osd" brightness up; again ;;
    *"luminosité −")     "$osd" brightness down; again ;;
    *"  wifi"*)          ~/.config/rofi/wifi.sh ;;
    *bluetooth)          ~/.config/rofi/bluetooth.sh ;;
    *capture)            ~/.config/rofi/capture.sh ;;
    *"mode focus"*)      ~/.config/bspwm/focus.sh ;;
    *presse-papier)      CM_LAUNCHER=rofi clipmenu -p presse-papier ;;
    *pipette)            ~/.config/rofi/colorpick.sh ;;
    *ricectl)            "${TERMINAL:-alacritty}" -e "$HOME/.local/bin/ricectl" ;;
    *session)            ~/.config/rofi/powermenu.sh ;;
    *" — "*)             playerctl play-pause; sleep 0.3; again ;;
esac
